import 'package:mrchesscoach_shared/coach.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import 'coach/coach_ai.dart';

/// Lets the coach work for the signed-in user of a request.
class ServerContext extends CoachContext {
  ServerContext(this.session, {Transaction? transaction})
    : _transaction = transaction;

  final Session session;
  final Transaction? _transaction;

  @override
  UuidValue get playerId => session.authenticated!.authUserId;

  @override
  CoachLanguageModel? get model => CoachAi.model(session);

  @override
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

/// Leaves out what only concerns the server: whose game it is, and what the
/// coach already knows about the next moves.
extension GameForPlayer on ChessGame {
  ChessGame get forPlayer => copyWith(
    userId: null,
    analysisCache: null,
    lastFeedback: lastFeedback?.forPlayer,
    opponentFeedback: opponentFeedback?.forPlayer,
  );
}

extension AnalysisForPlayer on MoveAnalysis {
  MoveAnalysis get forPlayer => copyWith(userId: null);
}
