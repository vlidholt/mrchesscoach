import 'dart:math';

import 'package:dartchess/dartchess.dart' show Side;
import 'package:serverpod/serverpod.dart';

import '../../coach.dart';
import 'glicko.dart';
import 'player_names.dart';

/// Games between two players. Everything is kept in the database and changed
/// under a lock on the game's row, so it does not matter which server a player
/// is connected to. A clock that runs out is noticed the next time anyone looks
/// at the game, and both players look every few seconds.
abstract final class MatchService {
  static final _random = Random.secure();

  static const perMove = Duration(days: 3);

  /// A flag falls this much late, to be fair to slow connections.
  static const _grace = Duration(milliseconds: 400);

  static const _online = Duration(seconds: 25);

  static Duration timeOf(Tempo tempo) => switch (tempo) {
    Tempo.blitz => const Duration(minutes: 3),
    Tempo.rapid => const Duration(minutes: 10),
    Tempo.classical => const Duration(minutes: 30),
    Tempo.relaxed => perMove,
  };

  static String matchChannel(int id) => 'match:$id';
  static String playerChannel(UuidValue id) => 'player:$id';

  // ---------------------------------------------------------------- Beginning

  static Future<PlayerMatch> invite(
    Session session,
    UuidValue host, {
    required Tempo tempo,
    required bool rated,
    PlayerColor? color,
  }) async {
    final open = await PlayerMatch.db.count(
      session,
      where: (t) =>
          t.hostId.equals(host) & t.status.equals(MatchStatus.waiting),
    );
    if (open >= 10) {
      throw ChessGameException(
        message: 'You have many open invitations. Withdraw one first.',
      );
    }
    final white = switch (color) {
      PlayerColor.white => true,
      PlayerColor.black => false,
      null => _random.nextBool(),
    };
    return PlayerMatch.db.insertRow(
      session,
      _fresh(
        tempo: tempo,
        rated: rated,
        whiteId: white ? host : null,
        blackId: white ? null : host,
        hostId: host,
        inviteCode: _code(),
        status: MatchStatus.waiting,
      ),
    );
  }

  static PlayerMatch _fresh({
    required Tempo tempo,
    required bool rated,
    required MatchStatus status,
    UuidValue? whiteId,
    UuidValue? blackId,
    UuidValue? hostId,
    String? inviteCode,
  }) => PlayerMatch(
    whiteId: whiteId,
    blackId: blackId,
    hostId: hostId,
    inviteCode: inviteCode,
    tempo: tempo,
    rated: rated,
    status: status,
    moves: [],
    sanMoves: [],
    fen: positionFromFen(null).fen,
    whiteMs: timeOf(tempo).inMilliseconds,
    blackMs: timeOf(tempo).inMilliseconds,
    turnStartedAt: DateTime.now().toUtc(),
  );

  /// Without letters and digits that look alike.
  static String _code() {
    const letters = 'abcdefghjkmnpqrstuvwxyz23456789';
    return List.generate(
      8,
      (_) => letters[_random.nextInt(letters.length)],
    ).join();
  }

  static Future<PlayerMatch?> byCode(Session session, String code) =>
      PlayerMatch.db.findFirstRow(
        session,
        where: (t) => t.inviteCode.equals(code.trim().toLowerCase()),
      );

  static Future<PlayerMatch> accept(
    Session session,
    UuidValue userId,
    String code,
  ) async {
    final found = await byCode(session, code);
    if (found == null) {
      throw ChessGameException(message: 'This invitation does not exist.');
    }
    // Opening one's own link, or a link that was accepted before.
    if (found.whiteId == userId || found.blackId == userId) return found;
    if (await _blocked(session, userId, found.hostId!)) {
      throw ChessGameException(message: 'This invitation is not open.');
    }
    return _change(session, found.id!, (match, _) async {
      if (match.status != MatchStatus.waiting) {
        throw ChessGameException(message: 'This invitation is not open.');
      }
      return match.copyWith(
        whiteId: match.whiteId ?? userId,
        blackId: match.blackId ?? userId,
        status: MatchStatus.active,
        turnStartedAt: DateTime.now().toUtc(),
      );
    });
  }

