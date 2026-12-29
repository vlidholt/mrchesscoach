import 'package:mrchesscoach_shared/coach.dart';
import 'package:serverpod/serverpod.dart';

import '../server_context.dart';

/// The player's progress and the coach's suggestions.
class ProgressEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<PlayerProgress> progress(Session session) =>
      CoachProgress().progress(ServerContext(session));
}
