import 'package:flutter/foundation.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

import 'coach_client.dart';
import 'dev/remote.dart';
import 'sign_in_storage.dart';

/// The Serverpod runner passes its address with
/// `--dart-define=SERVER_URL=...`; otherwise it comes from the
/// `assets/config.json` file, which the server fills in on the web.
final serverUrl = getServerUrl();

/// Talks to the server from anywhere in the app.
late final CoachClient client;

final signInStorage = SignInStorage();

/// Only prepares the client. The account signs in, see `account.dart`.
Future<void> initializeClient() async {
  final monitor = FlutterConnectivityMonitor();
  client = CoachClient(await serverUrl)
    ..connectivityMonitor = monitor
    ..authSessionManager = FlutterAuthSessionManager(
      storage: CachedClientAuthSuccessStorage(
        delegate: KeyValueClientAuthSuccessStorage(
          keyValueStorage: signInStorage,
        ),
      ),
    );
  monitor.addListener(client.networkChanged);
  if (kDebugMode) {
    DevRemote.on('network', (args) async {
      client.unplugged = args['off'] == 'true';
      return !await client.isReachable();
    });
  }
}