  /// Looks for an opponent, and has to be called again every few seconds
  /// until there is one. The longer the wait, the wider the search.
  static Future<int?> seek(Session session, UuidValue userId, Tempo tempo) =>
      session.db.transaction((transaction) async {
        final now = DateTime.now().toUtc();
        final rating = (await ratingOf(
          session,
          userId,
          tempo,
          transaction: transaction,
        )).rating.round();
        var mine = await MatchSeek.db.findFirstRow(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
          lockMode: LockMode.forUpdate,
        );
        if (mine?.matchId != null) {
          await MatchSeek.db.deleteRow(
            session,
            mine!,
            transaction: transaction,
          );
          // An old find that nobody picked up does not count.
          if (now.difference(mine.seenAt) < const Duration(seconds: 20)) {
            return mine.matchId;
          }
          mine = null;
        }
        if (mine == null) {
          mine = await MatchSeek.db.insertRow(
            session,
            MatchSeek(userId: userId, tempo: tempo, rating: rating),
            transaction: transaction,
          );
        } else {
          final paused =
              now.difference(mine.seenAt) > const Duration(seconds: 10) ||
              mine.tempo != tempo;
          mine = await MatchSeek.db.updateRow(
            session,
            mine.copyWith(
              tempo: tempo,
              rating: rating,
              seenAt: now,
              since: paused ? now : mine.since,
            ),
            transaction: transaction,
          );
        }
        final others = await MatchSeek.db.find(
          session,
          where: (t) =>
              t.tempo.equals(tempo) &
              t.matchId.equals(null) &
              t.userId.notEquals(userId) &
              (t.seenAt > now.subtract(const Duration(seconds: 8))),
          limit: 50,
          transaction: transaction,
          lockMode: LockMode.forUpdate,
          lockBehavior: LockBehavior.skipLocked,
        );
        others.sort(
          (a, b) => (a.rating - rating).abs().compareTo(
            (b.rating - rating).abs(),
          ),
        );
        for (final other in others) {
          final waited = max(
            now.difference(mine.since).inSeconds,
            now.difference(other.since).inSeconds,
          );
          if ((other.rating - rating).abs() > 150 + waited * 25) break;
          if (await _blocked(session, userId, other.userId)) continue;
          final white = _random.nextBool();
          final match = await PlayerMatch.db.insertRow(
            session,
            _fresh(
              tempo: tempo,
              rated: true,
              whiteId: white ? userId : other.userId,
              blackId: white ? other.userId : userId,
              status: MatchStatus.active,
            ),
            transaction: transaction,
          );
          await MatchSeek.db.updateRow(
            session,
            other.copyWith(matchId: match.id),
            transaction: transaction,
          );
          await MatchSeek.db.deleteRow(
            session,
            mine,
            transaction: transaction,
          );
          return match.id;
        }
        return null;
      });

  static Future<void> cancelSeek(Session session, UuidValue userId) =>
      MatchSeek.db.deleteWhere(session, where: (t) => t.userId.equals(userId));

  // ------------------------------------------------------------------ Playing

  static Future<PlayerMatch> move(
    Session session,
    UuidValue userId,
    int matchId,
    String uci,
  ) => _change(session, matchId, (match, transaction) async {
    _running(match, userId);
    final replay = ReplayedGame.fromMoves(match.moves);
    final side = _sideOf(match, userId);
    if (replay.turn != side) {
      throw ChessGameException(message: 'It is not your turn.');
    }
    final now = DateTime.now().toUtc();
    final left = _leftOf(match, now);
    replay.play(uci);
    final relaxed = match.tempo == Tempo.relaxed;
    final full = perMove.inMilliseconds;
    var next = match.copyWith(
      moves: [...replay.uciMoves],
      sanMoves: [...replay.sanMoves],
      fen: replay.position.fen,
      whiteMs: relaxed ? full : max(0, left.white),
      blackMs: relaxed ? full : max(0, left.black),
      turnStartedAt: now,
      // An offer is declined by playing on.
      drawOfferBy: match.drawOfferBy == userId ? userId : null,
    );
    final outcome = replay.outcome;
    if (outcome != null) {
      next = await _finish(
        session,
        next,
        winner: outcome.winner,
        reason: MatchEndReason.values.byName(outcome.reason.name),
        transaction: transaction,
      );
    }
    return next;
  });

