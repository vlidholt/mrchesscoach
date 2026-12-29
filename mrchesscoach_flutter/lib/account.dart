import 'package:flutter/foundation.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';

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

  /// Restores the sign-in or creates a guest. Throws if the server cannot be
  /// reached.
  Future<void> start() async {
    await client.auth.initialize();
    if (!client.auth.isAuthenticated) await _becomeGuest();
    await refresh();
  }

  Future<void> _becomeGuest() async {
    final guest = await client.anonymousIdp.login();
    await signInStorage.rememberGuest(guest.authUserId.uuid);
    await client.auth.updateSignedInUser(guest);
  }

  Future<void> refresh() async => _set(await client.account.me());

  void _set(AccountInfo info) {
    _info = info;
    notifyListeners();
  }

  /// Asks for the right to take the guest's progress along. To be called
  /// before the sign-in, since only the guest can ask.
  Future<void> prepareSignIn() async {
    if (isGuest) _ticket = await client.account.guestTicket();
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
  }
}
