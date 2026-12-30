import 'package:serverpod/serverpod.dart';

import '../context.dart';
import '../generated/protocol.dart';
import 'move_classifier.dart';
import 'puzzles.dart';
import 'stats_service.dart';

/// The player's progress.
class CoachProgress {
  Future<PlayerProgress> progress(CoachContext context) async {
    final userId = context.playerId;
    final stats = await StatsService.load(context, userId);

    final games = await ChessGame.db.find(
      context,
      where: (t) =>
          t.userId.equals(userId) &
          t.status.notInSet({GameStatus.active, GameStatus.abandoned}) &
          t.lessonId.equals(null),
      orderBy: (t) => t.updatedAt.desc(),
      limit: 200,
    );
    final wins = games.where((g) => g.status == GameStatus.playerWon).length;
    final draws = games.where((g) => g.status == GameStatus.draw).length;

    final playerMoves = await MoveAnalysis.db.find(
      context,
      where: (t) =>
          t.userId.equals(userId) &
          t.byPlayer.equals(true) &
          t.retracted.equals(false),
      orderBy: (t) => t.createdAt.desc(),
      limit: 3000,
    );
    final recentGames = games.take(15).toList().reversed;
    final recentAccuracy = <double>[];
    for (final g in recentGames) {
      final moves = playerMoves.where((m) => m.gameId == g.id).toList();
      if (moves.length >= 3) {
        recentAccuracy.add(gameAccuracy(moves.map((m) => m.accuracy)));
      }
    }

    final classTotals = {
      for (final c in MoveClass.values)
        c.name: playerMoves.where((m) => m.classification == c).length,
    };

    final attempts = await PuzzleAttempt.db.find(
      context,
      where: (t) => t.userId.equals(userId),
      orderBy: (t) => t.createdAt.desc(),
      limit: 40,
    );
    final progressRows = await LessonProgress.db.find(
      context,
      where: (t) => t.userId.equals(userId) & t.completed.equals(true),
    );
    final levelsSolved = await MateLevelResult.db.count(
      context,
      where: (t) => t.userId.equals(userId) & (t.stars > 0),
    );
    // A level counts once, no matter how many tries it took.
    final tactics = await PuzzleAttempt.db.find(
      context,
      where: (t) => t.userId.equals(userId) & t.solved.equals(true),
    );
    final tacticsSolved = {
      for (final a in tactics)
        if (PuzzleCatalog.instance.isTactic(a.puzzleId)) a.puzzleId,
    }.length;
    final average = recentAccuracy.isEmpty
        ? null
        : recentAccuracy.reduce((a, b) => a + b) / recentAccuracy.length;

    return PlayerProgress(
      gamesPlayed: games.length,
      wins: wins,
      draws: draws,
      losses: games.length - wins - draws,
      recentAccuracy: recentAccuracy,
      averageAccuracy: average,
      puzzleRating: stats.puzzleRating,
      puzzleRatingHistory: [
        for (final a in attempts.reversed) a.ratingAfter,
      ],
      puzzlesSolved: tacticsSolved + levelsSolved,
      puzzlesFailed: stats.puzzlesFailed,
      puzzleStreak: stats.puzzleStreak,
      bestPuzzleStreak: stats.bestPuzzleStreak,
      dayStreak: StatsService.currentDayStreak(stats),
      classTotals: classTotals,
      lessonsCompleted: progressRows.where((r) => r.kind == 'lesson').length,
      openingsCompleted: progressRows.where((r) => r.kind == 'opening').length,
    );
  }
}