  static Future<PlayerMatch> resign(
    Session session,
    UuidValue userId,
    int matchId,
  ) => _change(session, matchId, (match, transaction) async {
    if (match.status == MatchStatus.waiting && match.hostId == userId) {
      return match.copyWith(
        status: MatchStatus.aborted,
        endReason: MatchEndReason.notStarted,
      );
    }
    _running(match, userId);
    if (match.moves.length < 2) {
      return match.copyWith(
        status: MatchStatus.aborted,
        endReason: MatchEndReason.notStarted,
      );
    }
    return _finish(
      session,
      _stopped(match),
      winner: _sideOf(match, userId).opposite,
      reason: MatchEndReason.resignation,
      transaction: transaction,
    );
  });

  /// Offers a draw, or accepts the opponent's offer.
  static Future<PlayerMatch> draw(
    Session session,
    UuidValue userId,
    int matchId,
    bool accept,
  ) => _change(session, matchId, (match, transaction) async {
    _running(match, userId);
    final offered = match.drawOfferBy != null && match.drawOfferBy != userId;
    if (!accept) return match.copyWith(drawOfferBy: null);
    if (!offered) return match.copyWith(drawOfferBy: userId);
    return _finish(
      session,
      _stopped(match),
      winner: null,
      reason: MatchEndReason.agreement,
      transaction: transaction,
    );
  });

  /// Offers another game with the colours swapped, or accepts the offer.
  static Future<PlayerMatch> rematch(
    Session session,
    UuidValue userId,
    int matchId,
  ) => _change(session, matchId, (match, transaction) async {
    _sideOf(match, userId);
    if (match.status == MatchStatus.active ||
        match.status == MatchStatus.waiting ||
        match.whiteId == null ||
        match.blackId == null) {
      throw ChessGameException(message: 'This game is not over yet.');
    }
    if (match.rematchId != null) return match;
    if (await _blocked(session, match.whiteId!, match.blackId!)) {
      throw ChessGameException(message: 'A rematch is not possible.');
    }
    if (match.rematchOfferBy == null || match.rematchOfferBy == userId) {
      return match.copyWith(rematchOfferBy: userId);
    }
    final next = await PlayerMatch.db.insertRow(
      session,
      _fresh(
        tempo: match.tempo,
        rated: match.rated,
        whiteId: match.blackId,
        blackId: match.whiteId,
        hostId: match.hostId,
        status: MatchStatus.active,
      ),
      transaction: transaction,
    );
    return match.copyWith(rematchId: next.id, rematchOfferBy: null);
  });

  // ------------------------------------------------------------------ Talking

  /// The reactions players can send, by key. The app has the pictures.
  static const reactions = {
    'hello', 'goodLuck', 'niceMove', 'wow', 'oops', 'thinking', //
    'goodGame', 'thanks',
  };

  static Future<MatchMessage> say(
    Session session,
    UuidValue userId,
    int matchId, {
    String? reaction,
    String? text,
  }) async {
    final match = await load(session, userId, matchId);
    final words = text?.trim();
    if (reaction != null) {
      if (!reactions.contains(reaction)) {
        throw ChessGameException(message: 'Unknown reaction.');
      }
    } else if (words == null || words.isEmpty || words.length > 300) {
      throw ChessGameException(message: 'Write up to 300 characters.');
    } else if (!await _mayChat(session, match)) {
      throw ChessGameException(message: 'Chat is for friends.');
    }
    final recent = await MatchMessage.db.count(
      session,
      where: (t) =>
          t.senderId.equals(userId) &
          (t.createdAt >
              DateTime.now().toUtc().subtract(const Duration(seconds: 30))),
    );
    if (recent >= 12) {
      throw ChessGameException(message: 'Not so fast.');
    }
    final message = await MatchMessage.db.insertRow(
      session,
      MatchMessage(
        matchId: matchId,
        senderId: userId,
        reaction: reaction,
        text: reaction == null ? PlayerNames.masked(words!) : null,
      ),
    );
    await _ping(session, match, messageId: message.id);
    return message.copyWith(mine: true);
  }

