import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../client.dart';
import '../rules/lessons.dart';
import '../settings.dart';
import '../game/chess_model.dart';
import '../theme.dart';
import '../widgets/surface.dart';
import '../widgets/art.dart';
import '../widgets/chess_board.dart';
import '../widgets/coach_panel.dart';
import '../widgets/fx.dart';
import '../widgets/motion.dart';
import 'game_screen.dart';
import 'opening_screen.dart';
import 'puzzle_screen.dart';
import 'rules_screen.dart';
import '../widgets/connection.dart';

// -----------------------------------------------------------------------------
// Navigation helpers, shared with the lobby's recommendations.

Future<void> openPuzzles(BuildContext context, String key, String title) =>
    openPuzzle(context, PuzzleSet(key, title));

Future<void> openOpening(
  BuildContext context,
  String id,
  List<ChessLevel> levels,
) => Navigator.of(context).push(
  FxPageRoute<void>(
    builder: (_) => OpeningScreen(openingId: id, levels: levels),
  ),
);

String lessonGoalText(LessonInfo lesson) => switch (lesson.goal) {
  'draw' => 'Hold the draw for ${lesson.targetMoves} moves',
  'keepAdvantage' => 'Keep your advantage for ${lesson.targetMoves} moves',
  _ => 'Win the position',
};

/// Shows a lesson's concept and starts it on request.
Future<void> openLesson(
  BuildContext context,
  LessonInfo lesson,
  List<ChessLevel> levels,
) async {
  final start = await showDialog<bool>(
    context: context,
    barrierColor: Palette.veil,
    builder: (context) => _LessonDialog(lesson: lesson),
  );
  if (start != true || !context.mounted) return;
  try {
    final game = await client.learn.startLesson(lesson.id);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      FxPageRoute<void>(
        builder: (_) => GameScreen(
          game: game,
          levels: levels,
          lesson: GameLesson(
            title: lesson.title,
            goal: lessonGoalText(lesson),
            tips: lesson.tips,
          ),
        ),
      ),
    );
  } catch (_) {
    if (context.mounted && !client.offline.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not start the lesson.')),
      );
    }
  }
}

// -----------------------------------------------------------------------------

/// What there is to learn.
enum Subject {
  rules('Rules'),
  openings('Openings'),
  endgames('Endgames'),
  plans('Plans'),
  patterns('Patterns');

  const Subject(this.label);
  final String label;
}

/// The "Learn" tab: openings to walk through, positions to play out against
/// the coach, and puzzles by pattern.
class LearnView extends StatefulWidget {
  const LearnView({
    super.key,
    required this.levels,
    required this.onFirstGame,
  });

  final List<ChessLevel> levels;

  /// The player knows the rules now and wants to play.
  final VoidCallback onFirstGame;

  @override
  State<LearnView> createState() => _LearnViewState();
}

class _LearnViewState extends State<LearnView> with BackOnline {
  static Subject? _chosen;

  /// Beginners start with the rules, everyone else with openings.
  Subject get _subject =>
      _chosen ??
      (Settings.instance.knowsRules == false && !_knowsAll
          ? Subject.rules
          : Subject.openings);

  Set<String> _rules = {};
  bool get _knowsAll => _rules.length == rulesLessons.length;

