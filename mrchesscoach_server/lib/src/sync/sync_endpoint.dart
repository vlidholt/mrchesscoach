import 'package:mrchesscoach_shared/coach.dart';
import 'package:serverpod/serverpod.dart';

import '../server_context.dart';

/// Lets a device play on without the server, and takes back what was done.
class SyncEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Everything a device needs to go on alone. The [games] are most of it, and
  /// a device that follows them has them already.
  Future<PlayerData> download(Session session, bool games) =>
      PlayerSync.collect(ServerContext(session), games: games);

  /// Takes over what was done offline and returns everything as it is now.
  Future<PlayerData> upload(Session session, PlayerData changes) async {
    await session.db.transaction(
      (transaction) => PlayerSync.apply(
        ServerContext(session, transaction: transaction),
        changes,
      ),
    );
    return PlayerSync.collect(ServerContext(session));
  }
}
