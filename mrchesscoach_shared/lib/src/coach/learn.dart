import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:serverpod_database/serverpod_database.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';

import '../chess/chess_engine.dart';
import '../chess/chess_rules.dart';
import '../chess/games.dart';
import '../chess/levels.dart';
import '../context.dart';
import '../generated/protocol.dart';
import 'coach_writer.dart';
import 'content/catalog.dart';
import 'content/lessons.dart';
import 'content/openings.dart';
import 'move_classifier.dart';
import 'position_facts.dart';
import 'puzzles.dart';
import 'stats_service.dart';

/// The puzzle a user is solving right now.
class _ActivePuzzle {
  _ActivePuzzle(
    this.puzzle,
    this.position, {
    this.mateIn,
    this.level,
    this.day,
    this.rates = true,
  });

  final Puzzle puzzle;

  /// The level this is, on the ladder of checkmates in [mateIn].
  final int? mateIn;
  final int? level;

  /// The day this is the daily puzzle of.
  final String? day;

  /// Whether the result changes the rating: not when a solved level is
  /// played again.
  final bool rates;

  /// Wrong moves and hints, each of which costs a star.
  int slips = 0;

  /// The position the solver has to move in.
  Position position;

  /// Index in [Puzzle.moves] of the solver's next move.
  int step = 1;

  /// The result has been counted: at the first wrong move or at the end.
  bool rated = false;

  /// The last wrong move and the position it was played in.
  ({Position position, String uci})? lastWrong;
}

/// Openings, lessons, puzzles and the mistake trainer.
class CoachLessons {
  static final _active = <UuidValue, _ActivePuzzle>{};

  // ---------------------------------------------------------------------------
  // Openings

  /// The opening courses.
  Future<List<OpeningSummary>> openings(CoachContext context) async {
    final done = await StatsService.completedLessons(context, _user(context));
    final catalog = PuzzleCatalog.instance;
    return [
      for (final c in openingCourses)
        courseSummary(
          c,
          trapCount: catalog.countFor('opening:${c.lichessFamily}'),
          completed: done.contains(c.id),
        ),
    ];
  }

  /// One opening course with its moves and commentary.
  Future<OpeningCourseInfo> opening(CoachContext context, String id) async {
    final course = courseById(id);
    if (course == null) {
      throw ChessGameException(message: 'Unknown opening: $id');
    }
    final done = await StatsService.completedLessons(context, _user(context));
    return courseInfo(course, completed: done.contains(id));
  }

  /// Marks an opening's drill as completed.
  Future<void> completeOpening(CoachContext context, String id) async {
    if (courseById(id) == null) return;
    await StatsService.lessonProgress(
      context,
      _user(context),
      lessonId: id,
      kind: 'opening',
      completed: true,
    );
    await StatsService.touch(context, _user(context));
  }

  /// The rules lessons, which the app holds itself.
  static const _rules = {
    'rook', 'bishop', 'queen', 'king', 'knight', 'pawn', 'taking', 'check', //
    'escape', 'mate', 'castling', 'promotion', 'passing', 'draw', 'opening', //
  };

  /// Which of the rules lessons the player has finished.
  Future<List<String>> rulesDone(CoachContext context) async {
    final done = await StatsService.completedLessons(context, _user(context));
    return [
      for (final id in _rules)
        if (done.contains('rules/$id')) id,
    ];
  }

  /// Marks a rules lesson as finished.
  Future<void> completeRules(CoachContext context, String id) async {
    if (!_rules.contains(id)) return;
    await StatsService.lessonProgress(
      context,
      _user(context),
      lessonId: 'rules/$id',
      kind: 'rules',
      completed: true,
    );
    await StatsService.touch(context, _user(context));
  }

  /// The legal moves in [fen], UCI to SAN (the app has no move generator).
  Future<Map<String, String>> legalMoves(
    CoachContext context,
    String fen,
  ) async {
    try {
      return legalMovesOf(positionFromFen(fen));
    } catch (_) {
      throw ChessGameException(message: 'That position is not valid.');
    }
  }

