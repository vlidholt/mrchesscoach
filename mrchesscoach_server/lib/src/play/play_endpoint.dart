import 'dart:async';

import 'package:mrchesscoach_shared/coach.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../account/account_service.dart';
import '../generated/protocol.dart';
import 'match_service.dart';
import 'player_names.dart';

/// Games against other players. Needs an account; only [inviteInfo] also
/// answers guests, so that a friend sees who is asking before signing in.
class PlayEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  // ---------------------------------------------------------------- Beginning

  Future<InviteInfo?> inviteInfo(Session session, String code) async {
    final match = await MatchService.byCode(session, code);
    if (match == null) return null;
    final host = await PlayerNames.of(session, match.hostId!);
    return InviteInfo(
      code: match.inviteCode!,
      hostName: host?.name ?? 'A friend',
      tempo: match.tempo,
      rated: match.rated,
      taken: match.status != MatchStatus.waiting,
    );
  }

  /// Creates an invitation. Without a [color] it is drawn.
  Future<MatchView> invite(
    Session session,
    Tempo tempo,
    bool rated,
    PlayerColor? color,
  ) async {
    final userId = await _player(session);
    final match = await MatchService.invite(
      session,
      userId,
      tempo: tempo,
      rated: rated,
      color: color,
    );
    return MatchService.view(session, match, userId);
  }

  Future<MatchView> acceptInvite(Session session, String code) async {
    final userId = await _player(session);
    final match = await MatchService.accept(session, userId, code);
    return MatchService.view(session, match, userId);
  }

  /// Looks for an opponent of similar strength. Call it every two seconds
  /// until it returns the id of a game.
  Future<int?> seek(Session session, Tempo tempo) async {
    final userId = await _player(session);
    return MatchService.seek(session, userId, tempo);
  }

  Future<void> cancelSeek(Session session) async =>
      MatchService.cancelSeek(session, session.authenticated!.authUserId);

  // ------------------------------------------------------------------ Playing

  Future<MatchView> move(Session session, int matchId, String uci) => _act(
    session,
    (userId) => MatchService.move(session, userId, matchId, uci),
  );

  /// Resigns, or withdraws an invitation nobody has accepted.
  Future<MatchView> resign(Session session, int matchId) =>
      _act(session, (userId) => MatchService.resign(session, userId, matchId));

  /// Offers a draw or accepts one; with [accept] false, declines it.
  Future<MatchView> draw(Session session, int matchId, bool accept) => _act(
    session,
    (userId) => MatchService.draw(session, userId, matchId, accept),
  );

  Future<MatchView> rematch(Session session, int matchId) =>
      _act(session, (userId) => MatchService.rematch(session, userId, matchId));

  Future<MatchMessage> react(
    Session session,
    int matchId,
    String reaction,
  ) async => MatchService.say(
    session,
    await _player(session),
    matchId,
    reaction: reaction,
  );

  Future<MatchMessage> chat(Session session, int matchId, String text) async =>
      MatchService.say(session, await _player(session), matchId, text: text);

  /// Reports the opponent, and blocks them.
  Future<void> report(Session session, int matchId, String reason) async =>
      MatchService.report(session, await _player(session), matchId, reason);

  Future<void> block(Session session, int matchId) async =>
      MatchService.block(session, await _player(session), matchId);

  // ------------------------------------------------------------------ Looking

  Future<PlayHome> home(Session session) async =>
      _home(session, await AccountService.requireAccount(session));

  /// The game as it is now, and everything that happens in it.
  Stream<MatchEvent> watch(Session session, int matchId) {
    DateTime? sent;
    bool? online;
    var lastMessage = 0;
    return _live(session, MatchService.matchChannel(matchId), (
      userId,
      add,
    ) async {
      final match = await MatchService.load(session, userId, matchId);
      final view = await MatchService.view(session, match, userId);
      if (sent != view.updatedAt || online != view.opponent?.online) {
        sent = view.updatedAt;
        online = view.opponent?.online;
        add(MatchEvent(match: view));
      }
      for (final m in await MatchService.messages(
        session,
        userId,
        matchId,
        after: lastMessage,
      )) {
        lastMessage = m.id!;
        add(MatchEvent(message: m));
      }
    });
  }

  /// The player's games, again whenever one of them changes.
  Stream<PlayHome> watchHome(Session session) {
    String? sent;
    return _live(
      session,
      MatchService.playerChannel(session.authenticated!.authUserId),
      (userId, add) async {
        final home = await _home(session, userId);
        final state = [
          home.name,
          for (final m in home.running) '${m.id} ${m.updatedAt}',
          for (final m in home.finished.take(3)) m.id,
        ].join('|');
        if (sent == state) return;
        sent = state;
        add(home);
      },
      every: const Duration(seconds: 12),
    );
  }

  // ---------------------------------------------------------------------------

  /// A stream that looks at the database when a message says so, and every
  /// few seconds anyway: messages can get lost between servers, and a clock
  /// that runs out sends none.
  Stream<T> _live<T>(
    Session session,
    String channel,
    Future<void> Function(UuidValue userId, void Function(T) add) look, {
    Duration every = const Duration(seconds: 3),
  }) {
    late final StreamController<T> controller;
    Timer? timer;
    UuidValue? userId;
    var busy = false;
    var again = false;
    DateTime? seen;

    Future<void> check() async {
      if (busy) {
        again = true;
        return;
      }
      busy = true;
      try {
        do {
          again = false;
          final id = userId ??= await AccountService.requireAccount(session);
          final now = DateTime.now();
          if (seen == null ||
              now.difference(seen!) > const Duration(seconds: 12)) {
            seen = now;
            await MatchService.seen(session, id);
          }
          await look(id, (event) {
            if (!controller.isClosed) controller.add(event);
          });
        } while (again && !controller.isClosed);
      } catch (error, stackTrace) {
        if (!controller.isClosed) {
          controller.addError(error, stackTrace);
          unawaited(controller.close());
        }
      } finally {
        busy = false;
      }
    }

    void onPing(SerializableModel _) => unawaited(check());

    controller = StreamController<T>(
      onListen: () {
        session.messages.addListener(channel, onPing);
        timer = Timer.periodic(every, (_) => unawaited(check()));
        unawaited(check());
      },
      onCancel: () {
        timer?.cancel();
        session.messages.removeListener(channel, onPing);
      },
    );
    return controller.stream;
  }

  Future<PlayHome> _home(Session session, UuidValue userId) async {
    final running = [
      for (final m in await MatchService.running(session, userId))
        await MatchService.view(session, m, userId),
    ];
    int order(MatchView m) =>
        m.status == MatchStatus.waiting ? 2 : (m.legalMoves.isNotEmpty ? 0 : 1);
    running.sort((a, b) => order(a).compareTo(order(b)));
    final ratings = [
      for (final tempo in Tempo.values)
        await MatchService.ratingOf(session, userId, tempo),
    ];
    return PlayHome(
      name: (await PlayerNames.of(session, userId))?.name,
      ratings: [
        for (final r in ratings)
          TempoRating(
            tempo: r.tempo,
            rating: r.rating.round(),
            provisional: MatchService.provisional(r),
            wins: r.wins,
            draws: r.draws,
            losses: r.losses,
          ),
      ],
      running: running,
      finished: [
        for (final m in await MatchService.finished(session, userId))
          await MatchService.view(session, m, userId),
      ],
    );
  }

  Future<MatchView> _act(
    Session session,
    Future<PlayerMatch> Function(UuidValue userId) action,
  ) async {
    final userId = await _player(session);
    return MatchService.view(session, await action(userId), userId);
  }

  /// The signed-in player, who needs a name before meeting others.
  static Future<UuidValue> _player(Session session) async {
    final userId = await AccountService.requireAccount(session);
    if (await PlayerNames.of(session, userId) == null) {
      throw ChessGameException(message: 'Choose a name first.');
    }
    return userId;
  }
}