  List<OpeningSummary> _openings = [];
  List<PuzzleTheme> _sets = [];
  List<LessonInfo> _lessons = [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _openings.isEmpty;
      _failed = false;
    });
    try {
      final (openings, sets, lessons, rules) = await (
        client.learn.openings(),
        client.learn.puzzleSets(),
        client.learn.lessons(),
        client.learn.rulesDone(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _openings = openings;
        _sets = [
          for (final set in sets)
            if (set.key != 'mixed' && set.count > 0) set,
        ];
        _lessons = lessons;
        _rules = rules.toSet();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = _openings.isEmpty;
      });
    }
  }

  @override
  void backOnline() {
    if (_failed) _load();
  }

  Future<void> _then(Future<void> navigation) async {
    await navigation;
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CoachThinking(label: 'Finding my notes'));
    }
    if (_failed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('I cannot find my notes.', style: Typo.plain(22)),
            const SizedBox(height: 16),
            GameButton(label: 'Try again', width: 180, onPressed: _load),
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        final width = min(c.maxWidth, 1180.0);
        final pad = c.maxWidth >= Breakpoints.tablet ? 24.0 : 12.0;
        return Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(pad, 4, pad, 8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Segments(
                  labels: [for (final s in Subject.values) s.label],
                  index: _subject.index,
                  onChanged: (i) => setState(() => _chosen = Subject.values[i]),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: ValueKey(_subject),
                padding: EdgeInsets.fromLTRB(pad, 4, pad, 28),
                child: Center(
                  child: SizedBox(
                    width: width - 2 * pad,
                    child: _content(width - 2 * pad),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openRules(int lesson) async {
    final play = await openRules(context, lesson: lesson);
    if (!mounted) return;
    if (play) return widget.onFirstGame();
    await _load();
  }

  Widget _rulesList(double width) {
    final next = rulesLessons.indexWhere((l) => !_rules.contains(l.id));
    return _grid(width, 300, least: 1, [
      for (final (i, lesson) in rulesLessons.indexed)
        (size) => _RuleTile(
          number: i + 1,
          lesson: lesson,
          done: _rules.contains(lesson.id),
          next: i == next,
          onPressed: () => _openRules(i),
        ),
    ]);
  }

  Widget _content(double width) => switch (_subject) {
    Subject.rules => _rulesList(width),
    Subject.openings => _grid(width, 168, [
      for (final o in _openings)
        (size) => PositionTile(
          name: o.name,
          fen: o.finalFen,
          side: o.side,
          difficulty: switch (o.level) {
            'Beginner' => 1,
            'Intermediate' => 2,
            _ => 3,
          },
          done: o.completed,
          width: size,
          onPressed: () => _then(openOpening(context, o.id, widget.levels)),
        ),
    ]),
    Subject.endgames => _positions(width, 'endgame'),
    Subject.plans => _positions(width, 'middlegame'),
    Subject.patterns => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (key, name) in const [
          ('tactics', 'Winning pieces'),
          ('mates', 'Checkmates'),
          ('endgames', 'Endgames'),
          ('openings', 'Opening traps'),
        ])
          if (_sets.any((s) => s.category == key)) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 0, 10),
              child: Text(name, style: Typo.title(22)),
            ),
            _grid(width, 158, [
              for (final set in _sets.where((s) => s.category == key))
                (size) => _PatternTile(
                  set: set,
                  onPressed: () =>
                      _then(openPuzzles(context, set.key, set.name)),
                ),
            ]),
          ],
      ],
    ),
  };

  Widget _positions(double width, String category) => _grid(width, 168, [
    for (final l in _lessons.where((l) => l.category == category))
      (size) => PositionTile(
        name: l.title,
        fen: l.fen,
        side: l.side,
        difficulty: l.difficulty.clamp(1, 3),
        done: l.completed,
        width: size,
        onPressed: () => _then(openLesson(context, l, widget.levels)),
      ),
  ]);

  static Widget _grid(
    double width,
    double tile,
    List<Widget Function(double width)> tiles, {
    int least = 2,
  }) {
    const gap = 10.0;
    final columns = ((width + gap) ~/ (tile + gap)).clamp(least, 6);
    final size = ((width - gap * (columns - 1)) / columns).floorToDouble();
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final (i, tile) in tiles.indexed)
          SizedBox(
            width: size,
            child: PopIn(
              from: 0.8,
              delay: Duration(milliseconds: 25 * min(i, 12)),
              child: tile(size),
            ),
          ),
      ],
    );
  }
}

/// A lesson about the rules, as a row in a list.
class _RuleTile extends StatelessWidget {
  const _RuleTile({
    required this.number,
    required this.lesson,
    required this.done,
    required this.next,
    required this.onPressed,
  });

  final int number;
  final RulesLesson lesson;
  final bool done;

