import 'dart:convert';
import 'dart:math';

import 'package:serverpod_database/serverpod_database.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';

import '../chess/chess_rules.dart';
import '../chess/games.dart';
import '../coach/move_classifier.dart';
import '../coach/stats_service.dart';
import '../context.dart';
import '../generated/protocol.dart';

/// Moves a player's data between the server and a device that also plays
/// without it.
///
/// While the device is online the server has the truth and the device a copy.
/// What is done offline is found by comparing with that copy, sent to the
/// server, and answered with everything anew.
abstract final class PlayerSync {
  /// Games that were started on a device have ids from here on until the
  /// server gives them one.
  static const deviceIds = 1 << 40;

  static const _games = 30, _attempts = 300, _days = 400;

  /// What a device needs to play on without the server. The [games] are most
  /// of it, and a device that follows them has them already.
  static Future<PlayerData> collect(
    CoachContext context, {
    bool games = true,
  }) async {
    final (kept, analyses) = games
        ? await _collectGames(context)
        : (<ChessGame>[], <MoveAnalysis>[]);
    final player = context.playerId;
    return PlayerData(
      stats: await StatsService.load(context, player),
      games: kept,
      analyses: analyses,
      trophies: await CoachTrophy.db.find(
        context,
        where: (t) => t.userId.equals(player),
        transaction: context.transaction,
      ),
      lessons: await LessonProgress.db.find(
        context,
        where: (t) => t.userId.equals(player),
        transaction: context.transaction,
      ),
      levels: await MateLevelResult.db.find(
        context,
        where: (t) => t.userId.equals(player),
        transaction: context.transaction,
      ),
      days: await DailyResult.db.find(
        context,
        where: (t) => t.userId.equals(player),
        orderBy: (t) => t.day.desc(),
        limit: _days,
        transaction: context.transaction,
      ),
      attempts: await PuzzleAttempt.db.find(
        context,
        where: (t) => t.userId.equals(player),
        orderBy: (t) => t.createdAt.desc(),
        limit: _attempts,
        transaction: context.transaction,
      ),
    );
  }

  static Future<(List<ChessGame>, List<MoveAnalysis>)> _collectGames(
    CoachContext context,
  ) async {
    final player = context.playerId;
    final running = await ChessGame.db.find(
      context,
      where: (t) =>
          t.userId.equals(player) & t.status.equals(GameStatus.active),
      transaction: context.transaction,
    );
    final finished = await ChessGame.db.find(
      context,
      where: (t) =>
          t.userId.equals(player) &
          t.status.notInSet({GameStatus.active, GameStatus.abandoned}),
      orderBy: (t) => t.updatedAt.desc(),
      limit: _games,
      transaction: context.transaction,
    );
    final games = [...running, ...finished];
    final ids = {for (final g in games) g.id!};
    final analyses = {
      if (ids.isNotEmpty)
        for (final a in await MoveAnalysis.db.find(
          context,
          where: (t) => t.gameId.inSet(ids),
          transaction: context.transaction,
        ))
          a.id: a,
      // For the mistake trainer.
      for (final a in await MoveAnalysis.db.find(
        context,
        where: (t) =>
            t.userId.equals(player) &
            t.byPlayer.equals(true) &
            t.classification.inSet(pausingClasses),
        orderBy: (t) => t.createdAt.desc(),
        limit: 500,
        transaction: context.transaction,
      ))
        a.id: a,
    };
    return (
      [for (final g in games) g.copyWith(analysisCache: null)],
      [...analyses.values],
    );
  }

  // ---------------------------------------------------------------------------
  // On the device

