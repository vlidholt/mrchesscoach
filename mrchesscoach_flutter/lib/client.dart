import 'package:flutter/foundation.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

import 'dev/remote.dart';
import 'offline/coach_client.dart';
import 'offline/device.dart';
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
  client = CoachClient(await serverUrl)
    ..device = playsOffline ? await openDevice() : null
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager(
      storage: CachedClientAuthSuccessStorage(
        delegate: KeyValueClientAuthSuccessStorage(
          keyValueStorage: signInStorage,
        ),
      ),
    );
  if (kDebugMode) {
    DevRemote.on('network', (args) async {
      client.unplugged = args['off'] == 'true';
      return client.offline.value;
    });
  }
}