  /// What was said after the message [after]. Words of someone the player has
  /// blocked are left out.
  static Future<List<MatchMessage>> messages(
    Session session,
    UuidValue userId,
    int matchId, {
    int after = 0,
  }) async {
    final rows = await MatchMessage.db.find(
      session,
      where: (t) => t.matchId.equals(matchId) & (t.id > after),
      orderBy: (t) => t.id,
      limit: 200,
    );
    final others = {
      for (final m in rows)
        if (m.senderId != userId) ?m.senderId,
    };
    final silenced = others.isEmpty
        ? const <UuidValue>{}
        : {
            for (final b in await PlayerBlock.db.find(
              session,
              where: (t) => t.userId.equals(userId) & t.blockedId.inSet(others),
            ))
              b.blockedId,
          };
    return [
      for (final m in rows)
        if (!silenced.contains(m.senderId))
          m.copyWith(mine: m.senderId == userId),
    ];
  }

  static Future<bool> _mayChat(Session session, PlayerMatch match) async {
    if (match.hostId == null) return false;
    final white = match.whiteId;
    final black = match.blackId;
    if (white == null || black == null) return false;
    return !await _blocked(session, white, black);
  }

  /// Stores a report with the last messages, and blocks the opponent.
  static Future<void> report(
    Session session,
    UuidValue userId,
    int matchId,
    String reason,
  ) async {
    final match = await load(session, userId, matchId);
    final other = opponentOf(match, userId);
    if (other == null) return;
    final rows = await MatchMessage.db.find(
      session,
      where: (t) => t.matchId.equals(matchId) & t.senderId.equals(other),
      orderBy: (t) => t.id.desc(),
      limit: 30,
    );
    await PlayerReport.db.insertRow(
      session,
      PlayerReport(
        reporterId: userId,
        reportedId: other,
        matchId: matchId,
        reason: reason.length > 300 ? reason.substring(0, 300) : reason,
        messages: [for (final m in rows.reversed) m.text ?? '(${m.reaction})'],
      ),
    );
    await block(session, userId, matchId);
  }

  static Future<void> block(
    Session session,
    UuidValue userId,
    int matchId,
  ) async {
    final match = await load(session, userId, matchId);
    final other = opponentOf(match, userId);
    if (other == null) return;
    final known = await PlayerBlock.db.findFirstRow(
      session,
      where: (t) => t.userId.equals(userId) & t.blockedId.equals(other),
    );
    if (known == null) {
      await PlayerBlock.db.insertRow(
        session,
        PlayerBlock(userId: userId, blockedId: other),
      );
    }
    await _ping(session, match);
  }

  static Future<bool> _blocked(
    Session session,
    UuidValue a,
    UuidValue b,
  ) async =>
      await PlayerBlock.db.count(
        session,
        where: (t) =>
            (t.userId.equals(a) & t.blockedId.equals(b)) |
            (t.userId.equals(b) & t.blockedId.equals(a)),
      ) >
      0;

  // ------------------------------------------------------------------ Looking

  /// One of the player's games, with a fallen flag already counted.
  static Future<PlayerMatch> load(
    Session session,
    UuidValue userId,
    int matchId,
  ) async {
    final match = await PlayerMatch.db.findById(session, matchId);
    if (match == null || (match.whiteId != userId && match.blackId != userId)) {
      throw ChessGameException(message: 'Game not found.');
    }
    return _settled(session, match);
  }

  static Future<PlayerMatch> _settled(
    Session session,
    PlayerMatch match,
  ) async {
    if (_overdue(match, DateTime.now().toUtc()) == null) return match;
    return _change(session, match.id!, (match, _) async => match);
  }

  static Future<List<PlayerMatch>> running(
    Session session,
    UuidValue userId,
  ) async {
    final rows = await PlayerMatch.db.find(
      session,
      where: (t) =>
          (t.whiteId.equals(userId) | t.blackId.equals(userId)) &
          t.status.inSet({MatchStatus.active, MatchStatus.waiting}),
      orderBy: (t) => t.updatedAt.desc(),
      limit: 60,
    );
    return [
      for (final m in rows)
        if (await _settled(session, m) case final settled
            when settled.status == MatchStatus.active ||
                settled.status == MatchStatus.waiting)
          settled,
    ];
  }