  /// Replaces what is on the device by [data], all but the [games] if so
  /// asked, and returns how it looks. To be called in a transaction.
  static Future<Map<String, String>> replace(
    CoachContext context,
    PlayerData data, {
    bool games = true,
  }) async {
    final player = context.playerId;
    Expression all(Table t) => Constant.bool(true);
    if (games) {
      await GameSummary.db.deleteWhere(
        context,
        where: all,
        transaction: context.transaction,
      );
      await MoveAnalysis.db.deleteWhere(
        context,
        where: all,
        transaction: context.transaction,
      );
      await ChessGame.db.deleteWhere(
        context,
        where: all,
        transaction: context.transaction,
      );
    }
    await CoachTrophy.db.deleteWhere(
      context,
      where: all,
      transaction: context.transaction,
    );
    await LessonProgress.db.deleteWhere(
      context,
      where: all,
      transaction: context.transaction,
    );
    await MateLevelResult.db.deleteWhere(
      context,
      where: all,
      transaction: context.transaction,
    );
    await DailyResult.db.deleteWhere(
      context,
      where: all,
      transaction: context.transaction,
    );
    await PuzzleAttempt.db.deleteWhere(
      context,
      where: all,
      transaction: context.transaction,
    );
    await PlayerStats.db.deleteWhere(
      context,
      where: all,
      transaction: context.transaction,
    );

    if (games) {
      await ChessGame.db.insert(context, [
        _firstOnDevice,
        for (final g in data.games) g.copyWith(userId: player),
      ], transaction: context.transaction);
    }
    Future<void> put<T>(
      List<T> rows,
      Future<Object?> Function(List<T> rows) insert,
    ) async {
      // SQLite takes only so many values at a time.
      for (var i = 0; i < rows.length; i += 200) {
        await insert(rows.sublist(i, min(i + 200, rows.length)));
      }
    }

    await put(
      [
        for (final a in data.analyses) a.copyWith(userId: player),
      ],
      (rows) => MoveAnalysis.db.insert(
        context,
        rows,
        transaction: context.transaction,
      ),
    );
    await put(
      [
        for (final t in data.trophies) t.copyWith(userId: player),
      ],
      (rows) => CoachTrophy.db.insert(
        context,
        rows,
        transaction: context.transaction,
      ),
    );
    await put(
      [
        for (final l in data.lessons) l.copyWith(userId: player),
      ],
      (rows) => LessonProgress.db.insert(
        context,
        rows,
        transaction: context.transaction,
      ),
    );
    await put(
      [
        for (final l in data.levels) l.copyWith(userId: player),
      ],
      (rows) => MateLevelResult.db.insert(
        context,
        rows,
        transaction: context.transaction,
      ),
    );
    await put(
      [
        for (final d in data.days) d.copyWith(userId: player),
      ],
      (rows) => DailyResult.db.insert(
        context,
        rows,
        transaction: context.transaction,
      ),
    );
    await put(
      [
        for (final a in data.attempts) a.copyWith(userId: player),
      ],
      (rows) => PuzzleAttempt.db.insert(
        context,
        rows,
        transaction: context.transaction,
      ),
    );
    if (data.stats case final stats?) {
      await PlayerStats.db.insertRow(
        context,
        stats.copyWith(userId: player),
        transaction: context.transaction,
      );
    }
    return fingerprints(await _everything(context));
  }

  /// Keeps the ids of new games above those of the server.
  static final _firstOnDevice = ChessGame(
    id: deviceIds,
    level: 0,
    playerColor: PlayerColor.white,
    moves: [],
    sanMoves: [],
    fen: '',
    status: GameStatus.abandoned,
  );

  static Future<PlayerData> _everything(CoachContext context) async =>
      PlayerData(
        stats: await PlayerStats.db.findFirstRow(
          context,
          transaction: context.transaction,
        ),
        games: await ChessGame.db.find(
          context,
          where: (t) => t.id.notEquals(deviceIds),
          transaction: context.transaction,
        ),
        analyses: await MoveAnalysis.db.find(
          context,
          transaction: context.transaction,
        ),
        trophies: await CoachTrophy.db.find(
          context,
          transaction: context.transaction,
        ),
        lessons: await LessonProgress.db.find(
          context,
          transaction: context.transaction,
        ),
        levels: await MateLevelResult.db.find(
          context,
          transaction: context.transaction,
        ),
        days: await DailyResult.db.find(
          context,
          transaction: context.transaction,
        ),
        attempts: await PuzzleAttempt.db.find(
          context,
          transaction: context.transaction,
        ),
      );

  /// A short form of every row, by its kind and id.
  static Map<String, String> fingerprints(PlayerData data) => {
    if (data.stats case final s?) 'stats': fingerprint(s),
    for (final g in data.games) 'game ${g.id}': fingerprint(g),
    for (final a in data.analyses) 'analysis ${a.id}': fingerprint(a),
    for (final t in data.trophies) 'trophy ${t.id}': fingerprint(t),
    for (final l in data.lessons) 'lesson ${l.id}': fingerprint(l),
    for (final l in data.levels) 'level ${l.id}': fingerprint(l),
    for (final d in data.days) 'day ${d.id}': fingerprint(d),
    for (final a in data.attempts) 'attempt ${a.id}': fingerprint(a),
  };

  /// A short form of one row.
  static String fingerprint(SerializableModel row) {
    final json = row.toJson();
    // What the coach remembers for himself is no change.
    json.remove('analysisCache');
    // FNV-1a, which is the same on every run.
    var hash = 0xcbf29ce484222325;
    for (final unit in jsonEncode(json).codeUnits) {
      hash = (hash ^ unit) * 0x100000001b3;
    }
    return hash.toRadixString(36);
  }

