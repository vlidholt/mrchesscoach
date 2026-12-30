import 'package:serverpod/serverpod.dart';

import '../../coach.dart';

/// Openings, lessons, puzzles and the mistake trainer.
class LearnEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static final _lessons = CoachLessons();

  /// The opening courses.
  Future<List<OpeningSummary>> openings(Session session) =>
      _lessons.openings(CoachContext(session));

  /// One opening course with its moves and commentary.
  Future<OpeningCourseInfo> opening(Session session, String id) =>
      _lessons.opening(CoachContext(session), id);

  /// Marks an opening's drill as completed.
  Future<void> completeOpening(Session session, String id) =>
      _lessons.completeOpening(CoachContext(session), id);

  /// Which of the rules lessons the player has finished.
  Future<List<String>> rulesDone(Session session) =>
      _lessons.rulesDone(CoachContext(session));

  /// Marks a rules lesson as finished.
  Future<void> completeRules(Session session, String id) =>
      _lessons.completeRules(CoachContext(session), id);

  /// The legal moves in [fen], UCI to SAN (the app has no move generator).
  Future<Map<String, String>> legalMoves(Session session, String fen) =>
      _lessons.legalMoves(CoachContext(session), fen);

  /// Starts a coached game from the end of an opening's main line.
  Future<ChessGame> startOpeningGame(
    Session session,
    String id,
    int level,
  ) => _lessons.startOpeningGame(
    CoachContext(session),
    id,
    level,
  );

  /// The endgame and middlegame lessons.
  Future<List<LessonInfo>> lessons(Session session) =>
      _lessons.lessons(CoachContext(session));

  /// Starts a lesson: a game from the lesson's position against
  /// the coach at full strength.
  Future<ChessGame> startLesson(Session session, String id) =>
      _lessons.startLesson(CoachContext(session), id);

  /// The puzzle sets, with the player's results on each.
  Future<List<PuzzleTheme>> puzzleSets(Session session) =>
      _lessons.puzzleSets(CoachContext(session));

  /// The next puzzle from [setKey], matched to the player's rating.
  Future<PuzzleInfo> nextPuzzle(Session session, String setKey) =>
      _lessons.nextPuzzle(CoachContext(session), setKey);

  /// What the page of the puzzles shows.
  Future<PuzzleHome> puzzleHome(Session session) =>
      _lessons.puzzleHome(CoachContext(session));

  /// A level of the checkmate puzzles. Open are the levels that were solved or
  /// skipped, and the one after them, which is also the one without [level].
  Future<PuzzleInfo> puzzleLevel(Session session, int difficulty, int? level) =>
      _lessons.puzzleLevel(CoachContext(session), difficulty, level);

  /// Leaves a level for later, which opens the next one.
  Future<void> skipLevel(Session session, int difficulty, int level) =>
      _lessons.skipLevel(CoachContext(session), difficulty, level);

  /// Helps with the current puzzle: first the piece to move, then the move.
  Future<PuzzleHint> puzzleHint(
    Session session,
    String puzzleId,
    bool wholeMove,
  ) => _lessons.puzzleHint(CoachContext(session), puzzleId, wholeMove);

  /// Checks the solver's move in the current puzzle.
  Future<PuzzleMoveResult> puzzleMove(
    Session session,
    String puzzleId,
    String uci,
  ) => _lessons.puzzleMove(CoachContext(session), puzzleId, uci);

  /// The coach explains why the last wrong move in the puzzle fails.
  Future<String> explainPuzzle(Session session, String puzzleId) =>
      _lessons.explainPuzzle(CoachContext(session), puzzleId);

  /// The next position from the player's games where they went wrong.
  Future<MistakeDrill?> nextMistake(Session session) =>
      _lessons.nextMistake(CoachContext(session));

  /// Checks a move in a mistake drill. Any move about as good as the
  /// engine's best counts.
  Future<MistakeDrillResult> mistakeMove(
    Session session,
    int analysisId,
    String uci,
  ) => _lessons.mistakeMove(CoachContext(session), analysisId, uci);
}
