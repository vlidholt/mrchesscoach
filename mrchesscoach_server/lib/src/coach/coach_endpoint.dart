import 'package:mrchesscoach_shared/coach.dart';
import 'package:serverpod/serverpod.dart';

import '../play/match_service.dart';
import '../server_context.dart';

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
  ) async => (await _coach.explainMove(
    ServerContext(session),
    gameId,
    ply,
  )).forPlayer;

  /// The verdicts recorded so far for a game, in move order.
  Future<List<MoveAnalysis>> moveVerdicts(Session session, int gameId) async =>
      [
        for (final m in await _coach.moveVerdicts(
          ServerContext(session),
          gameId,
        ))
          m.forPlayer,
      ];

  /// A hint for the player's move: 1 = the idea, 2 = the piece, 3 = the move.
  Future<CoachHint> hint(Session session, int gameId, int level) =>
      _coach.hint(ServerContext(session), gameId, level);

  /// What the opponent threatens: their best move if they could move again.
  Future<ThreatInsight> threat(Session session, int gameId) =>
      _coach.threat(ServerContext(session), gameId);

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
    final context = ServerContext(session);
    if (await MatchService.isPlaying(session, context.playerId, fen)) {
      throw ChessGameException(
        message: 'You are on your own in this one. Ask me when it is over.',
      );
    }
    return _coach.ask(context, fen, recentSan, question, history, studentColor);
  }

  /// A full review of a game. Missing verdicts are filled in first, so this
  /// can take a few seconds for older games.
  Future<GameReview> review(Session session, int gameId) async {
    final review = await _coach.review(ServerContext(session), gameId);
    return review.copyWith(moves: [for (final m in review.moves) m.forPlayer]);
  }
}