  /// The one to go on with.
  final bool next;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressButton(
    label: lesson.title,
    onPressed: onPressed,
    builder: (context, pressed) => SizedBox(
      height: 70,
      child: Surface(
        chosen: next,
        pressed: pressed,
        margin: 6,
        child: Row(
          children: [
            Image.asset(pieceAsset(Side.white, lesson.piece), width: 48),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Typo.plain(18, height: 1.1),
                  ),
                  Text(
                    next
                        ? (number == 1 ? 'Start here' : 'Next lesson')
                        : 'Lesson $number',
                    style: Typo.body(
                      13,
                      color: next ? Palette.goldBright : Palette.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (done)
              const ArtImage('ui/check', width: 28)
            else
              const Icon(
                FluentIcons.chevron_right_24_filled,
                size: 20,
                color: Palette.muted,
              ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    ),
  );
}

/// A position to learn from: what it looks like, its name, how hard it is.
class PositionTile extends StatelessWidget {
  const PositionTile({
    super.key,
    required this.name,
    required this.fen,
    required this.side,
    required this.difficulty,
    required this.done,
    required this.width,
    required this.onPressed,
  });

  final String name;
  final String fen;
  final PlayerColor side;

  /// 1 to 3.
  final int difficulty;
  final bool done;
  final double width;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final board = width - 36;
    return PressButton(
      label: name,
      onPressed: onPressed,
      builder: (context, pressed) => SizedBox(
        height: board + 102,
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            Surface(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox.square(
                    dimension: board,
                    child: IgnorePointer(
                      child: ChessBoardView(
                        position: BoardState.fromFen(fen),
                        orientation: side == PlayerColor.black
                            ? Side.black
                            : Side.white,
                        legalMoves: const {},
                        onMove: (_) {},
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  SizedBox(
                    width: board + 10,
                    height: 38,
                    child: Center(
                      child: Text(
                        name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: Typo.plain(
                          16.5,
                          color: Palette.paper,
                        ).copyWith(height: 1.12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Gems(count: difficulty),
                ],
              ),
            ),
            if (done)
              const Positioned(
                top: -4,
                right: -4,
                child: ArtImage('ui/check', width: 34),
              ),
          ],
        ),
      ),
    );
  }
}

/// How hard something is: one to three cut stones.
class Gems extends StatelessWidget {
  const Gems({super.key, required this.count, this.size = 10});

  final int count;
  final double size;

  static const _words = ['Easy', 'Medium', 'Hard'];

  @override
  Widget build(BuildContext context) => Semantics(
    label: _words[count.clamp(1, 3) - 1],
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: size * 0.28),
            child: Transform.rotate(
              angle: pi / 4,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  gradient: i < count
                      ? const LinearGradient(
                          colors: [Palette.goldLight, Palette.goldDeep],
                        )
                      : null,
                  color: i < count ? null : const Color(0x66000000),
                  border: Border.all(
                    color: i < count
                        ? Palette.goldBright
                        : Palette.goldDeep.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _PatternTile extends StatelessWidget {
  const _PatternTile({required this.set, required this.onPressed});

  final PuzzleTheme set;
  final VoidCallback onPressed;

  /// The piece that says most about the pattern.
  Role get _piece {
    final key = set.key.toLowerCase();
    for (final (word, role) in const [
      ('fork', Role.knight),
      ('smother', Role.knight),
      ('knight', Role.knight),
      ('pin', Role.bishop),
      ('bishop', Role.bishop),
      ('boden', Role.bishop),
      ('discover', Role.bishop),
      ('skewer', Role.rook),
      ('rook', Role.rook),
      ('backrank', Role.rook),
      ('xray', Role.rook),
      ('arab', Role.rook),
      ('promotion', Role.pawn),
      ('pawn', Role.pawn),
      ('mate', Role.king),
      ('exposed', Role.king),
      ('queen', Role.queen),
      ('sacrifice', Role.queen),
    ]) {
      if (key.contains(word)) return role;
    }
    return Role.values[key.codeUnits.fold(0, (a, b) => a + b) %
        Role.values.length];
  }

  @override
  Widget build(BuildContext context) {
    final share = set.successes == 0
        ? null
        : (100 * set.successes / set.attempts).round();
    return PressButton(
      label: set.name,
      onPressed: onPressed,
      builder: (context, pressed) => SizedBox(
        height: 76,
        child: Surface(
          margin: 2,
          child: Row(
            children: [
              Image.asset(pieceAsset(Side.white, _piece), width: 46),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      set.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Typo.plain(16, color: Palette.paper, height: 1.1),
                    ),
                    if (share != null)
                      Text(
                        '$share% solved',
                        style: Typo.body(12.5, color: Palette.gold),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What a lesson is about, and what to do in it.
class _LessonDialog extends StatefulWidget {
  const _LessonDialog({required this.lesson});

  final LessonInfo lesson;

  @override
  State<_LessonDialog> createState() => _LessonDialogState();
}

class _LessonDialogState extends State<_LessonDialog> {
  /// The tips are enough to start; the idea behind them is for the curious.
  bool _more = false;

  @override
  Widget build(BuildContext context) {
    final l = widget.lesson;
    final side = l.side == PlayerColor.white ? Side.white : Side.black;
    final size = MediaQuery.sizeOf(context);
    final broad = size.width >= 640;
    final board = SizedBox.square(
      dimension: broad
          ? min(250, size.height - 240)
          : min(size.width - 110, size.height * 0.3),
      child: IgnorePointer(
        child: ChessBoardView(
          position: BoardState.fromFen(l.fen),
          orientation: side,
          legalMoves: const {},
          onMove: (_) {},
        ),
      ),
    );
    final few = size.height < (broad ? 520 : 760);
    final words = AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_more)
            Text(
              l.concept,
              style: Typo.body(16, color: Palette.ink).copyWith(height: 1.35),
            )
          else ...[
            for (final tip in l.tips.take(few ? 2 : 4))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 6, right: 10, left: 2),
                      child: Gem(),
                    ),
                    Expanded(
                      child: Text(
                        tip,
                        style: Typo.body(16, color: Palette.ink),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF7A5A22),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              textStyle: Typo.plain(16),
            ),
            onPressed: () => setState(() => _more = !_more),
            child: Text(_more ? 'Back to the tips' : 'Tell me more'),
          ),
        ],
      ),
    );
    return PaperDialog(
      title: l.title,
      width: broad ? 640 : 420,
      footer: GameButton.play(
        width: 220,
        height: size.height < 520 ? 52 : 66,
        onPressed: () => Navigator.of(context).pop(true),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${side == Side.white ? 'White' : 'Black'} to move. '
            '${lessonGoalText(l)}.',
            textAlign: TextAlign.center,
            style: Typo.plain(17, color: const Color(0xFF7A5A22)),
          ),
          const SizedBox(height: 12),
          if (broad)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                board,
                const SizedBox(width: 18),
                Expanded(child: words),
              ],
            )
          else ...[
            board,
            const SizedBox(height: 14),
            words,
          ],
        ],
      ),
    );
  }
}

/// A single cut stone, as a bullet.
class Gem extends StatelessWidget {
  const Gem({super.key});

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: pi / 4,
    child: Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Palette.gold, Palette.goldDeep],
        ),
        border: Border.all(color: Palette.goldDeep),
      ),
    ),
  );
}
