import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import '../play/match_service.dart';
import '../play/player_names.dart';
import 'account_service.dart';

/// Who is playing, and what happens to a guest's progress at the sign-in.
class AccountEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<AccountInfo> me(Session session) async {
    final userId = session.authenticated!.authUserId;
    final guest = await AccountService.isGuest(session, userId);
    final email = guest
        ? null
        : await EmailAccount.db.findFirstRow(
            session,
            where: (t) => t.authUserId.equals(userId),
          );
    final profile = await PlayerProfile.db.findFirstRow(
      session,
      where: (t) => t.userId.equals(userId),
    );
    return AccountInfo(guest: guest, email: email?.email, name: profile?.name);
  }

  /// A one-time secret that a guest asks for before signing in. After the
  /// sign-in, [claimGuest] moves the guest's progress to the account.
  Future<String?> guestTicket(Session session) async {
    final userId = session.authenticated!.authUserId;
    if (!await AccountService.isGuest(session, userId)) return null;
    return AccountService.createTicket(session, userId);
  }

  Future<bool> claimGuest(Session session, String ticket) async {
    final userId = await AccountService.requireAccount(session);
    return AccountService.claim(session, userId, ticket);
  }

  /// Sets the name that other players see.
  Future<AccountInfo> setName(Session session, String name) async {
    final userId = await AccountService.requireAccount(session);
    await PlayerNames.set(session, userId, name);
    return me(session);
  }

  /// Deletes the account with everything in it.
  Future<void> delete(Session session) async {
    final userId = session.authenticated!.authUserId;
    await MatchService.leaveAll(session, userId);
    await AccountService.delete(session, userId);
  }
}