  static Future<List<PlayerMatch>> finished(
    Session session,
    UuidValue userId,
  ) => PlayerMatch.db.find(
    session,
    where: (t) =>
        (t.whiteId.equals(userId) | t.blackId.equals(userId)) &
        t.status.inSet({
          MatchStatus.whiteWon,
          MatchStatus.blackWon,
          MatchStatus.draw,
        }),
    orderBy: (t) => t.updatedAt.desc(),
    limit: 30,
  );

  /// Whether [fen] is the board of a game the player is in right now.
  static Future<bool> isPlaying(
    Session session,
    UuidValue userId,
    String fen,
  ) async {
    final board = fen.split(' ').first;
    final rows = await PlayerMatch.db.find(
      session,
      where: (t) =>
          (t.whiteId.equals(userId) | t.blackId.equals(userId)) &
          t.status.equals(MatchStatus.active),
      limit: 60,
    );
    return rows.any(
      (m) => m.moves.length > 1 && m.fen.split(' ').first == board,
    );
  }

  /// Ends what is still running when an account goes away.
  static Future<void> leaveAll(Session session, UuidValue userId) async {
    await cancelSeek(session, userId);
    for (final match in await running(session, userId)) {
      await resign(session, userId, match.id!);
    }
  }

  static UuidValue? opponentOf(PlayerMatch match, UuidValue userId) =>
      match.whiteId == userId ? match.blackId : match.whiteId;

  static Future<PlayerRating> ratingOf(
    Session session,
    UuidValue userId,
    Tempo tempo, {
    Transaction? transaction,
  }) async =>
      await PlayerRating.db.findFirstRow(
        session,
        where: (t) => t.userId.equals(userId) & t.tempo.equals(tempo),
        transaction: transaction,
      ) ??
      PlayerRating(userId: userId, tempo: tempo);

  /// With a deviation above this, a rating is a first guess.
  static bool provisional(PlayerRating r) => r.deviation > 110;

  static Future<PlayerCard> card(
    Session session,
    UuidValue userId,
    Tempo tempo,
  ) async {
    final profile = await PlayerNames.of(session, userId);
    final rating = await ratingOf(session, userId, tempo);
    return PlayerCard(
      name: profile?.name ?? 'Player',
      rating: rating.rating.round(),
      provisional: provisional(rating),
      online:
          profile != null &&
          DateTime.now().toUtc().difference(profile.seenAt) < _online,
    );
  }

  /// Notes that the player is there.
  static Future<void> seen(Session session, UuidValue userId) =>
      PlayerProfile.db.updateWhere(
        session,
        where: (t) => t.userId.equals(userId),
        columnValues: (t) => [t.seenAt(DateTime.now().toUtc())],
      );

  static Future<MatchView> view(
    Session session,
    PlayerMatch match,
    UuidValue userId,
  ) async {
    final other = opponentOf(match, userId);
    final side = _sideOf(match, userId);
    final active = match.status == MatchStatus.active;
    final waiting = match.status == MatchStatus.waiting;
    final now = DateTime.now().toUtc();
    final left = active
        ? _leftOf(match, now)
        : (white: match.whiteMs, black: match.blackMs);
    final position = positionFromFen(match.fen);
    final white = side == Side.white;
    final before = white ? match.whiteRatingBefore : match.blackRatingBefore;
    final after = white ? match.whiteRatingAfter : match.blackRatingAfter;
    final web = session.serverpod.config.webServer;
    return MatchView(
      id: match.id!,
      tempo: match.tempo,
      rated: match.rated,
      status: match.status,
      endReason: match.endReason,
      myColor: white ? PlayerColor.white : PlayerColor.black,
      me: await card(session, userId, match.tempo),
      opponent: other == null ? null : await card(session, other, match.tempo),
      moves: match.moves,
      sanMoves: match.sanMoves,
      fen: match.fen,
      legalMoves: active && position.turn == side
          ? legalMovesOf(position)
          : const {},
      whiteMs: max(0, left.white),
      blackMs: max(0, left.black),
      clockRunning: active && _clockRuns(match),
      drawOfferedByMe: match.drawOfferBy == userId,
      drawOfferedToMe: match.drawOfferBy != null && match.drawOfferBy != userId,
      rematchOfferedByMe: match.rematchOfferBy == userId,
      rematchOfferedToMe:
          match.rematchOfferBy != null && match.rematchOfferBy != userId,
      rematchId: match.rematchId,
      ratingChange: before == null || after == null ? null : after - before,
      chatAllowed: await _mayChat(session, match),
      inviteCode: waiting ? match.inviteCode : null,
      inviteUrl: waiting && web != null
          ? inviteUrl(
              web,
              match.inviteCode!,
              live: session.serverpod.runMode == ServerpodRunMode.production,
            )
          : null,
      updatedAt: match.updatedAt,
    );
  }

