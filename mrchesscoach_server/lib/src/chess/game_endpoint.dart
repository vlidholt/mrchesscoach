import 'package:serverpod/serverpod.dart';

import '../../coach.dart';

/// Plays chess against the coach. Every game belongs to the signed-in user,
/// and the server is the authority on the rules.
///
/// With the coach on, every move gets a verdict, and after a mistake the
/// game pauses until the player retries or plays on.
class GameEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static final _games = CoachGames();

  /// The difficulty levels, weakest first.
  Future<List<ChessLevel>> levels(Session session) =>
      _games.levels(CoachContext(session));

  /// Starts a new game. If [color] is null the side is picked at random.
  ///
  /// Any unfinished game is marked as abandoned. When the player is Black,
  /// the coach has already made his first move in the returned game.
  Future<ChessGame> startGame(
    Session session,
    int level,
    PlayerColor? color,
    bool coachEnabled,
  ) => _games.startGame(
    CoachContext(session),
    level,
    color,
    coachEnabled,
  );

  /// The user's unfinished game, if any.
  Future<ChessGame?> activeGame(Session session) =>
      _games.activeGame(CoachContext(session));

  /// The user's finished games, most recent first.
  Future<List<ChessGame>> finishedGames(Session session) =>
      _games.finishedGames(CoachContext(session));

  /// The strengths of the coach the player has beaten without help or undo.
  Future<List<CoachTrophy>> trophies(Session session) =>
      _games.trophies(CoachContext(session));

  /// The player looks at the best move after a mistake.
  Future<void> showBest(Session session, int gameId) =>
      _games.showBest(CoachContext(session), gameId);

  /// One of the user's games.
  Future<ChessGame> getGame(Session session, int gameId) =>
      _games.getGame(CoachContext(session), gameId);

  /// Plays the player's [uci] move. With the coach on and a mistake played,
  /// the game pauses (`awaitingDecision`); otherwise the coach replies.
  Future<ChessGame> move(Session session, int gameId, String uci) =>
      _games.move(CoachContext(session), gameId, uci);

  /// Takes back the move the coach paused on, so the player can try again.
  Future<ChessGame> retry(Session session, int gameId) =>
      _games.retry(CoachContext(session), gameId);

  /// Keeps the move the coach paused on and lets him reply.
  Future<ChessGame> playOn(Session session, int gameId) =>
      _games.playOn(CoachContext(session), gameId);

  /// Takes back the player's last move (and the coach's reply to it).
  ///
  /// Also reopens a game that ended on the board, but not a resigned one.
  Future<ChessGame> undo(Session session, int gameId) =>
      _games.undo(CoachContext(session), gameId);

  /// Resigns the game.
  Future<ChessGame> resign(Session session, int gameId) =>
      _games.resign(CoachContext(session), gameId);
}
