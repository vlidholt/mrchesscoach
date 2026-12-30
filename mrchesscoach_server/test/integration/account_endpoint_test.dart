import 'package:mrchesscoach_server/src/account/account_service.dart';
import 'package:mrchesscoach_server/coach.dart';
import 'package:mrchesscoach_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart' show UuidValue;
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/anonymous.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  setUpAll(
    () => AuthServices.set(
      tokenManagerBuilders: [
        ServerSideSessionsConfig(sessionKeyHashPepper: 'only for tests'),
      ],
      identityProviderBuilders: [const AnonymousIdpConfig()],
      accountMergeConfig: const AccountMergeConfig(
        applicationMergeHandler: AccountService.mergeData,
      ),
    ),
  );
  tearDownAll(ChessEngine.instance.shutdown);

  withServerpod('Given a guest', (sessionBuilder, endpoints) {
    late TestSessionBuilder guest;
    late TestSessionBuilder member;

    TestSessionBuilder as(UuidValue id) => sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(id.uuid, {}),
    );

    setUp(() async {
      final session = sessionBuilder.build();
      final guestUser = await const AuthUsers().create(session);
      await AnonymousAccount.db.insertRow(
        session,
        AnonymousAccount(authUserId: guestUser.id),
      );
      guest = as(guestUser.id);
      member = as((await const AuthUsers().create(session)).id);
    });

    Puzzle puzzleAt(int difficulty, int level) {
      final id = PuzzleCatalog.instance.sagas[difficulty][level - 1];
      return PuzzleCatalog.instance.mateLevels[id.mateIn]![id.level - 1];
    }

    Future<PuzzleMoveResult> solve(
      TestSessionBuilder who,
      int difficulty,
      int level,
    ) async {
      final info = await endpoints.learn.puzzleLevel(who, difficulty, level);
      final puzzle = puzzleAt(difficulty, level);
      late PuzzleMoveResult result;
      for (var i = 1; i < puzzle.moves.length; i += 2) {
        result = await endpoints.learn.puzzleMove(
          who,
          info.id,
          puzzle.moves[i],
        );
      }
      return result;
    }

    test('when playing others then an account is asked for', () async {
      expect((await endpoints.account.me(guest)).guest, isTrue);
      expect((await endpoints.account.me(member)).guest, isFalse);
      await expectLater(
        endpoints.play.home(guest),
        throwsA(isA<SignInRequiredException>()),
      );
    });

    test('when solving levels then stars and the next level follow', () async {
      final first = await solve(guest, 0, 1);
      expect(first.solved, isTrue);
      expect(first.stars, 3);
      final info = await endpoints.learn.puzzleLevel(guest, 0, 2);
      expect(info.mateIn, puzzleAt(0, 2).solverMoves);
      expect((info.difficulty, info.level), (0, 2));
      await endpoints.learn.puzzleHint(guest, info.id, false);
      expect((await solve(guest, 0, 2)).stars, 3, reason: 'served again');
      await expectLater(
        endpoints.learn.puzzleLevel(guest, 0, 4),
        throwsA(isA<ChessGameException>()),
      );
      final home = await endpoints.learn.puzzleHome(guest);
      expect(home.sagas.first.nextLevel, 3);
      expect(home.sagas.first.nextMateIn, puzzleAt(0, 3).solverMoves);
      final next = await endpoints.learn.puzzleLevel(guest, 0, null);
      expect(next.level, 3);
      expect(home.sagas.first.stars, [3, 3]);
      expect(home.sagas.first.solved, 2);
      expect(home.dayStreak, 1);
    });

    test('when choosing a difficulty then its first level is open', () async {
      await solve(guest, 2, 1);
      await expectLater(
        endpoints.learn.puzzleLevel(guest, 3, 2),
        throwsA(isA<ChessGameException>()),
      );
      final home = await endpoints.learn.puzzleHome(guest);
      expect(home.difficulty, 2);
      expect([for (final s in home.sagas) s.nextLevel], [1, 1, 2, 1]);
    });

    test('when skipping then the next opens, and it can be solved', () async {
      await expectLater(
        endpoints.learn.skipLevel(guest, 0, 2),
        throwsA(isA<ChessGameException>()),
      );
      await endpoints.learn.skipLevel(guest, 0, 1);
      await endpoints.learn.skipLevel(guest, 0, 1);
      await solve(guest, 0, 2);
      var saga = (await endpoints.learn.puzzleHome(guest)).sagas.first;
      expect((saga.nextLevel, saga.solved), (3, 1));
      expect(saga.skipped, [1]);
      expect(saga.stars, [0, 3]);

      expect((await solve(guest, 0, 1)).stars, 3);
      await endpoints.learn.skipLevel(guest, 0, 1);
      saga = (await endpoints.learn.puzzleHome(guest)).sagas.first;
      expect(saga.skipped, isEmpty);
      expect(saga.stars, [3, 3], reason: 'a solved level stays solved');
      final progress = await endpoints.progress.progress(guest);
      expect(progress.puzzlesSolved, 2);
    });

    test('when hinted or wrong then a star is missing', () async {
      // The first level that takes two moves.
      var level = 1;
      while (puzzleAt(1, level).solverMoves != 2) {
        await endpoints.learn.skipLevel(guest, 1, level++);
      }
      final info = await endpoints.learn.puzzleLevel(guest, 1, level);
      final puzzle = puzzleAt(1, level);
      final wrong = info.legalMoves.keys.firstWhere(
        (m) => m != puzzle.moves[1] && !info.legalMoves[m]!.endsWith('#'),
      );
      final miss = await endpoints.learn.puzzleMove(guest, info.id, wrong);
      expect(miss.correct, isFalse);
      await endpoints.learn.puzzleMove(guest, info.id, puzzle.moves[1]);
      final hint = await endpoints.learn.puzzleHint(guest, info.id, false);
      expect(puzzle.moves[3], startsWith(hint.from));
      final end = await endpoints.learn.puzzleMove(
        guest,
        info.id,
        puzzle.moves[3],
      );
      expect(end.stars, 1);
    });

    test('when signing in then the progress of both is joined', () async {
      await solve(guest, 0, 1);
      await solve(guest, 0, 2);
      await solve(member, 0, 1);
      final game = await endpoints.game.startGame(
        guest,
        0,
        PlayerColor.white,
        true,
      );
      final ticket = await endpoints.account.guestTicket(guest);
      expect(await endpoints.account.guestTicket(member), isNull);

      expect(await endpoints.account.claimGuest(member, ticket!), isTrue);
      final home = await endpoints.learn.puzzleHome(member);
      expect(home.sagas.first.stars, [3, 3]);
      expect((await endpoints.game.activeGame(member))!.id, game.id);
      final progress = await endpoints.progress.progress(member);
      expect(progress.puzzlesSolved, 2, reason: 'both solved level 1');
      expect(await endpoints.account.claimGuest(member, ticket), isFalse);
    });

    test('when help was used then the trophy is gone', () async {
      final game = await endpoints.game.startGame(
        guest,
        0,
        PlayerColor.white,
        true,
      );
      expect(game.trophyPossible, isTrue);
      await endpoints.coach.threat(guest, game.id!);
      final after = await endpoints.game.getGame(guest, game.id!);
      expect(after.trophyPossible, isFalse);
    });

    test('when deleted then nothing is left', () async {
      await solve(member, 0, 1);
      await endpoints.account.delete(member);
      final home = await endpoints.learn.puzzleHome(member);
      expect(home.sagas.first.stars, isEmpty);
    });
  });
}