  /// What is not as in [base]. A changed game comes with all its verdicts.
  static Future<PlayerData> changes(
    CoachContext context,
    Map<String, String> base,
  ) async {
    final now = await _everything(context);
    final prints = fingerprints(now);
    bool changed(String key) => prints[key] != base[key];
    final touched = {
      for (final a in now.analyses)
        if (!base.containsKey('analysis ${a.id}')) a.gameId,
    };
    final games = [
      for (final g in now.games)
        if (changed('game ${g.id}') || touched.contains(g.id)) g,
    ];
    final ids = {for (final g in games) g.id};
    return PlayerData(
      stats: changed('stats') ? now.stats : null,
      games: [for (final g in games) g.copyWith(analysisCache: null)],
      analyses: [
        for (final a in now.analyses)
          if (ids.contains(a.gameId) || changed('analysis ${a.id}')) a,
      ],
      trophies: [
        for (final t in now.trophies)
          if (changed('trophy ${t.id}')) t,
      ],
      lessons: [
        for (final l in now.lessons)
          if (changed('lesson ${l.id}')) l,
      ],
      levels: [
        for (final l in now.levels)
          if (changed('level ${l.id}')) l,
      ],
      days: [
        for (final d in now.days)
          if (changed('day ${d.id}')) d,
      ],
      attempts: [
        for (final a in now.attempts)
          if (changed('attempt ${a.id}')) a,
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // On the server

  /// Takes over what the player did offline. Sending the same thing twice
  /// changes nothing. To be called in a transaction.
  static Future<void> apply(CoachContext context, PlayerData changes) async {
    final player = context.playerId;
    final ids = <int, int>{};
    for (final game in changes.games) {
      final id = await _applyGame(context, game, [
        for (final a in changes.analyses)
          if (a.gameId == game.id) a,
      ]);
      if (id != null) ids[game.id!] = id;
    }
    await _onlyOneRunning(context);

    // Mistakes that were trained again, from games that did not change.
    final sent = {for (final g in changes.games) g.id};
    for (final a in changes.analyses) {
      if (sent.contains(a.gameId)) continue;
      final mine = await MoveAnalysis.db.findById(
        context,
        a.id!,
        transaction: context.transaction,
      );
      if (mine == null || mine.userId != player) continue;
      await MoveAnalysis.db.updateRow(
        context,
        mine.copyWith(
          drillAttempts: max(mine.drillAttempts, a.drillAttempts),
          drillSuccesses: max(mine.drillSuccesses, a.drillSuccesses),
        ),
        transaction: context.transaction,
      );
    }

    final trophies = {
      for (final t in await CoachTrophy.db.find(
        context,
        where: (t) => t.userId.equals(player),
        transaction: context.transaction,
      ))
        t.level,
    };
    for (final t in changes.trophies) {
      final id = ids[t.gameId];
      if (id == null || !trophies.add(t.level)) continue;
      final game = await ChessGame.db.findById(
        context,
        id,
        transaction: context.transaction,
      );
      if (game == null ||
          game.level != t.level ||
          game.status != GameStatus.playerWon ||
          !CoachGames.countsForTrophy(game)) {
        continue;
      }
      await CoachTrophy.db.insertRow(
        context,
        t.copyWith(id: null, userId: player, gameId: id),
        transaction: context.transaction,
      );
    }

    for (final l in changes.lessons) {
      final mine = await LessonProgress.db.findFirstRow(
        context,
        where: (t) => t.userId.equals(player) & t.lessonId.equals(l.lessonId),
        transaction: context.transaction,
      );
      if (mine == null) {
        await LessonProgress.db.insertRow(
          context,
          l.copyWith(id: null, userId: player),
          transaction: context.transaction,
        );
      } else {
        await LessonProgress.db.updateRow(
          context,
          mine.copyWith(
            completed: mine.completed || l.completed,
            attempts: max(mine.attempts, l.attempts),
          ),
          transaction: context.transaction,
        );
      }
    }

    for (final l in changes.levels) {
      final stars = l.stars.clamp(1, 3);
      final mine = await MateLevelResult.db.findFirstRow(
        context,
        where: (t) =>
            t.userId.equals(player) &
            t.mateIn.equals(l.mateIn) &
            t.level.equals(l.level),
        transaction: context.transaction,
      );
      if (mine == null) {
        await MateLevelResult.db.insertRow(
          context,
          l.copyWith(id: null, userId: player, stars: stars),
          transaction: context.transaction,
        );
      } else {
        await MateLevelResult.db.updateRow(
          context,
          mine.copyWith(
            stars: max(mine.stars, stars),
            updatedAt: l.updatedAt.isAfter(mine.updatedAt)
                ? l.updatedAt
                : mine.updatedAt,
          ),
          transaction: context.transaction,
        );
      }
    }

    for (final d in changes.days) {
      final stars = d.stars.clamp(1, 3);
      final mine = await DailyResult.db.findFirstRow(
        context,
        where: (t) => t.userId.equals(player) & t.day.equals(d.day),
        transaction: context.transaction,
      );
      if (mine == null) {
        await DailyResult.db.insertRow(
          context,
          d.copyWith(id: null, userId: player, stars: stars),
          transaction: context.transaction,
        );
      } else if (stars > mine.stars) {
        await DailyResult.db.updateRow(
          context,
          mine.copyWith(stars: stars),
          transaction: context.transaction,
        );
      }
    }

    // The rating follows from the puzzles, in the order they were solved.
    final attempts = [...changes.attempts]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    for (final a in attempts) {
      final before = await PuzzleAttempt.db.count(
        context,
        where: (t) => t.userId.equals(player) & t.createdAt.equals(a.createdAt),
        transaction: context.transaction,
      );
      if (before > 0) continue;
      await StatsService.ratePuzzle(
        context,
        player,
        puzzleId: a.puzzleId,
        puzzleRating: a.puzzleRating,
        themes: a.themes,
        solved: a.solved,
        at: a.createdAt,
      );
    }
    if (changes.stats case final theirs?) {
      final mine = await StatsService.load(context, player);
      if ((theirs.lastActiveDay ?? '').compareTo(mine.lastActiveDay ?? '') >=
          0) {
        await PlayerStats.db.updateRow(
          context,
          mine.copyWith(
            lastActiveDay: theirs.lastActiveDay,
            dayStreak: max(mine.dayStreak, theirs.dayStreak),
          ),
          transaction: context.transaction,
        );
      }
    }
  }

  /// Stores a game that was started or went on offline and returns its id.
  static Future<int?> _applyGame(
    CoachContext context,
    ChessGame game,
    List<MoveAnalysis> verdicts,
  ) async {
    final player = context.playerId;
    try {
      ReplayedGame.fromMoves(game.moves, startFen: game.startFen);
    } catch (error) {
      context.warn('An offline game does not follow the rules: $error');
      return null;
    }
    // The moment it began tells a new game from one that arrived before.
    final mine = await ChessGame.db.findFirstRow(
      context,
      where: (t) =>
          t.userId.equals(player) &
          (game.id! >= deviceIds
              ? t.createdAt.equals(game.createdAt)
              : t.id.equals(game.id)),
      transaction: context.transaction,
    );
    if (mine == null && game.id! < deviceIds) return null;
    if (mine != null && mine.updatedAt.isAfter(game.updatedAt)) {
      // It went on elsewhere since.
      return mine.id;
    }
    final row = game.copyWith(
      id: mine?.id,
      userId: player,
      // Help that the device did not hear of.
      hintsUsed: max(game.hintsUsed, mine?.hintsUsed ?? 0),
      takebacks: max(game.takebacks, mine?.takebacks ?? 0),
      retries: max(game.retries, mine?.retries ?? 0),
      helpUsed: game.helpUsed || (mine?.helpUsed ?? false),
    );
    final saved = mine == null
        ? await ChessGame.db.insertRow(
            context,
            row,
            transaction: context.transaction,
          )
        : await ChessGame.db.updateRow(
            context,
            row,
            transaction: context.transaction,
          );
    await MoveAnalysis.db.deleteWhere(
      context,
      where: (t) => t.gameId.equals(saved.id),
      transaction: context.transaction,
    );
    if (verdicts.isNotEmpty) {
      await MoveAnalysis.db.insert(context, [
        for (final v in verdicts)
          v.copyWith(id: null, userId: player, gameId: saved.id),
      ], transaction: context.transaction);
    }
    return saved.id;
  }

  static Future<void> _onlyOneRunning(CoachContext context) async {
    final running = await ChessGame.db.find(
      context,
      where: (t) =>
          t.userId.equals(context.playerId) &
          t.status.equals(GameStatus.active),
      orderBy: (t) => t.updatedAt.desc(),
      transaction: context.transaction,
    );
    for (final game in running.skip(1)) {
      await ChessGame.db.updateRow(
        context,
        game.copyWith(
          status: GameStatus.abandoned,
          endReason: GameEndReason.abandoned,
          awaitingDecision: false,
        ),
        transaction: context.transaction,
      );
    }
  }
}
