import 'package:serverpod_database/serverpod_database.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';

import 'generated/protocol.dart';

/// Generates text with a language model. Throws when the call fails.
abstract interface class CoachLanguageModel {
  Future<String?> generate({
    required String system,
    required String prompt,
    Map<String, Object?>? jsonSchema,
    List<CoachChatTurn> history = const [],
  });
}

/// Where the game is played: whose game it is, and the database it is kept
/// in. On the server that is a request, in the app the device itself.
abstract class CoachContext implements DatabaseSession {
  /// The player whose data this is.
  UuidValue get playerId;

  /// The language model that words the coach's explanations, if there is one.
  /// Without it he uses his own set phrases.
  CoachLanguageModel? get model;

  /// Reports something that went wrong without stopping the game.
  void warn(String message);
}
