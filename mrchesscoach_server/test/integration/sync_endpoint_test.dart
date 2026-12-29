import 'package:mrchesscoach_server/src/server_context.dart';
import 'package:mrchesscoach_shared/coach.dart';
import 'package:serverpod/serverpod.dart' show UuidValue;
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  tearDownAll(ChessEngine.instance.shutdown);

  withServerpod('Given a player who was offline', (sessionBuilder, endpoints) {
    late TestSessionBuilder me;
    late UuidValue id;
    final nobody = UuidValue.fromString('00000000-0000-4000-8000-000000000001');
    final began = DateTime.utc(2026, 5, 1, 12);

    setUp(() async {
      id = (await const AuthUsers().create(sessionBuilder.build())).id;
      me = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(id.uuid, {}),
      );
    });

    PlayerData changes({
      List<ChessGame> games = const [],
      List<MoveAnalysis> analyses = const [],
      List<CoachTrophy> trophies = const [],
      List<LessonProgress> lessons = const [],
      List<MateLevelResult> levels = const [],
      List<PuzzleAttempt> attempts = const [],
    }) => PlayerData(
      games: games,
      analyses: analyses,
      trophies: trophies,
      lessons: lessons,
      levels: levels,
      days: [],
      attempts: attempts,
    );

    ChessGame game(
      List<String> moves, {
      int id = PlayerSync.deviceIds + 1,
      GameStatus status = GameStatus.active,
      int minutes = 0,
      int hints = 0,
    }) {
      final replay = ReplayedGame.fromMoves(moves);
      return ChessGame(
        id: id,
        userId: nobody,
        level: 1,
        playerColor: PlayerColor.white,
        moves: moves,
        sanMoves: replay.sanMoves,
        fen: replay.position.fen,
        status: status,
        hintsUsed: hints,
        createdAt: began,
        updatedAt: began.add(Duration(minutes: minutes)),
      );
    }

    const mate = [
      'e2e4', 'e7e5', 'd1h5', 'b8c6', 'f1c4', 'g8f6', 'h5f7', //
    ];

    test('when a new game arrives twice then it is there once, as theirs, and '
        'the trophy with it', () async {
      final sent = changes(
        games: [game(mate, status: GameStatus.playerWon)],
        trophies: [
          CoachTrophy(
            id: 9,
            userId: nobody,
            level: 1,
            gameId: PlayerSync.deviceIds + 1,
            moves: 4,
          ),
        ],
      );
      await endpoints.sync.upload(me, sent);
      final after = await endpoints.sync.upload(me, sent);
      expect(after.games.single.id, lessThan(PlayerSync.deviceIds));
      expect(after.games.single.userId, id);
      expect(after.trophies.single.gameId, after.games.single.id);
    });

    test('when a trophy was won with help then it stays away', () async {
      final after = await endpoints.sync.upload(
        me,
        changes(
          games: [game(mate, status: GameStatus.playerWon, hints: 1)],
          trophies: [
            CoachTrophy(
              userId: nobody,
              level: 1,
              gameId: PlayerSync.deviceIds + 1,
              moves: 4,
            ),
          ],
        ),
      );
      expect(after.trophies, isEmpty);
    });

    test('when a game went on in both places then the later one stays, and '
        'only one game runs', () async {
      var now = await endpoints.sync.upload(
        me,
        changes(games: [game(mate.sublist(0, 2))]),
      );
      final mine = now.games.single.id!;
      now = await endpoints.sync.upload(
        me,
        changes(games: [game(mate.sublist(0, 4), id: mine, minutes: 5)]),
      );
      expect(now.games.single.moves, hasLength(4));
      now = await endpoints.sync.upload(
        me,
        changes(games: [game(mate.sublist(0, 6), id: mine, minutes: 2)]),
      );
      expect(now.games.single.moves, hasLength(4));

      final other = game(
        ['d2d4', 'd7d5'],
        id: PlayerSync.deviceIds + 2,
        minutes: 9,
      ).copyWith(createdAt: began.add(const Duration(minutes: 8)));
      now = await endpoints.sync.upload(me, changes(games: [other]));
      expect(now.games.single.moves, ['d2d4', 'd7d5']);
      expect((await endpoints.game.activeGame(me))!.moves, ['d2d4', 'd7d5']);
    });

    test('when a game breaks the rules or belongs to somebody else then it is '
        'left out', () async {
      final other = (await const AuthUsers().create(sessionBuilder.build())).id;
      final theirs = await ChessGame.db.insertRow(
        ServerContext(sessionBuilder.build()),
        game(mate.sublist(0, 2)).copyWith(id: null, userId: other),
      );
      final after = await endpoints.sync.upload(
        me,
        changes(
          games: [
            game(['e2e4']).copyWith(moves: ['e2e5']),
            game(mate.sublist(0, 4), id: theirs.id!, minutes: 5),
          ],
        ),
      );
      expect(after.games, isEmpty);
      final untouched = await ChessGame.db.findById(
        ServerContext(sessionBuilder.build()),
        theirs.id!,
      );
      expect(untouched!.moves, hasLength(2));
      expect(untouched.userId, other);
    });

    test('when puzzles were solved then the rating follows once and the best '
        'stars stay', () async {
      PuzzleAttempt attempt(int minute, bool solved) => PuzzleAttempt(
        id: minute + 1,
        userId: nobody,
        puzzleId: 'p$minute',
        puzzleRating: 1500,
        themes: 'mate mateIn2',
        solved: solved,
        ratingAfter: 0,
        createdAt: began.add(Duration(minutes: minute)),
      );
      MateLevelResult level(int stars) => MateLevelResult(
        userId: nobody,
        mateIn: 2,
        level: 1,
        stars: stars,
        updatedAt: began,
      );
      final sent = changes(
        attempts: [attempt(2, true), attempt(1, true)],
        levels: [level(3)],
        lessons: [
          LessonProgress(
            userId: nobody,
            lessonId: 'x',
            kind: 'lesson',
            completed: true,
            attempts: 2,
          ),
        ],
      );
      final once = await endpoints.sync.upload(me, sent);
      expect(once.attempts, hasLength(2));
      expect(once.stats!.puzzleRating, greaterThan(800));
      final twice = await endpoints.sync.upload(
        me,
        sent.copyWith(levels: [level(1)]),
      );
      expect(twice.attempts, hasLength(2));
      expect(twice.stats!.puzzleRating, once.stats!.puzzleRating);
      expect(twice.levels.single.stars, 3);
      expect(twice.lessons.single.completed, isTrue);
      expect(twice.lessons.single.attempts, 2);
    });
  });
}
