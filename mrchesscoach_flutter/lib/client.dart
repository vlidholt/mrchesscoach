import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

import 'sign_in_storage.dart';

/// The Serverpod runner passes its address with
/// `--dart-define=SERVER_URL=...`; otherwise it comes from the
/// `assets/config.json` file, which the server fills in on the web.
final serverUrl = getServerUrl();

/// Talks to the server from anywhere in the app.
late final Client client;

final signInStorage = SignInStorage();

/// Only prepares the client. The account signs in, see `account.dart`.
Future<void> initializeClient() async {
  client = Client(await serverUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager(
      storage: CachedClientAuthSuccessStorage(
        delegate: KeyValueClientAuthSuccessStorage(
          keyValueStorage: signInStorage,
        ),
      ),
    );
}
