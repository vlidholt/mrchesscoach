import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mrchesscoach_flutter/sign_in_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

  test('the Mac app never looks into the keychain', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    // As it was left by a version that did use the keychain.
    SharedPreferences.setMockInitialValues({'signedIn': true});
    final asked = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          asked.add(call.method);
          return null;
        });

    final storage = SignInStorage();
    expect(await storage.get('auth'), isNull);
    await storage.rememberGuest('guest-1');
    await storage.set('auth', '{"user":"guest-1"}');
    expect(await SignInStorage().get('auth'), '{"user":"guest-1"}');
    await storage.set('auth', '{"user":"player-1"}');
    expect(await storage.get('auth'), '{"user":"player-1"}');
    expect(await SignInStorage().get('auth'), '{"user":"player-1"}');
    await storage.set('auth', null);
    expect(await storage.get('auth'), isNull);
    expect(asked, isEmpty);
  });
}
