import 'package:mrchesscoach_shared/coach.dart';
import 'package:serverpod/serverpod.dart';

import '../server_context.dart';

/// Openings, lessons, puzzles and the mistake trainer.
class LearnEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static final _lessons = CoachLessons();

  /// The opening courses.
  Future<List<OpeningSummary>> openings(Session session) =>
      _lessons.openings(ServerContext(session));

  /// One opening course with its moves and commentary.
  Future<OpeningCourseInfo> opening(Session session, String id) =>
      _lessons.opening(ServerContext(session), id);

  /// Marks an opening's drill as completed.
  Future<void> completeOpening(Session session, String id) =>
      _lessons.completeOpening(ServerContext(session), id);

  /// Which of the rules lessons the player has finished.
  Future<List<String>> rulesDone(Session session) =>
      _lessons.rulesDone(ServerContext(session));

  /// Marks a rules lesson as finished.
  Future<void> completeRules(Session session, String id) =>
      _lessons.completeRules(ServerContext(session), id);

  /// The legal moves in [fen], UCI to SAN (the app has no move generator).
  Future<Map<String, String>> legalMoves(Session session, String fen) =>
      _lessons.legalMoves(ServerContext(session), fen);

  /// Starts a coached game from the end of an opening's main line.
  Future<ChessGame> startOpeningGame(
    Session session,
    String id,
    int level,
  ) async => (await _lessons.startOpeningGame(
    ServerContext(session),
    id,
    level,
  )).forPlayer;

  /// The endgame and middlegame lessons.
  Future<List<LessonInfo>> lessons(Session session) =>
      _lessons.lessons(ServerContext(session));

  /// Starts a lesson: a game from the lesson's position against
  /// the coach at full strength.
  Future<ChessGame> startLesson(Session session, String id) async =>
      (await _lessons.startLesson(ServerContext(session), id)).forPlayer;

  /// The puzzle sets, with the player's results on each.
  Future<List<PuzzleTheme>> puzzleSets(Session session) =>
      _lessons.puzzleSets(ServerContext(session));

  /// The next puzzle from [setKey], matched to the player's rating.
  Future<PuzzleInfo> nextPuzzle(Session session, String setKey) =>
      _lessons.nextPuzzle(ServerContext(session), setKey);

  /// What the puzzle menu shows.
  Future<PuzzleHome> puzzleHome(Session session) =>
      _lessons.puzzleHome(ServerContext(session));

  /// A level on the ladder of checkmates in [mateIn]. Open are the first level
  /// of every chapter, solved ones, and those that follow a solved one.
  Future<PuzzleInfo> mateLevel(Session session, int mateIn, int level) =>
      _lessons.mateLevel(ServerContext(session), mateIn, level);

  /// The puzzle of the day, the same for everyone.
  Future<PuzzleInfo> dailyPuzzle(Session session) =>
      _lessons.dailyPuzzle(ServerContext(session));

  /// Helps with the current puzzle: first the piece to move, then the move.
  Future<PuzzleHint> puzzleHint(
    Session session,
    String puzzleId,
    bool wholeMove,
  ) => _lessons.puzzleHint(ServerContext(session), puzzleId, wholeMove);

  /// Checks the solver's move in the current puzzle.
  Future<PuzzleMoveResult> puzzleMove(
    Session session,
    String puzzleId,
    String uci,
  ) => _lessons.puzzleMove(ServerContext(session), puzzleId, uci);

  /// The coach explains why the last wrong move in the puzzle fails.
  Future<String> explainPuzzle(Session session, String puzzleId) =>
      _lessons.explainPuzzle(ServerContext(session), puzzleId);

  /// The next position from the player's games where they went wrong.
  Future<MistakeDrill?> nextMistake(Session session) =>
      _lessons.nextMistake(ServerContext(session));

  /// Checks a move in a mistake drill. Any move about as good as the
  /// engine's best counts.
  Future<MistakeDrillResult> mistakeMove(
    Session session,
    int analysisId,
    String uci,
  ) => _lessons.mistakeMove(ServerContext(session), analysisId, uci);
}
