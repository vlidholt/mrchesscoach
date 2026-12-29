import 'dart:async';

import 'package:mrchesscoach_server/src/chess/chess_engine.dart';
import 'package:mrchesscoach_server/src/generated/protocol.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  tearDownAll(ChessEngine.instance.shutdown);

  withServerpod(
    'Given two players',
    (sessionBuilder, endpoints) {
      late TestSessionBuilder alice;
      late TestSessionBuilder bob;

      Future<TestSessionBuilder> player(String name) async {
        final user = await const AuthUsers().create(sessionBuilder.build());
        final session = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            user.id.uuid,
            {},
          ),
        );
        await endpoints.account.setName(session, name);
        return session;
      }

      setUp(() async {
        alice = await player('Alice');
        bob = await player('Bob');
      });

      Future<MatchView> started({
        Tempo tempo = Tempo.rapid,
        bool rated = true,
      }) async {
        final invite = await endpoints.play.invite(
          alice,
          tempo,
          rated,
          PlayerColor.white,
        );
        return endpoints.play.acceptInvite(bob, invite.inviteCode!);
      }

      test(
        'when a friend accepts an invitation then the game begins',
        () async {
          final invite = await endpoints.play.invite(
            alice,
            Tempo.rapid,
            true,
            PlayerColor.white,
          );
          expect(invite.status, MatchStatus.waiting);
          expect(invite.inviteUrl, endsWith('/play/${invite.inviteCode}'));
          final info = await endpoints.play.inviteInfo(bob, invite.inviteCode!);
          expect(info!.hostName, 'Alice');
          expect(info.taken, isFalse);

          final match = await endpoints.play.acceptInvite(
            bob,
            invite.inviteCode!,
          );
          expect(match.status, MatchStatus.active);
          expect(match.myColor, PlayerColor.black);
          expect(match.opponent!.name, 'Alice');
          expect(match.chatAllowed, isTrue);
          expect(match.clockRunning, isFalse);
        },
      );

      test('when it is not their turn then a move is refused', () async {
        final match = await started();
        await expectLater(
          endpoints.play.move(bob, match.id, 'e7e5'),
          throwsA(isA<ChessGameException>()),
        );
        await expectLater(
          endpoints.play.move(alice, match.id, 'e2e5'),
          throwsA(isA<ChessGameException>()),
        );
      });

      test('when Black mates then the ratings change', () async {
        final match = await started();
        await endpoints.play.move(alice, match.id, 'f2f3');
        await endpoints.play.move(bob, match.id, 'e7e5');
        await endpoints.play.move(alice, match.id, 'g2g4');
        final end = await endpoints.play.move(bob, match.id, 'd8h4');
        expect(end.status, MatchStatus.blackWon);
        expect(end.endReason, MatchEndReason.checkmate);
        expect(end.ratingChange, greaterThan(50));
        final home = await endpoints.play.home(alice);
        final rapid = home.ratings.firstWhere((r) => r.tempo == Tempo.rapid);
        expect(rapid.rating, lessThan(1200));
        expect(rapid.losses, 1);
        expect(home.running, isEmpty);
        expect(home.finished.single.ratingChange, lessThan(0));
      });

      test('when the game is a friendly then ratings stay', () async {
        final match = await started(rated: false);
        await endpoints.play.move(alice, match.id, 'e2e4');
        await endpoints.play.move(bob, match.id, 'e7e5');
        final end = await endpoints.play.resign(alice, match.id);
        expect(end.status, MatchStatus.blackWon);
        expect(end.ratingChange, isNull);
      });

      test(
        'when someone leaves before the first moves then nobody loses',
        () async {
          final match = await started();
          await endpoints.play.move(alice, match.id, 'e2e4');
          final end = await endpoints.play.resign(bob, match.id);
          expect(end.status, MatchStatus.aborted);
          expect(end.ratingChange, isNull);
        },
      );

      test('when a clock has run out then the other player wins', () async {
        final match = await started(tempo: Tempo.blitz);
        await endpoints.play.move(alice, match.id, 'e2e4');
        await endpoints.play.move(bob, match.id, 'e7e5');
        final session = sessionBuilder.build();
        final row = await PlayerMatch.db.findById(session, match.id);
        await PlayerMatch.db.updateRow(
          session,
          row!.copyWith(
            turnStartedAt: DateTime.now().toUtc().subtract(
              const Duration(minutes: 4),
            ),
          ),
        );
        await expectLater(
          endpoints.play.move(alice, match.id, 'g1f3').then((m) => m.status),
          completion(MatchStatus.blackWon),
        );
        final home = await endpoints.play.home(bob);
        expect(home.finished.single.endReason, MatchEndReason.timeout);
        expect(home.finished.single.whiteMs, 0);
      });

      test('when a draw is offered and accepted then it is a draw', () async {
        final match = await started();
        await endpoints.play.move(alice, match.id, 'e2e4');
        await endpoints.play.move(bob, match.id, 'e7e5');
        final offered = await endpoints.play.draw(alice, match.id, true);
        expect(offered.status, MatchStatus.active);
        expect(offered.drawOfferedByMe, isTrue);
        final end = await endpoints.play.draw(bob, match.id, true);
        expect(end.status, MatchStatus.draw);
        expect(end.ratingChange, 0);
      });

      test('when both want a rematch then colours swap', () async {
        final match = await started();
        await endpoints.play.move(alice, match.id, 'e2e4');
        await endpoints.play.move(bob, match.id, 'e7e5');
        await endpoints.play.resign(alice, match.id);
        final offer = await endpoints.play.rematch(alice, match.id);
        expect(offer.rematchOfferedByMe, isTrue);
        final accepted = await endpoints.play.rematch(bob, match.id);
        final next = (await endpoints.play.home(bob)).running.single;
        expect(next.id, accepted.rematchId);
        expect(next.myColor, PlayerColor.white);
      });

      test('when both look for a quick match then they meet', () async {
        expect(await endpoints.play.seek(alice, Tempo.blitz), isNull);
        expect(await endpoints.play.seek(bob, Tempo.rapid), isNull);
        final id = await endpoints.play.seek(bob, Tempo.blitz);
        expect(id, isNotNull);
        expect(await endpoints.play.seek(alice, Tempo.blitz), id);
        final match = (await endpoints.play.home(alice)).running.single;
        expect(match.rated, isTrue);
        expect(match.chatAllowed, isFalse);
        await expectLater(
          endpoints.play.chat(alice, id!, 'Hi there'),
          throwsA(isA<ChessGameException>()),
        );
        final reaction = await endpoints.play.react(alice, id, 'hello');
        expect(reaction.reaction, 'hello');
      });

      test('when watching then moves and messages arrive', () async {
        final match = await started();
        final events = StreamIterator(endpoints.play.watch(bob, match.id));
        addTearDown(events.cancel);
        await events.moveNext();
        expect(events.current.match!.moves, isEmpty);
        await endpoints.play.move(alice, match.id, 'e2e4');
        do {
          await events.moveNext();
        } while (events.current.match?.moves.isEmpty ?? true);
        expect(events.current.match!.sanMoves, ['e4']);
        expect(events.current.match!.legalMoves, isNotEmpty);
        await endpoints.play.chat(alice, match.id, 'Nice shit, friend');
        do {
          await events.moveNext();
        } while (events.current.message == null);
        expect(events.current.message!.text, 'Nice ****, friend');
        expect(events.current.message!.mine, isFalse);
      });

      test('when reported then the two cannot meet or chat again', () async {
        final match = await started();
        await endpoints.play.chat(alice, match.id, 'Hello');
        await endpoints.play.report(bob, match.id, 'Rude');
        final report = await PlayerReport.db.findFirstRow(
          sessionBuilder.build(),
        );
        expect(report!.messages, ['Hello']);
        await expectLater(
          endpoints.play.chat(alice, match.id, 'Still there?'),
          throwsA(isA<ChessGameException>()),
        );
        expect(await endpoints.play.seek(alice, Tempo.blitz), isNull);
        expect(await endpoints.play.seek(bob, Tempo.blitz), isNull);
      });

      test(
        'when asking the coach about the running game then he is silent',
        () async {
          final match = await started();
          await endpoints.play.move(alice, match.id, 'e2e4');
          final view = await endpoints.play.move(bob, match.id, 'e7e5');
          await expectLater(
            endpoints.coach.ask(alice, view.fen, [], 'Best move?', [], null),
            throwsA(isA<ChessGameException>()),
          );
        },
      );

      test(
        'when a name is coarse or pretends to be the coach then it is refused',
        () async {
          for (final name in [
            'Coach',
            'x',
            r'Sh1t head',
            '1234',
            '<b>hi</b>',
          ]) {
            await expectLater(
              endpoints.account.setName(alice, name),
              throwsA(isA<ChessGameException>()),
              reason: name,
            );
          }
        },
      );
    },
    rollbackDatabase: RollbackDatabase.disabled,
    enableSessionLogging: false,
  );
}
