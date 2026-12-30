import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import 'coach/coach_ai.dart';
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

/// Lets the coach work for the signed-in user of a request.
class CoachContext implements DatabaseSession {
  CoachContext(this.session, {Transaction? transaction})
    : _transaction = transaction;

  final Session session;
  final Transaction? _transaction;

  /// The player whose data this is.
  UuidValue get playerId => session.authenticated!.authUserId;

  /// The language model that words the coach's explanations, if there is one.
  /// Without it he uses his own set phrases.
  CoachLanguageModel? get model => CoachAi.model(session);

  /// Reports something that went wrong without stopping the game.
  void warn(String message) => session.log(message, level: LogLevel.warning);

  @override
  Database get db => session.db;

  // The tests roll their changes back through it.
  @override
  // ignore: invalid_use_of_visible_for_testing_member
  Transaction? get transaction => _transaction ?? session.transaction;

  @override
  LogQueryFunction? get logQuery => session.logQuery;

  @override
  LogWarningFunction? get logWarning => session.logWarning;
}
