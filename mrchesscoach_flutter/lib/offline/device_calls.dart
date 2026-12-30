import 'package:mrchesscoach_shared/mrchesscoach_shared.dart';

/// Plays, coaches and keeps score without the server, by the same rules and
/// with the same strength.
abstract interface class Device {
  /// The parts of the server that the device can stand in for.
  static const endpoints = {'game', 'coach', 'learn', 'progress'};

  /// Whether it can take over now. A browser first has to fetch what it needs.
  bool get available;

  /// Answers a call that would have gone to the server.
  Future<T> call<T>(
    String endpoint,
    String method,
    Map<String, dynamic> args,
  );

  /// Goes on with the puzzle that was being solved when the connection broke.
  Future<void> resumePuzzle(
    PuzzleInfo puzzle, {
    required int step,
    required int slips,
    required bool rated,
  });

  /// Keeps up with a game that is played on the server.
  Future<void> follow(String method, ChessGame game);

  /// What was done here since [replace].
  Future<PlayerData> changes();

  /// Whose data this is, or null if it never came from a server.
  Future<String?> owner();

  /// Takes over the server's data of [player], all but the [games] if so asked.
  Future<void> replace(String player, PlayerData data, {bool games = true});

  Future<void> close();
}