  /// The game's own address. The hosting knows the server by another one,
  /// which works as well.
  static const site = 'https://mrchesscoach.com';

  static String inviteUrl(
    ServerConfig web,
    String code, {
    bool live = false,
  }) {
    if (live) return '$site/play/$code';
    final standard = web.publicScheme == 'https' ? 443 : 80;
    final port = web.publicPort == standard ? '' : ':${web.publicPort}';
    return '${web.publicScheme}://${web.publicHost}$port/play/$code';
  }

  // ---------------------------------------------------------------------------

  /// Changes a game under a lock and tells both players. A flag that has
  /// fallen is counted first, and then nothing else can happen any more.
  static Future<PlayerMatch> _change(
    Session session,
    int matchId,
    Future<PlayerMatch> Function(PlayerMatch match, Transaction transaction)
    change,
  ) async {
    final saved = await session.db.transaction((transaction) async {
      final match = await PlayerMatch.db.findById(
        session,
        matchId,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );
      if (match == null) throw ChessGameException(message: 'Game not found.');
      final now = DateTime.now().toUtc();
      final overdue = _overdue(match, now);
      final PlayerMatch next;
      if (overdue == _Overdue.start) {
        next = match.copyWith(
          status: MatchStatus.aborted,
          endReason: MatchEndReason.notStarted,
        );
      } else if (overdue == _Overdue.clock) {
        final position = positionFromFen(match.fen);
        final late = position.turn;
        next = await _finish(
          session,
          match.copyWith(
            whiteMs: late == Side.white ? 0 : match.whiteMs,
            blackMs: late == Side.black ? 0 : match.blackMs,
          ),
          // Nobody wins on time with a bare king.
          winner: position.hasInsufficientMaterial(late.opposite)
              ? null
              : late.opposite,
          reason: MatchEndReason.timeout,
          transaction: transaction,
        );
      } else {
        next = await change(match, transaction);
      }
      if (identical(next, match)) return match;
      return PlayerMatch.db.updateRow(
        session,
        next.copyWith(updatedAt: now),
        transaction: transaction,
      );
    });
    await _ping(session, saved);
    return saved;
  }

  /// Wakes up whoever watches. What happened is saved by now, and watchers
  /// also look by themselves, so nobody waits long for this and it cannot fail.
  static Future<void> _ping(
    Session session,
    PlayerMatch match, {
    int? messageId,
  }) async {
    final ping = MatchPing(matchId: match.id!, messageId: messageId);
    try {
      await [
        for (final channel in [
          matchChannel(match.id!),
          if (match.whiteId case final id?) playerChannel(id),
          if (match.blackId case final id?) playerChannel(id),
        ])
          session.messages.postMessage(channel, ping),
      ].wait.timeout(const Duration(seconds: 2));
    } catch (error) {
      session.log(
        'Could not tell the players of match ${match.id}: $error',
        level: LogLevel.warning,
      );
    }
  }

  /// In live games the clocks start after the first move of each side, so
  /// nobody loses time while the other is still coming in.
  static bool _clockRuns(PlayerMatch match) =>
      match.tempo == Tempo.relaxed || match.moves.length >= 2;

  static ({int white, int black}) _leftOf(PlayerMatch match, DateTime now) {
    if (!_clockRuns(match)) return (white: match.whiteMs, black: match.blackMs);
    final spent = now.difference(match.turnStartedAt).inMilliseconds;
    final whiteTurn = match.moves.length.isEven;
    return (
      white: match.whiteMs - (whiteTurn ? spent : 0),
      black: match.blackMs - (whiteTurn ? 0 : spent),
    );
  }

  /// [match] with the time of this turn taken off the clock.
  static PlayerMatch _stopped(PlayerMatch match) {
    if (match.tempo == Tempo.relaxed) return match;
    final left = _leftOf(match, DateTime.now().toUtc());
    return match.copyWith(
      whiteMs: max(0, left.white),
      blackMs: max(0, left.black),
    );
  }

