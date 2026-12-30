import 'dart:async';

import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:mrchesscoach_shared/coach.dart';
import 'package:serverpod_database/serverpod_database.dart';
import 'package:synchronized/synchronized.dart';

import 'device_calls.dart';

/// The coach and the player's data in one place. Runs inside the app on a
/// computer and in `web_worker.dart` in a browser, so it does without Flutter.
class LocalDevice implements Device {
  LocalDevice._(this._session) : _context = _DeviceContext(_session);

  static Future<LocalDevice> open(String path) async {
    final client = Client('http://localhost/');
    try {
      final device = LocalDevice._(await client.createSession(path));
      final state = await OfflineState.db.findFirstRow(device._session);
      if (state == null) {
        // Nothing here yet: the player starts from the beginning.
        await device._store(
          null,
          PlayerData(
            games: [],
            analyses: [],
            trophies: [],
            lessons: [],
            levels: [],
            days: [],
            attempts: [],
          ),
        );
      }
      return device;
    } finally {
      client.close();
    }
  }

  final ClientDatabaseSession _session;
  final _DeviceContext _context;
  final _lock = Lock();

  @override
  bool get available => true;

  final _games = CoachGames();
  final _coach = CoachTalk();
  final _lessons = CoachLessons();
  final _progress = CoachProgress();

  @override
  Future<T> call<T>(
    String endpoint,
    String method,
    Map<String, dynamic> a,
  ) => _lock.synchronized(() async {
    final c = _context;
    final Object? result = switch ((endpoint, method)) {
      ('game', 'levels') => await _games.levels(c),
      ('game', 'startGame') => await _games.startGame(
        c,
        a['level'],
        a['color'],
        a['coachEnabled'],
      ),
      ('game', 'activeGame') => await _games.activeGame(c),
      ('game', 'finishedGames') => await _games.finishedGames(c),
      ('game', 'trophies') => await _games.trophies(c),
      ('game', 'showBest') => await _nothing(_games.showBest(c, a['gameId'])),
      ('game', 'getGame') => await _games.getGame(c, a['gameId']),
      ('game', 'move') => await _games.move(c, a['gameId'], a['uci']),
      ('game', 'retry') => await _games.retry(c, a['gameId']),
      ('game', 'playOn') => await _games.playOn(c, a['gameId']),
      ('game', 'undo') => await _games.undo(c, a['gameId']),
      ('game', 'resign') => await _games.resign(c, a['gameId']),
      ('coach', 'explainMove') => await _coach.explainMove(
        c,
        a['gameId'],
        a['ply'],
      ),
      ('coach', 'moveVerdicts') => await _coach.moveVerdicts(c, a['gameId']),
      ('coach', 'hint') => await _coach.hint(c, a['gameId'], a['level']),
      ('coach', 'threat') => await _coach.threat(c, a['gameId']),
      ('coach', 'ask') => await _coach.ask(
        c,
        a['fen'],
        List<String>.from(a['recentSan'] as List),
        a['question'],
        List<CoachChatTurn>.from(a['history'] as List),
        a['studentColor'],
      ),
      ('coach', 'review') => await _coach.review(c, a['gameId']),
      ('learn', 'openings') => await _lessons.openings(c),
      ('learn', 'opening') => await _lessons.opening(c, a['id']),
      ('learn', 'completeOpening') => await _nothing(
        _lessons.completeOpening(c, a['id']),
      ),
      ('learn', 'rulesDone') => await _lessons.rulesDone(c),
      ('learn', 'completeRules') => await _nothing(
        _lessons.completeRules(c, a['id']),
      ),
      ('learn', 'legalMoves') => await _lessons.legalMoves(c, a['fen']),
      ('learn', 'startOpeningGame') => await _lessons.startOpeningGame(
        c,
        a['id'],
        a['level'],
      ),
      ('learn', 'lessons') => await _lessons.lessons(c),
      ('learn', 'startLesson') => await _lessons.startLesson(c, a['id']),
      ('learn', 'puzzleSets') => await _lessons.puzzleSets(c),
      ('learn', 'nextPuzzle') => await _lessons.nextPuzzle(c, a['setKey']),
      ('learn', 'puzzleHome') => await _lessons.puzzleHome(c),
      ('learn', 'mateLevel') => await _lessons.mateLevel(
        c,
        a['mateIn'],
        a['level'],
      ),
      ('learn', 'dailyPuzzle') => await _lessons.dailyPuzzle(c),
      ('learn', 'puzzleHint') => await _lessons.puzzleHint(
        c,
        a['puzzleId'],
        a['wholeMove'],
      ),
      ('learn', 'puzzleMove') => await _lessons.puzzleMove(
        c,
        a['puzzleId'],
        a['uci'],
      ),
      ('learn', 'explainPuzzle') => await _lessons.explainPuzzle(
        c,
        a['puzzleId'],
      ),
      ('learn', 'nextMistake') => await _lessons.nextMistake(c),
      ('learn', 'mistakeMove') => await _lessons.mistakeMove(
        c,
        a['analysisId'],
        a['uci'],
      ),
      ('progress', 'progress') => await _progress.progress(c),
      _ => throw UnsupportedError('$endpoint.$method does not work offline'),
    };
    return result as T;
  });

