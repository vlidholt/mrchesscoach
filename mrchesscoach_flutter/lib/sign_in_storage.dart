import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the sign-in of a guest in the preferences, and that of an account in
/// the [keychain]. On the Mac everything stays in the preferences, which lie
/// in the app's own sandbox: macOS asks for permission whenever an app looks
/// into the login keychain, and nobody expects that from a game of chess.
class SignInStorage implements KeyValueStorage {
  SignInStorage([KeyValueStorage? keychain])
    : keychain =
          keychain ??
          (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS
              ? const _Preferences('account')
              : FlutterSecureKeyValueStorage(_secureStorage));

  static const _secureStorage = FlutterSecureStorage(
    // A name of its own. Under the default one, apps find each other's items.
    iOptions: IOSOptions(
      accountName: _service,
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );
  static const _service = 'mrchesscoach.sign-in';
  static const _guest = 'guest';
  static const _guestId = 'guestId';
  static const _signedIn = 'signedIn';

  final KeyValueStorage keychain;

  /// Tells whose sign-in belongs in the preferences. To be called before it is
  /// stored.
  Future<void> rememberGuest(String userId) async =>
      (await SharedPreferences.getInstance()).setString(_guestId, userId);

  @override
  Future<String?> get(String key) async {
    final preferences = await SharedPreferences.getInstance();
    if (preferences.getBool(_signedIn) ?? false) {
      try {
        return await keychain.get(key);
      } on PlatformException {
        // Permission was refused: play on as a guest.
        return null;
      }
    }
    return preferences.getString('$_guest.$key');
  }

  @override
  Future<void> set(String key, String? value) async {
    final preferences = await SharedPreferences.getInstance();
    final signedIn = preferences.getBool(_signedIn) ?? false;
    final guestId = preferences.getString(_guestId);
    if (value != null && guestId != null && value.contains(guestId)) {
      await preferences.setString('$_guest.$key', value);
      // Or every start would look for the account, and make another guest.
      await preferences.setBool(_signedIn, false);
      return;
    }
    await preferences.remove('$_guest.$key');
    if (value == null && !signedIn) return;
    await keychain.set(key, value);
    await preferences.setBool(_signedIn, value != null);
  }
}

class _Preferences implements KeyValueStorage {
  const _Preferences(this.prefix);

  final String prefix;

  @override
  Future<String?> get(String key) async =>
      (await SharedPreferences.getInstance()).getString('$prefix.$key');

  @override
  Future<void> set(String key, String? value) async {
    final preferences = await SharedPreferences.getInstance();
    if (value == null) {
      await preferences.remove('$prefix.$key');
    } else {
      await preferences.setString('$prefix.$key', value);
    }
  }
}
