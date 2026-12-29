import 'package:mrchesscoach_server/src/account/account_service.dart';
import 'package:mrchesscoach_server/src/chess/chess_engine.dart';
import 'package:mrchesscoach_server/src/coach/puzzles.dart';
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

    Future<PuzzleMoveResult> solve(
      TestSessionBuilder who,
      int mateIn,
      int level,
    ) async {
      final info = await endpoints.learn.mateLevel(who, mateIn, level);
      final puzzle = PuzzleCatalog.instance.mateLevels[mateIn]![level - 1];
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
      final first = await solve(guest, 1, 1);
      expect(first.solved, isTrue);
      expect(first.stars, 3);
      final info = await endpoints.learn.mateLevel(guest, 1, 2);
      expect(info.mateIn, 1);
      await endpoints.learn.puzzleHint(guest, info.id, false);
      expect((await solve(guest, 1, 2)).stars, 3, reason: 'served again');
      await expectLater(
        endpoints.learn.mateLevel(guest, 1, 5),
        throwsA(isA<ChessGameException>()),
      );
      final home = await endpoints.learn.puzzleHome(guest);
      expect(home.ladders.first.nextLevel, 3);
      expect(home.ladders.first.stars, [3, 3]);
      expect(home.dailyStars, isNull);
    });

    test('when a chapter begins then it is open before the others', () async {
      final chapter =
          PuzzleCatalog.instance.mateLevels[1]!.length ~/
          PuzzleCatalog.chapters;
      await expectLater(
        endpoints.learn.mateLevel(guest, 1, chapter + 2),
        throwsA(isA<ChessGameException>()),
      );
      await solve(guest, 1, chapter + 1);
      await endpoints.learn.mateLevel(guest, 1, chapter + 2);
      var home = await endpoints.learn.puzzleHome(guest);
      expect(home.ladders.first.chapterLevels, chapter);
      expect(home.ladders.first.nextLevel, chapter + 2);
      expect(home.ladders.first.totalStars, 3);
      // Going back to the start goes on from there.
      await solve(guest, 1, 1);
      home = await endpoints.learn.puzzleHome(guest);
      expect(home.ladders.first.nextLevel, 2);
      expect(home.ladders.first.stars.length, chapter + 1);
    });

    test('when hinted or wrong then a star is missing', () async {
      final info = await endpoints.learn.mateLevel(guest, 2, 1);
      final puzzle = PuzzleCatalog.instance.mateLevels[2]!.first;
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
      await solve(guest, 1, 1);
      await solve(guest, 1, 2);
      await solve(member, 1, 1);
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
      expect(home.ladders.first.stars, [3, 3]);
      expect((await endpoints.game.activeGame(member))!.id, game.id);
      final progress = await endpoints.progress.progress(member);
      expect(progress.puzzlesSolved, 3);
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
      await solve(member, 1, 1);
      await endpoints.account.delete(member);
      final home = await endpoints.learn.puzzleHome(member);
      expect(home.ladders.first.stars, isEmpty);
    });
  });
}