  /// Starts a coached game from the end of an opening's main line.
  Future<ChessGame> startOpeningGame(
    CoachContext context,
    String id,
    int level,
  ) async {
    final course = courseById(id);
    if (course == null) {
      throw ChessGameException(message: 'Unknown opening: $id');
    }
    return CoachGames.createGame(
      context,
      level: level.clamp(0, levelSpecs.length - 1),
      color: colorOf(course.side),
      moves: courseUciMoves(course),
      lessonId: id,
    );
  }

  // ---------------------------------------------------------------------------
  // Position lessons

  /// The endgame and middlegame lessons.
  Future<List<LessonInfo>> lessons(CoachContext context) async {
    final done = await StatsService.completedLessons(context, _user(context));
    return [
      for (final l in positionLessons)
        lessonInfo(l, completed: done.contains(l.id)),
    ];
  }

  /// Starts a lesson: a game from the lesson's position against
  /// the coach at full strength.
  Future<ChessGame> startLesson(CoachContext context, String id) async {
    final lesson = lessonById(id);
    if (lesson == null) {
      throw ChessGameException(message: 'Unknown lesson: $id');
    }
    final turn = positionFromFen(lesson.fen).turn;
    await StatsService.lessonProgress(
      context,
      _user(context),
      lessonId: id,
      kind: 'lesson',
    );
    return CoachGames.createGame(
      context,
      level: levelSpecs.length - 1,
      color: turn == Side.white ? PlayerColor.white : PlayerColor.black,
      startFen: lesson.fen,
      lessonId: id,
    );
  }

  // ---------------------------------------------------------------------------
  // Puzzles

  /// The puzzle sets, with the player's results on each.
  Future<List<PuzzleTheme>> puzzleSets(CoachContext context) async {
    final attempts = await PuzzleAttempt.db.find(
      context,
      where: (t) => t.userId.equals(_user(context)),
      orderBy: (t) => t.createdAt.desc(),
      limit: 2000,
    );
    final catalog = PuzzleCatalog.instance;
    PuzzleTheme theme(String key, String name, String desc, String category) {
      final matching = key == 'mixed'
          ? attempts
          : key.startsWith('opening:')
          ? attempts.where((a) {
              final p = catalog.byId(a.puzzleId);
              return p != null && p.openingTags.firstOrNull == key.substring(8);
            }).toList()
          : attempts.where((a) => a.themes.split(' ').contains(key)).toList();
      return PuzzleTheme(
        key: key,
        name: name,
        description: desc,
        category: category,
        count: catalog.countFor(key),
        attempts: matching.length,
        successes: matching.where((a) => a.solved).length,
      );
    }

    return [
      for (final s in puzzleSetCatalog)
        theme(s.key, s.name, s.description, s.category),
      for (final c in openingCourses)
        theme(
          'opening:${c.lichessFamily}',
          '${c.name} traps',
          'Tactics that arise from the ${c.name}.',
          'openings',
        ),
    ];
  }

  /// The next puzzle from [setKey], matched to the player's rating.
  Future<PuzzleInfo> nextPuzzle(CoachContext context, String setKey) async {
    final userId = _user(context);
    final stats = await StatsService.load(context, userId);
    final recentAttempts = await PuzzleAttempt.db.find(
      context,
      where: (t) => t.userId.equals(userId),
      orderBy: (t) => t.createdAt.desc(),
      limit: 500,
    );
    final recent = {for (final a in recentAttempts) a.puzzleId};
    final active = _active[userId];
    if (active != null) recent.add(active.puzzle.id);
    final puzzle = PuzzleCatalog.instance.pick(
      setKey,
      stats.puzzleRating,
      recent,
    );
    if (puzzle == null) {
      throw ChessGameException(message: 'No puzzles in this set.');
    }
    final set = puzzleSetCatalog.where((s) => s.key == setKey).firstOrNull;
    final course = setKey.startsWith('opening:')
        ? openingCourses
              .where((c) => c.lichessFamily == setKey.substring(8))
              .firstOrNull
        : null;
    return _serve(
      userId,
      puzzle,
      playerRating: stats.puzzleRating,
      setName: set?.name ?? (course == null ? null : '${course.name} traps'),
    );
  }

