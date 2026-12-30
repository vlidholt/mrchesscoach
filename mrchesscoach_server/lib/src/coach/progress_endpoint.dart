import 'package:serverpod/serverpod.dart';

import '../../coach.dart';

/// The player's progress and the coach's suggestions.
class ProgressEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<PlayerProgress> progress(Session session) =>
      CoachProgress().progress(CoachContext(session));
}