  static _Overdue? _overdue(PlayerMatch match, DateTime now) {
    final since = now.difference(match.turnStartedAt);
    if (match.status == MatchStatus.waiting) {
      return since > const Duration(days: 14) ? _Overdue.start : null;
    }
    if (match.status != MatchStatus.active) return null;
    if (!_clockRuns(match)) {
      final patience = match.hostId == null
          ? const Duration(minutes: 1)
          : const Duration(minutes: 10);
      return since > patience ? _Overdue.start : null;
    }
    final left = _leftOf(match, now);
    final mine = match.moves.length.isEven ? left.white : left.black;
    if (mine > -_grace.inMilliseconds) return null;
    return match.moves.length < 2 ? _Overdue.start : _Overdue.clock;
  }

  /// Ends the game and counts it for the ratings.
  static Future<PlayerMatch> _finish(
    Session session,
    PlayerMatch match, {
    required Side? winner,
    required MatchEndReason reason,
    required Transaction transaction,
  }) async {
    final ended = match.copyWith(
      status: switch (winner) {
        Side.white => MatchStatus.whiteWon,
        Side.black => MatchStatus.blackWon,
        null => MatchStatus.draw,
      },
      endReason: reason,
      drawOfferBy: null,
    );
    if (!match.rated) return ended;
    // Always in the same order, so that two games ending at once between the
    // same players cannot lock each other out.
    final white = await _lockedRating(
      session,
      match.whiteId!,
      match.tempo,
      transaction,
    );
    final black = await _lockedRating(
      session,
      match.blackId!,
      match.tempo,
      transaction,
    );
    final score = switch (winner) {
      Side.white => 1.0,
      Side.black => 0.0,
      null => 0.5,
    };
    final newWhite = _rated(white, black, score);
    final newBlack = _rated(black, white, 1 - score);
    await PlayerRating.db.updateRow(
      session,
      newWhite,
      transaction: transaction,
    );
    await PlayerRating.db.updateRow(
      session,
      newBlack,
      transaction: transaction,
    );
    return ended.copyWith(
      whiteRatingBefore: white.rating.round(),
      blackRatingBefore: black.rating.round(),
      whiteRatingAfter: newWhite.rating.round(),
      blackRatingAfter: newBlack.rating.round(),
    );
  }

  static PlayerRating _rated(
    PlayerRating player,
    PlayerRating opponent,
    double score,
  ) {
    Glicko glicko(PlayerRating r) =>
        (rating: r.rating, deviation: r.deviation, volatility: r.volatility);
    final now = DateTime.now().toUtc();
    final next = rate(
      glicko(player),
      glicko(opponent),
      score,
      idle: (now.difference(player.updatedAt).inHours / 24).clamp(0.05, 200),
    );
    return player.copyWith(
      rating: next.rating,
      deviation: next.deviation,
      volatility: next.volatility,
      wins: player.wins + (score == 1 ? 1 : 0),
      draws: player.draws + (score == 0.5 ? 1 : 0),
      losses: player.losses + (score == 0 ? 1 : 0),
      updatedAt: now,
    );
  }

  static Future<PlayerRating> _lockedRating(
    Session session,
    UuidValue userId,
    Tempo tempo,
    Transaction transaction,
  ) async {
    await PlayerRating.db.insert(
      session,
      [PlayerRating(userId: userId, tempo: tempo)],
      transaction: transaction,
      ignoreConflicts: true,
    );
    return (await PlayerRating.db.findFirstRow(
      session,
      where: (t) => t.userId.equals(userId) & t.tempo.equals(tempo),
      transaction: transaction,
      lockMode: LockMode.forUpdate,
    ))!;
  }

  static void _running(PlayerMatch match, UuidValue userId) {
    _sideOf(match, userId);
    if (match.status != MatchStatus.active) {
      throw ChessGameException(message: 'The game is over.');
    }
  }

  static Side _sideOf(PlayerMatch match, UuidValue userId) {
    if (match.whiteId == userId) return Side.white;
    if (match.blackId == userId) return Side.black;
    throw ChessGameException(message: 'Game not found.');
  }
}

enum _Overdue { start, clock }