  /// Makes [puzzle] the one the player is solving.
  static PuzzleInfo _serve(
    UuidValue userId,
    Puzzle puzzle, {
    required int playerRating,
    String? setName,
    int? mateIn,
    int? level,
    String? day,
    bool rates = true,
  }) {
    final start = positionFromFen(puzzle.fen);
    final afterSetup = start.play(Move.parse(puzzle.moves.first)!);
    _active[userId] = _ActivePuzzle(
      puzzle,
      afterSetup,
      mateIn: mateIn,
      level: level,
      day: day,
      rates: rates,
    );
    return PuzzleInfo(
      id: puzzle.id,
      fen: puzzle.fen,
      setupMove: puzzle.moves.first,
      rating: puzzle.rating,
      themes: puzzle.themes,
      solutionMoves: puzzle.solverMoves,
      legalMoves: legalMovesOf(afterSetup),
      playerRating: playerRating,
      setName: setName,
      mateIn: puzzle.themes.contains('mate') ? puzzle.solverMoves : null,
      level: level,
      daily: day != null,
    );
  }

  /// What the puzzle menu shows.
  Future<PuzzleHome> puzzleHome(CoachContext context) async {
    final userId = _user(context);
    final stats = await StatsService.load(context, userId);
    final results = await MateLevelResult.db.find(
      context,
      where: (t) => t.userId.equals(userId),
      orderBy: (t) => t.level,
    );
    MateLevelResult? last;
    for (final r in results) {
      if (last == null || r.updatedAt.isAfter(last.updatedAt)) last = r;
    }
    final days = await DailyResult.db.find(
      context,
      where: (t) => t.userId.equals(userId),
      orderBy: (t) => t.day.desc(),
      limit: 400,
    );
    final now = DateTime.now().toUtc();
    final today = StatsService.day(now);
    final solvedDays = {for (final d in days) d.day};
    var streak = 0;
    // Today still counts as open: the streak lives until the day is over.
    var day = solvedDays.contains(today)
        ? now
        : now.subtract(const Duration(days: 1));
    while (solvedDays.contains(StatsService.day(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return PuzzleHome(
      ladders: [
        for (final MapEntry(key: mateIn, value: levels)
            in PuzzleCatalog.instance.mateLevels.entries)
          _ladder(mateIn, levels.length, [
            for (final r in results)
              if (r.mateIn == mateIn) r,
          ]),
      ],
      currentMateIn: last?.mateIn ?? 1,
      dailyStars: days.where((d) => d.day == today).firstOrNull?.stars,
      dailyStreak: streak,
      puzzleRating: stats.puzzleRating,
      mistakesToReview: await MoveAnalysis.db.count(
        context,
        where: (t) => _openMistakes(t, userId),
      ),
    );
  }

  static MateLadder _ladder(
    int mateIn,
    int levels,
    List<MateLevelResult> results,
  ) {
    // The results come by level. Every chapter is played on its own, so there
    // may be gaps.
    final stars = List.filled(results.lastOrNull?.level ?? 0, 0);
    MateLevelResult? last;
    for (final r in results) {
      stars[r.level - 1] = r.stars;
      if (last == null || r.updatedAt.isAfter(last.updatedAt)) last = r;
    }
    var next = last?.level ?? 1;
    while (next <= stars.length && stars[next - 1] > 0) {
      next++;
    }
    if (next > levels) {
      // What was left out before.
      final open = stars.indexOf(0);
      if (open >= 0) next = open + 1;
    }
    return MateLadder(
      mateIn: mateIn,
      levels: levels,
      chapterLevels: levels ~/ PuzzleCatalog.chapters,
      nextLevel: next,
      stars: stars,
      totalStars: stars.fold(0, (a, b) => a + b),
    );
  }

  /// A level on the ladder of checkmates in [mateIn]. Open are the first level
  /// of every chapter, solved ones, and those that follow a solved one.
  Future<PuzzleInfo> mateLevel(
    CoachContext context,
    int mateIn,
    int level,
  ) async {
    final userId = _user(context);
    final levels = PuzzleCatalog.instance.mateLevels[mateIn];
    if (levels == null || level < 1 || level > levels.length) {
      throw ChessGameException(message: 'There is no such level.');
    }
    final near = {
      for (final r in await MateLevelResult.db.find(
        context,
        where: (t) =>
            t.userId.equals(userId) &
            t.mateIn.equals(mateIn) &
            t.level.between(level - 1, level),
      ))
        r.level,
    };
    final chapter = levels.length ~/ PuzzleCatalog.chapters;
    if (near.isEmpty && (level - 1) % chapter != 0) {
      throw ChessGameException(message: 'Solve the level before it first.');
    }
    final stats = await StatsService.load(context, userId);
    return _serve(
      userId,
      levels[level - 1],
      playerRating: stats.puzzleRating,
      mateIn: mateIn,
      level: level,
      rates: !near.contains(level),
    );
  }

  /// The puzzle of the day, the same for everyone.
  Future<PuzzleInfo> dailyPuzzle(CoachContext context) async {
    final userId = _user(context);
    final day = StatsService.day(DateTime.now().toUtc());
    final done = await DailyResult.db.count(
      context,
      where: (t) => t.userId.equals(userId) & t.day.equals(day),
    );
    final stats = await StatsService.load(context, userId);
    return _serve(
      userId,
      PuzzleCatalog.instance.daily(day),
      playerRating: stats.puzzleRating,
      day: day,
      rates: done == 0,
    );
  }

  /// Goes on with a puzzle that was begun elsewhere: [step] of its moves have
  /// been played, with [slips] on the way. [rated] if it has counted already.
  Future<void> resumePuzzle(
    CoachContext context,
    PuzzleInfo info, {
    required int step,
    required int slips,
    required bool rated,
  }) async {
    final puzzle = PuzzleCatalog.instance.byId(info.id);
    if (puzzle == null) return;
    final player = _user(context);
    final day = StatsService.day(DateTime.now().toUtc());
    final solved = info.level != null
        ? await MateLevelResult.db.count(
            context,
            where: (t) =>
                t.userId.equals(player) &
                t.mateIn.equals(PuzzleCatalog.instance.ladderOf(puzzle.id)) &
                t.level.equals(info.level),
          )
        : info.daily
        ? await DailyResult.db.count(
            context,
            where: (t) => t.userId.equals(player) & t.day.equals(day),
          )
        : 0;
    _serve(
      player,
      puzzle,
      playerRating: info.playerRating,
      mateIn: info.level == null
          ? null
          : PuzzleCatalog.instance.ladderOf(puzzle.id),
      level: info.level,
      day: info.daily ? day : null,
      rates: solved == 0,
    );
    final active = _active[player]!..slips = slips;
    while (active.step < step) {
      active.position = active.position.play(
        Move.parse(puzzle.moves[active.step++])!,
      );
    }
    active.rated = rated;
  }

  /// Helps with the current puzzle: first the piece to move, then the move.
  Future<PuzzleHint> puzzleHint(
    CoachContext context,
    String puzzleId,
    bool wholeMove,
  ) async {
    final active = _active[_user(context)];
    if (active == null || active.puzzle.id != puzzleId) {
      throw ChessGameException(message: 'This puzzle has expired.');
    }
    active.slips += wholeMove ? 2 : 1;
    final uci = active.puzzle.moves[active.step];
    return PuzzleHint(
      from: uci.substring(0, 2),
      uci: wholeMove ? uci : null,
    );
  }

  /// Stores the stars for a solved level or daily puzzle. The best result
  /// stays.
  static Future<int> _award(
    CoachContext context,
    UuidValue userId,
    _ActivePuzzle active,
  ) async {
    final stars = (3 - active.slips).clamp(1, 3);
    if (active.level case final level?) {
      final mateIn = active.mateIn!;
      final before = await MateLevelResult.db.findFirstRow(
        context,
        where: (t) =>
            t.userId.equals(userId) &
            t.mateIn.equals(mateIn) &
            t.level.equals(level),
      );
      if (before == null) {
        await MateLevelResult.db.insertRow(
          context,
          MateLevelResult(
            userId: userId,
            mateIn: mateIn,
            level: level,
            stars: stars,
          ),
        );
      } else {
        await MateLevelResult.db.updateRow(
          context,
          before.copyWith(
            stars: max(before.stars, stars),
            updatedAt: DateTime.now(),
          ),
        );
      }
    }
    if (active.day case final day?) {
      final before = await DailyResult.db.findFirstRow(
        context,
        where: (t) => t.userId.equals(userId) & t.day.equals(day),
      );
      if (before == null) {
        await DailyResult.db.insertRow(
          context,
          DailyResult(userId: userId, day: day, stars: stars),
        );
      }
    }
    return stars;
  }

  /// Checks the solver's move in the current puzzle.
  Future<PuzzleMoveResult> puzzleMove(
    CoachContext context,
    String puzzleId,
    String uci,
  ) async {
    final userId = _user(context);
    final active = _active[userId];
    if (active == null || active.puzzle.id != puzzleId) {
      throw ChessGameException(message: 'This puzzle has expired.');
    }
    final puzzle = active.puzzle;
    final move = Move.parse(uci);
    if (move == null || !active.position.isLegal(move)) {
      throw ChessGameException(message: 'Illegal move.');
    }
    final after = active.position.play(move);
    final expected = puzzle.moves[active.step];
    final correct = move.uci == expected || after.isCheckmate;
    var stats = await StatsService.load(context, userId);
    final ratingBefore = stats.puzzleRating;

    if (!correct) {
      active.lastWrong = (position: active.position, uci: move.uci);
      active.slips++;
      if (active.rates && !active.rated) {
        active.rated = true;
        stats = await StatsService.ratePuzzle(
          context,
          userId,
          puzzleId: puzzle.id,
          puzzleRating: puzzle.rating,
          themes: puzzle.themes.join(' '),
          solved: false,
        );
      }
      return PuzzleMoveResult(
        correct: false,
        solved: false,
        solution: puzzle.moves.sublist(active.step),
        legalMoves: legalMovesOf(active.position),
        ratingBefore: ratingBefore,
        ratingAfter: stats.puzzleRating,
        streak: stats.puzzleStreak,
      );
    }

    final replyIndex = active.step + 1;
    if (replyIndex >= puzzle.moves.length || after.isCheckmate) {
      if (active.rates && !active.rated) {
        active.rated = true;
        stats = await StatsService.ratePuzzle(
          context,
          userId,
          puzzleId: puzzle.id,
          puzzleRating: puzzle.rating,
          themes: puzzle.themes.join(' '),
          // Being shown the way is no proof of having found it.
          solved: active.slips < 2,
        );
      }
      final stars = await _award(context, userId, active);
      active.position = after;
      return PuzzleMoveResult(
        correct: true,
        solved: true,
        ratingBefore: ratingBefore,
        ratingAfter: stats.puzzleRating,
        streak: stats.puzzleStreak,
        stars: stars,
      );
    }
    final reply = puzzle.moves[replyIndex];
    active.position = after.play(Move.parse(reply)!);
    active.step += 2;
    return PuzzleMoveResult(
      correct: true,
      solved: false,
      replyUci: reply,
      legalMoves: legalMovesOf(active.position),
      ratingBefore: ratingBefore,
      ratingAfter: stats.puzzleRating,
      streak: stats.puzzleStreak,
    );
  }

  /// The coach explains why the last wrong move in the puzzle fails.
  Future<String> explainPuzzle(CoachContext context, String puzzleId) async {
    final userId = _user(context);
    final active = _active[userId];
    final wrong = active?.lastWrong;
    if (active == null || active.puzzle.id != puzzleId || wrong == null) {
      throw ChessGameException(message: 'Nothing to explain yet.');
    }
    final position = wrong.position;
    final after = position.play(Move.parse(wrong.uci)!);
    final refutation = after.isGameOver
        ? const PositionAnalysis([])
        : await ChessEngine.instance.analyse([], startFen: after.fen);
    final stepIndex = active.step;
    final solution = active.puzzle.moves.sublist(stepIndex);
    final solutionSan = uciLineToSan(position, solution);
    final writer = CoachWriter(
      context,
      rating: (await StatsService.load(context, userId)).puzzleRating,
    );
    return writer.puzzleMiss(
      position: position,
      wrongSan: uciLineToSan(position, [wrong.uci]).first,
      refutation: refutation.best == null
          ? []
          : uciLineToSan(after, refutation.best!.pv.take(5)),
      solutionSan: solutionSan.firstOrNull ?? '',
      solutionLine: solutionSan,
      themes: [
        for (final t in active.puzzle.themes)
          puzzleSetCatalog.where((s) => s.key == t).firstOrNull?.name ?? t,
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Mistake trainer

  /// The next position from the player's games where they went wrong.
  Future<MistakeDrill?> nextMistake(CoachContext context) async {
    final userId = _user(context);
    Expression where(MoveAnalysisTable t) => _openMistakes(t, userId);
    final remaining = await MoveAnalysis.db.count(context, where: where);
    final rows = await MoveAnalysis.db.find(
      context,
      where: where,
      orderByList: (t) => [t.drillAttempts.asc(), t.createdAt.desc()],
      limit: 1,
    );
    final row = rows.firstOrNull;
    if (row == null) return null;
    final position = positionFromFen(row.fenBefore);
    return MistakeDrill(
      analysisId: row.id!,
      fen: row.fenBefore,
      side: position.turn == Side.white ? PlayerColor.white : PlayerColor.black,
      playedSan: row.san,
      classification: row.classification,
      legalMoves: legalMovesOf(position),
      remaining: remaining,
      playedAt: row.createdAt,
    );
  }

  /// Checks a move in a mistake drill. Any move about as good as the
  /// engine's best counts.
  Future<MistakeDrillResult> mistakeMove(
    CoachContext context,
    int analysisId,
    String uci,
  ) async {
    final userId = _user(context);
    var row = await MoveAnalysis.db.findById(context, analysisId);
    if (row == null || row.userId != userId) {
      throw ChessGameException(message: 'Drill not found.');
    }
    final position = positionFromFen(row.fenBefore);
    final move = Move.parse(uci);
    if (move == null || !position.isLegal(move)) {
      throw ChessGameException(message: 'Illegal move.');
    }
    var correct = move.uci == row.bestUci;
    if (!correct) {
      final after = position.play(move);
      if (after.isCheckmate) {
        correct = true;
      } else if (!after.isGameOver) {
        final analysis = await ChessEngine.instance.analyse(
          [],
          startFen: after.fen,
        );
        final best = analysis.best;
        if (best != null) {
          final win = moverChance(
            whiteWinChance(cp: best.cp, mate: best.mate),
            whiteMoved: position.turn == Side.white,
          );
          correct = row.winBefore - win <= 3;
        }
      }
    }
    if (row.explanation == null) {
      final writer = CoachWriter(
        context,
        rating: (await StatsService.load(context, userId)).puzzleRating,
      );
      row = await writer.explainMove(row);
    }
    row = await MoveAnalysis.db.updateRow(
      context,
      row.copyWith(
        drillAttempts: row.drillAttempts + 1,
        drillSuccesses: row.drillSuccesses + (correct ? 1 : 0),
      ),
    );
    await StatsService.touch(context, userId);
    return MistakeDrillResult(
      correct: correct,
      bestUci: row.bestUci ?? uci,
      bestSan: row.bestSan ?? '',
      explanation: [
        if (row.explanation != null) row.explanation!,
        if (row.lesson != null) row.lesson!,
      ].join('\n\n'),
    );
  }

  /// The player's mistakes that they have not put right yet.
  static Expression _openMistakes(MoveAnalysisTable t, UuidValue userId) =>
      t.userId.equals(userId) &
      t.byPlayer.equals(true) &
      t.classification.inSet(pausingClasses) &
      t.drillSuccesses.equals(0);

  static UuidValue _user(CoachContext context) => context.playerId;
}
