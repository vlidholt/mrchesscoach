import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:mrchesscoach_shared/coach.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';

/// Guests and accounts. Everyone plays with an auth user of their own from the
/// start; a guest's is an anonymous one. When a guest signs in with an email
/// address, what they did moves over to that account.
abstract final class AccountService {
  static final _random = Random.secure();

  /// Users known to have an account. A guest never becomes one: signing in
  /// leads to another user.
  static final _accounts = <UuidValue>{};

  static Future<bool> isGuest(Session session, UuidValue userId) async {
    if (_accounts.contains(userId)) return false;
    final guest = await AnonymousAccount.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(userId),
    );
    if (guest != null) return true;
    _accounts.add(userId);
    return false;
  }

  /// The signed-in user, who must not be a guest.
  static Future<UuidValue> requireAccount(Session session) async {
    final userId = session.authenticated!.authUserId;
    if (await isGuest(session, userId)) {
      throw SignInRequiredException(message: 'Sign in to play other people.');
    }
    return userId;
  }

  /// A secret with which the guest's progress can be moved to an account.
  static Future<String> createTicket(Session session, UuidValue guestId) async {
    final secret = base64Url.encode(
      List.generate(32, (_) => _random.nextInt(256)),
    );
    await session.db.transaction((transaction) async {
      await GuestTicket.db.deleteWhere(
        session,
        where: (t) => t.guestId.equals(guestId),
        transaction: transaction,
      );
      await GuestTicket.db.insertRow(
        session,
        GuestTicket(secretHash: _hash(secret), guestId: guestId),
        transaction: transaction,
      );
    });
    return secret;
  }

  /// Moves the progress of the guest who got [secret] to [userId]. Returns
  /// false if the ticket is unknown, for example because it was used.
  static Future<bool> claim(
    Session session,
    UuidValue userId,
    String secret,
  ) => session.db.transaction((transaction) async {
    final used = await GuestTicket.db.deleteWhere(
      session,
      where: (t) => t.secretHash.equals(_hash(secret)),
      transaction: transaction,
    );
    final guestId = used.firstOrNull?.guestId;
    if (guestId == null || guestId == userId) return false;
    if (!await isGuest(session, guestId)) return false;
    await AuthServices.instance.accountMerger.merge(
      session,
      userToKeepId: userId,
      userToRemoveId: guestId,
      transaction: transaction,
    );
    return true;
  });

  static String _hash(String secret) =>
      sha256.convert(utf8.encode(secret)).toString();

  /// Moves everything the app stores from one user to another. Counts are
  /// added up, and of two results on the same thing the better one stays.
  static Future<void> mergeData(
    Session session, {
    required UuidValue userToKeepId,
    required UuidValue userToRemoveId,
    required Transaction transaction,
  }) async {
    final keep = userToKeepId;
    final from = userToRemoveId;

    // Only one game against the coach can be running: the latest.
    final running = await ChessGame.db.find(
      session,
      where: (t) =>
          t.userId.inSet({keep, from}) & t.status.equals(GameStatus.active),
      orderBy: (t) => t.updatedAt.desc(),
      transaction: transaction,
    );
    for (final game in running.skip(1)) {
      await ChessGame.db.updateRow(
        session,
        game.copyWith(
          status: GameStatus.abandoned,
          endReason: GameEndReason.abandoned,
          awaitingDecision: false,
        ),
        transaction: transaction,
      );
    }
    await ChessGame.db.updateWhere(
      session,
      where: (t) => t.userId.equals(from),
      columnValues: (t) => [t.userId(keep)],
      transaction: transaction,
    );
    await MoveAnalysis.db.updateWhere(
      session,
      where: (t) => t.userId.equals(from),
      columnValues: (t) => [t.userId(keep)],
      transaction: transaction,
    );
    await PuzzleAttempt.db.updateWhere(
      session,
      where: (t) => t.userId.equals(from),
      columnValues: (t) => [t.userId(keep)],
      transaction: transaction,
    );
    await _mergeStats(session, keep, from, transaction);

    final lessons = {
      for (final l in await LessonProgress.db.find(
        session,
        where: (t) => t.userId.equals(keep),
        transaction: transaction,
      ))
        l.lessonId: l,
    };
    for (final l in await LessonProgress.db.find(
      session,
      where: (t) => t.userId.equals(from),
      transaction: transaction,
    )) {
      final mine = lessons[l.lessonId];
      if (mine == null) {
        await LessonProgress.db.updateRow(
          session,
          l.copyWith(userId: keep),
          transaction: transaction,
        );
      } else {
        await LessonProgress.db.updateRow(
          session,
          mine.copyWith(
            completed: mine.completed || l.completed,
            attempts: mine.attempts + l.attempts,
          ),
          transaction: transaction,
        );
      }
    }
    await LessonProgress.db.deleteWhere(
      session,
      where: (t) => t.userId.equals(from),
      transaction: transaction,
    );

    final levels = {
      for (final r in await MateLevelResult.db.find(
        session,
        where: (t) => t.userId.equals(keep),
        transaction: transaction,
      ))
        (r.mateIn, r.level): r,
    };
    for (final r in await MateLevelResult.db.find(
      session,
      where: (t) => t.userId.equals(from),
      transaction: transaction,
    )) {
      final mine = levels[(r.mateIn, r.level)];
      if (mine == null) {
        await MateLevelResult.db.updateRow(
          session,
          r.copyWith(userId: keep),
          transaction: transaction,
        );
      } else if (r.stars > mine.stars) {
        await MateLevelResult.db.updateRow(
          session,
          mine.copyWith(stars: r.stars, updatedAt: r.updatedAt),
          transaction: transaction,
        );
      }
    }
    await MateLevelResult.db.deleteWhere(
      session,
      where: (t) => t.userId.equals(from),
      transaction: transaction,
    );

    final days = {
      for (final d in await DailyResult.db.find(
        session,
        where: (t) => t.userId.equals(keep),
        transaction: transaction,
      ))
        d.day: d,
    };
    for (final d in await DailyResult.db.find(
      session,
      where: (t) => t.userId.equals(from),
      transaction: transaction,
    )) {
      final mine = days[d.day];
      if (mine == null) {
        await DailyResult.db.updateRow(
          session,
          d.copyWith(userId: keep),
          transaction: transaction,
        );
      } else if (d.stars > mine.stars) {
        await DailyResult.db.updateRow(
          session,
          mine.copyWith(stars: d.stars),
          transaction: transaction,
        );
      }
    }
    await DailyResult.db.deleteWhere(
      session,
      where: (t) => t.userId.equals(from),
      transaction: transaction,
    );

    final trophies = {
      for (final t in await CoachTrophy.db.find(
        session,
        where: (t) => t.userId.equals(keep),
        transaction: transaction,
      ))
        t.level,
    };
    for (final t in await CoachTrophy.db.find(
      session,
      where: (t) => t.userId.equals(from),
      transaction: transaction,
    )) {
      if (trophies.contains(t.level)) {
        await CoachTrophy.db.deleteRow(session, t, transaction: transaction);
      } else {
        await CoachTrophy.db.updateRow(
          session,
          t.copyWith(userId: keep),
          transaction: transaction,
        );
      }
    }
    // Guests cannot play others, so there is nothing to move there.
  }

  static Future<void> _mergeStats(
    Session session,
    UuidValue keep,
    UuidValue from,
    Transaction transaction,
  ) async {
    Future<PlayerStats?> of(UuidValue id) => PlayerStats.db.findFirstRow(
      session,
      where: (t) => t.userId.equals(id),
      transaction: transaction,
    );
    final guest = await of(from);
    if (guest == null) return;
    final mine = await of(keep);
    if (mine == null) {
      await PlayerStats.db.updateRow(
        session,
        guest.copyWith(userId: keep),
        transaction: transaction,
      );
      return;
    }
    int solved(PlayerStats s) => s.puzzlesSolved + s.puzzlesFailed;
    final guestIsLater =
        (guest.lastActiveDay ?? '').compareTo(mine.lastActiveDay ?? '') > 0;
    await PlayerStats.db.updateRow(
      session,
      mine.copyWith(
        // The rating with more puzzles behind it knows the player better.
        puzzleRating: solved(guest) > solved(mine)
            ? guest.puzzleRating
            : mine.puzzleRating,
        puzzleStreak: max(mine.puzzleStreak, guest.puzzleStreak),
        bestPuzzleStreak: max(mine.bestPuzzleStreak, guest.bestPuzzleStreak),
        puzzlesSolved: mine.puzzlesSolved + guest.puzzlesSolved,
        puzzlesFailed: mine.puzzlesFailed + guest.puzzlesFailed,
        lastActiveDay: guestIsLater ? guest.lastActiveDay : mine.lastActiveDay,
        dayStreak: max(mine.dayStreak, guest.dayStreak),
      ),
      transaction: transaction,
    );
    await PlayerStats.db.deleteRow(session, guest, transaction: transaction);
  }

  /// Deletes a user with everything they did. Games against others stay for
  /// the opponent, without a name.
  static Future<void> delete(Session session, UuidValue userId) =>
      session.db.transaction((transaction) async {
        final games = await ChessGame.db.find(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
        );
        final ids = {for (final g in games) g.id!};
        if (ids.isNotEmpty) {
          await GameSummary.db.deleteWhere(
            session,
            where: (t) => t.gameId.inSet(ids),
            transaction: transaction,
          );
        }
        await MoveAnalysis.db.deleteWhere(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
        );
        await ChessGame.db.deleteWhere(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
        );
        await PuzzleAttempt.db.deleteWhere(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
        );
        await PlayerStats.db.deleteWhere(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
        );
        await LessonProgress.db.deleteWhere(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
        );
        await MateLevelResult.db.deleteWhere(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
        );
        await DailyResult.db.deleteWhere(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
        );
        await CoachTrophy.db.deleteWhere(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
        );
        await GuestTicket.db.deleteWhere(
          session,
          where: (t) => t.guestId.equals(userId),
          transaction: transaction,
        );
        await MatchMessage.db.deleteWhere(
          session,
          where: (t) => t.senderId.equals(userId),
          transaction: transaction,
        );
        await MatchSeek.db.deleteWhere(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
        );
        await PlayerRating.db.deleteWhere(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
        );
        await PlayerBlock.db.deleteWhere(
          session,
          where: (t) => t.userId.equals(userId) | t.blockedId.equals(userId),
          transaction: transaction,
        );
        await PlayerProfile.db.deleteWhere(
          session,
          where: (t) => t.userId.equals(userId),
          transaction: transaction,
        );
        await AuthUser.db.deleteWhere(
          session,
          where: (t) => t.id.equals(userId),
          transaction: transaction,
        );
      });
}