  @override
  Future<void> resumePuzzle(
    PuzzleInfo puzzle, {
    required int step,
    required int slips,
    required bool rated,
  }) => _lock.synchronized(
    () => _lessons.resumePuzzle(
      _context,
      puzzle,
      step: step,
      slips: slips,
      rated: rated,
    ),
  );

  @override
  Future<void> follow(
    String method,
    ChessGame game,
  ) => _lock.synchronized(() async {
    final base = {...(await _state()).base};
    await _session.db.transaction((transaction) async {
      final c = _DeviceContext(_session, transaction);
      final row = game.copyWith(userId: c.playerId);
      if (await ChessGame.db.findById(
            c,
            game.id!,
            transaction: c.transaction,
          ) ==
          null) {
        // A new game ends the one before.
        for (final other in await ChessGame.db.find(
          c,
          where: (t) => t.status.equals(GameStatus.active),
          transaction: c.transaction,
        )) {
          await _keep(
            c,
            base,
            other.copyWith(
              status: GameStatus.abandoned,
              endReason: GameEndReason.abandoned,
              awaitingDecision: false,
            ),
          );
        }
        await ChessGame.db.insertRow(c, row, transaction: c.transaction);
      }
      await _keep(c, base, row);

      // Verdicts on moves that were taken back.
      for (final gone in await MoveAnalysis.db.find(
        c,
        where: (t) =>
            t.gameId.equals(game.id) &
            (t.ply >= game.moves.length) &
            t.retracted.equals(false),
        transaction: c.transaction,
      )) {
        if (method == 'retry') {
          await _keepVerdict(c, base, gone.copyWith(retracted: true));
        } else {
          await MoveAnalysis.db.deleteRow(c, gone, transaction: c.transaction);
          base.remove('analysis ${gone.id}');
        }
      }
      for (final verdict in [game.lastFeedback, game.opponentFeedback]) {
        if (verdict == null) continue;
        final mine = verdict.copyWith(userId: c.playerId);
        if (await MoveAnalysis.db.findById(
              c,
              mine.id!,
              transaction: c.transaction,
            ) ==
            null) {
          await MoveAnalysis.db.insertRow(c, mine, transaction: c.transaction);
        }
        await _keepVerdict(c, base, mine);
      }
      final state = await _state(c);
      await OfflineState.db.updateRow(
        c,
        state.copyWith(base: base),
        transaction: c.transaction,
      );
    });
  });

  /// Stores a game as the server has it.
  static Future<void> _keep(
    CoachContext c,
    Map<String, String> base,
    ChessGame game,
  ) async {
    await ChessGame.db.updateRow(c, game, transaction: c.transaction);
    final row = (await ChessGame.db.findById(
      c,
      game.id!,
      transaction: c.transaction,
    ))!;
    base['game ${row.id}'] = PlayerSync.fingerprint(row);
  }

  static Future<void> _keepVerdict(
    CoachContext c,
    Map<String, String> base,
    MoveAnalysis verdict,
  ) async {
    await MoveAnalysis.db.updateRow(c, verdict, transaction: c.transaction);
    final row = (await MoveAnalysis.db.findById(
      c,
      verdict.id!,
      transaction: c.transaction,
    ))!;
    base['analysis ${row.id}'] = PlayerSync.fingerprint(row);
  }

  /// Inside a transaction it needs the context of it: in a browser there is
  /// only one connection, and anything beside the transaction waits for ever.
  Future<OfflineState> _state([_DeviceContext? inside]) async =>
      (await OfflineState.db.findFirstRow(
        inside ?? _session,
        transaction: inside?.transaction,
      ))!;

  @override
  Future<PlayerData> changes() => _lock.synchronized(
    () async => PlayerSync.changes(_context, (await _state()).base),
  );

  @override
  Future<String?> owner() async => (await _state()).player;

  @override
  Future<void> replace(String player, PlayerData data, {bool games = true}) =>
      _lock.synchronized(() => _store(player, data, games: games));

  Future<void> _store(String? player, PlayerData data, {bool games = true}) =>
      _session.db.transaction((transaction) async {
        final c = _DeviceContext(_session, transaction);
        final base = await PlayerSync.replace(c, data, games: games);
        await OfflineState.db.deleteWhere(
          c,
          where: (t) => Constant.bool(true),
          transaction: c.transaction,
        );
        await OfflineState.db.insertRow(
          c,
          OfflineState(player: player, base: base),
          transaction: c.transaction,
        );
      });

  @override
  Future<void> close() async {
    await ChessEngine.instance.shutdown();
    await _session.close();
  }
}

Future<Object?> _nothing(Future<void> action) async {
  await action;
  return null;
}

// ignore: avoid_print
void _log(String message) => print(message);

/// The one player of this device.
class _DeviceContext extends CoachContext {
  _DeviceContext(this._session, [this.transaction]);

  final ClientDatabaseSession _session;

  @override
  final Transaction? transaction;

  static final _player = UuidValue.fromString(
    '00000000-0000-4000-8000-000000000001',
  );

  @override
  UuidValue get playerId => _player;

  /// He uses his own set phrases.
  @override
  CoachLanguageModel? get model => null;

  @override
  void warn(String message) => _log(message);

  @override
  Database get db => _session.db;

  @override
  LogQueryFunction? get logQuery => null;

  @override
  LogWarningFunction? get logWarning => null;
}
