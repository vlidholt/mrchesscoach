import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'client.dart';
import 'offline/coach_client.dart';

/// Who is playing. Everyone starts as a guest, with a user of their own on the
/// server, and only signs in to meet other players or to keep the progress.
class Account extends ChangeNotifier {
  Account._();
  static final instance = Account._();

  AccountInfo _info = AccountInfo(guest: true);
  AccountInfo get info => _info;
  bool get isGuest => _info.guest;

  /// Whether the player can meet others: signed in and with a name.
  bool get canMeet => !isGuest && _info.name != null;

  /// Counts the players of this session, so that a screen can start over when
  /// someone else plays.
  int get player => _player;
  int _player = 0;

  String? _ticket;

  /// Restores the sign-in or creates a guest. Without the server the device
  /// takes over; throws if it cannot.
  Future<void> start() async {
    await client.auth.initialize();
    try {
      await _meet().timeout(
        client.device == null
            ? const Duration(seconds: 20)
            : const Duration(seconds: 6),
      );
    } catch (error) {
      if (!isOffline(error) || !client.goOffline()) rethrow;
      final known = (await SharedPreferences.getInstance()).getString(_known);
      if (known != null && client.auth.isAuthenticated) {
        _set(AccountInfo.fromJson(jsonDecode(known) as Map<String, dynamic>));
      }
      return;
    }
    final offline = await client.device?.changes();
    if (offline != null && _hasContent(offline)) {
      // Played offline the last time, and closed before it was sent.
      client.goOffline();
      if (await client.reconnect()) return;
    }
    unawaited(client.copy(games: true));
  }

  static bool _hasContent(PlayerData data) =>
      data.stats != null ||
      data.games.isNotEmpty ||
      data.analyses.isNotEmpty ||
      data.lessons.isNotEmpty ||
      data.levels.isNotEmpty ||
      data.days.isNotEmpty ||
      data.attempts.isNotEmpty;

  Future<void> _meet() async {
    if (!client.auth.isAuthenticated) await _becomeGuest();
    await refresh();
  }

  /// Plays on the server again, with everything that was done offline. [free]
  /// tells whether no game is open. Returns whether it worked.
  Future<bool> reconnect({bool Function()? free}) async {
    if (!client.offline.value) return true;
    try {
      await _meet();
    } catch (error) {
      if (!isOffline(error)) debugPrint('Could not reconnect: $error');
      return false;
    }
    return client.reconnect(free: free);
  }

  static const _known = 'accountInfo';

  Future<void> _becomeGuest() async {
    final guest = await client.anonymousIdp.login();
    await signInStorage.rememberGuest(guest.authUserId.uuid);
    await client.auth.updateSignedInUser(guest);
  }

  Future<void> refresh() async => _set(await client.account.me());

  void _set(AccountInfo info) {
    _info = info;
    unawaited(
      SharedPreferences.getInstance().then(
        (store) => store.setString(_known, jsonEncode(info.toJson())),
      ),
    );
    notifyListeners();
  }

  /// Asks for the right to take the guest's progress along. To be called
  /// before the sign-in, since only the guest can ask.
  Future<void> prepareSignIn() async {
    if (!await reconnect()) {
      throw const ServerpodClientNetworkException('Offline');
    }
    if (isGuest) _ticket = await client.account.guestTicket();
  }

  /// The server signs nobody in who is already signed in, and a guest is. So
  /// the codes go over a connection of their own, and the guest stays as they
  /// are until it has worked.
  Future<Client> _outside() async => Client(await serverUrl);

  /// Sends a one-time code to [email].
  Future<UuidValue> sendCode(String email) async =>
      (await _outside()).emailIdp.startOtpLogin(email: email);

  /// Signs in with the [code] that was sent, or creates the account.
  Future<void> signIn(UuidValue request, String code) async {
    final outside = await _outside();
    final result = await outside.emailIdp.verifyOtpLoginCode(
      otpLoginRequestId: request,
      verificationCode: code,
    );
    final user = result.accountExists
        ? await outside.emailIdp.finishOtpLogin(otpLoginToken: result.token)
        : await outside.emailIdp.finishOtpRegistration(
            otpLoginToken: result.token,
          );
    await client.auth.updateSignedInUser(user);
    await completeSignIn();
  }

  /// Takes the guest's progress along after a sign-in.
  Future<void> completeSignIn() async {
    final ticket = _ticket;
    _ticket = null;
    if (ticket != null) {
      try {
        await client.account.claimGuest(ticket);
      } catch (error) {
        // The sign-in itself worked, so it stays.
        debugPrint('Could not move the progress: $error');
      }
    }
    _player++;
    await refresh();
    await client.copy(games: true);
  }

  Future<void> rename(String name) async =>
      _set(await client.account.setName(name));

  Future<void> signOut() async {
    await client.auth.signOutDevice();
    await _startOver();
  }

  /// Deletes the account with everything in it.
  Future<void> delete() async {
    await client.account.delete();
    await client.auth.updateSignedInUser(null);
    await _startOver();
  }

  Future<void> _startOver() async {
    await _becomeGuest();
    _player++;
    await refresh();
    await client.copy(games: true);
  }
}
