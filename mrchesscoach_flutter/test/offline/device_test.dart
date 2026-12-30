@TestOn('mac-os || linux || windows')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mrchesscoach_flutter/offline/local_device.dart';
import 'package:mrchesscoach_shared/coach.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart' show UuidValue;

void main() {
  late Directory directory;
  late LocalDevice device;

  Future<T> call<T>(
    String endpoint,
    String method, [
    Map<String, dynamic> args = const {},
  ]) async => device.call<T>(endpoint, method, args);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('coach');
    device = await LocalDevice.open('${directory.path}/offline.db');
  });
  tearDown(() async {
    await device.close();
    await directory.delete(recursive: true);
  });

  bool empty(PlayerData d) =>
      d.stats == null &&
      d.games.isEmpty &&
      d.analyses.isEmpty &&
      d.levels.isEmpty &&
      d.attempts.isEmpty;

  test('Given a new device then every page of the game opens', () async {
    expect(await call<List<ChessLevel>>('game', 'levels'), hasLength(8));
    expect(await call<ChessGame?>('game', 'activeGame'), isNull);
    expect(await call<List<ChessGame>>('game', 'finishedGames'), isEmpty);
    expect(await call<List<CoachTrophy>>('game', 'trophies'), isEmpty);
    final home = await call<PuzzleHome>('learn', 'puzzleHome');
    expect(home.ladders, hasLength(4));
    expect(await call<List<OpeningSummary>>('learn', 'openings'), isNotEmpty);
    expect(await call<List<PuzzleTheme>>('learn', 'puzzleSets'), isNotEmpty);
    expect(await call<List<LessonInfo>>('learn', 'lessons'), isNotEmpty);
    await call<PlayerProgress>('progress', 'progress');
  });

  test('Given a game when a blunder is played then the coach pauses it, '
      'explains it and takes it back', () async {
    var game = await call<ChessGame>('game', 'startGame', {
      'level': 2,
      'color': PlayerColor.white,
      'coachEnabled': true,
    });
    expect(game.id, greaterThan(PlayerSync.deviceIds));
    expect(game.legalMoves, hasLength(20));
    // His replies vary, but giving the queen away is always a blunder.
    for (final moves in [
      ['e2e4'],
      ['d1h5'],
      ['h5f7', 'h5h7', 'h5g6', 'h5h6'],
    ]) {
      final uci = moves.firstWhere(game.legalMoves!.containsKey);
      game = await call('game', 'move', {'gameId': game.id, 'uci': uci});
      if (game.awaitingDecision) break;
    }
    expect(game.awaitingDecision, isTrue);
    final explained = await call<MoveAnalysis>('coach', 'explainMove', {
      'gameId': game.id,
      'ply': game.lastFeedback!.ply,
    });
    expect(explained.explanation, isNotEmpty);
    game = await call('game', 'retry', {'gameId': game.id});
    expect(game.awaitingDecision, isFalse);

    final hint = await call<CoachHint>('coach', 'hint', {
      'gameId': game.id,
      'level': 3,
    });
    expect(hint.text, isNotEmpty);
    final answer = await call<String>('coach', 'ask', {
      'fen': game.fen,
      'recentSan': game.sanMoves,
      'question': 'What should I do?',
      'history': <CoachChatTurn>[],
      'studentColor': PlayerColor.white,
    });
    expect(answer, isNotEmpty);
    printOnFailure(answer);

    // It is the only thing to send, and all of it.
    final changes = await device.changes();
    expect(changes.games.single.id, game.id);
    expect(changes.analyses, isNotEmpty);

    game = await call('game', 'resign', {'gameId': game.id});
    final review = await call<GameReview>('coach', 'review', {
      'gameId': game.id,
    });
    expect(review.summary, contains('•'));
  });

  test('Given a puzzle that was begun on the server when the device takes over '
      'then it goes on where it was', () async {
    final puzzle = PuzzleCatalog.instance.mateLevels[2]!.first;
    final info = await call<PuzzleInfo>('learn', 'mateLevel', {
      'mateIn': 2,
      'level': 1,
    });
    await device.resumePuzzle(info, step: 3, slips: 1, rated: false);
    final result = await call<PuzzleMoveResult>('learn', 'puzzleMove', {
      'puzzleId': puzzle.id,
      'uci': puzzle.moves[3],
    });
    expect(result.solved, isTrue);
    expect(result.stars, 2);
    final changes = await device.changes();
    expect(changes.levels.single.stars, 2);
    expect(changes.attempts.single.solved, isTrue);
    expect(changes.stats, isNotNull);
  });

  test('Given a copy of the server when nothing is done then nothing is sent, '
      'and a followed game is no change', () async {
    final now = DateTime.now().toUtc();
    final someone = UuidValue.fromString(
      '10000000-0000-4000-8000-000000000001',
    );
    final game = ChessGame(
      id: 7,
      level: 1,
      playerColor: PlayerColor.white,
      moves: ['e2e4', 'e7e5'],
      sanMoves: ['e4', 'e5'],
      fen: ReplayedGame.fromMoves(['e2e4', 'e7e5']).position.fen,
      status: GameStatus.active,
      createdAt: now,
      updatedAt: now,
    );
    await device.replace(
      'someone',
      PlayerData(
        stats: PlayerStats(userId: someone, puzzleRating: 1234),
        games: [game],
        analyses: [],
        trophies: [],
        lessons: [],
        levels: [
          MateLevelResult(
            id: 3,
            userId: someone,
            mateIn: 1,
            level: 1,
            stars: 3,
            updatedAt: now,
          ),
        ],
        days: [],
        attempts: [],
      ),
    );
    expect(await device.owner(), 'someone');
    expect(empty(await device.changes()), isTrue);

    final next = game.copyWith(
      moves: [...game.moves, 'g1f3', 'b8c6'],
      sanMoves: [...game.sanMoves, 'Nf3', 'Nc6'],
      fen: ReplayedGame.fromMoves([
        'e2e4',
        'e7e5',
        'g1f3',
        'b8c6',
      ]).position.fen,
      updatedAt: now.add(const Duration(seconds: 5)),
    );
    await device.follow('move', next);
    expect(empty(await device.changes()), isTrue);

    // Now the connection breaks, and the same game goes on here.
    final moved = await call<ChessGame>('game', 'move', {
      'gameId': 7,
      'uci': 'f1b5',
    });
    expect(moved.moves, hasLength(6));
    expect((await device.changes()).games.single.id, 7);
  });
}
