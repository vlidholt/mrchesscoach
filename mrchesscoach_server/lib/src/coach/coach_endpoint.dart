import 'package:serverpod/serverpod.dart';

import '../../coach.dart';
import '../play/match_service.dart';

/// The AI coach: explanations, hints, threats, questions and reviews.
class CoachEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static final _coach = CoachTalk();

  /// The coach's explanation of the move at [ply] of a game. Cached.
  Future<MoveAnalysis> explainMove(
    Session session,
    int gameId,
    int ply,
  ) => _coach.explainMove(
    CoachContext(session),
    gameId,
    ply,
  );

  /// The verdicts recorded so far for a game, in move order.
  Future<List<MoveAnalysis>> moveVerdicts(Session session, int gameId) =>
      _coach.moveVerdicts(
        CoachContext(session),
        gameId,
      );

  /// A hint for the player's move: 1 = the idea, 2 = the piece, 3 = the move.
  Future<CoachHint> hint(Session session, int gameId, int level) =>
      _coach.hint(CoachContext(session), gameId, level);

  /// What the opponent threatens: their best move if they could move again.
  Future<ThreatInsight> threat(Session session, int gameId) =>
      _coach.threat(CoachContext(session), gameId);

  /// Answers a question about the position [fen]. About a game against
  /// another player, the coach says nothing.
  Future<String> ask(
    Session session,
    String fen,
    List<String> recentSan,
    String question,
    List<CoachChatTurn> history,
    PlayerColor? studentColor,
  ) async {
    final context = CoachContext(session);
    if (await MatchService.isPlaying(session, context.playerId, fen)) {
      throw ChessGameException(
        message: 'You are on your own in this one. Ask me when it is over.',
      );
    }
    return _coach.ask(context, fen, recentSan, question, history, studentColor);
  }

  /// A full review of a game. Missing verdicts are filled in first, so this
  /// can take a few seconds for older games.
  Future<GameReview> review(Session session, int gameId) =>
      _coach.review(CoachContext(session), gameId);
}
