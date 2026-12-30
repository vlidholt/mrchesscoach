import 'dart:async';
import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import '../client.dart';
import '../game/chess_model.dart';
import '../rules/lessons.dart';
import '../rules/practice.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets/surface.dart';
import '../widgets/board_glow.dart';
import '../widgets/buttons.dart';
import '../widgets/chess_board.dart';
import '../widgets/coach_panel.dart';
import '../widgets/fx.dart';
import '../widgets/move_talk.dart';
import '../widgets/game_panels.dart' show ActionBar, ActionItem;
import '../widgets/lettering.dart';
import '../widgets/pips.dart';
import '../widgets/result_card.dart';
import '../widgets/sideways.dart';
import '../widgets/save_progress.dart';
import 'game_screen.dart' show TopBar;

/// Opens a rules lesson. True if the player wants a first real game now.
Future<bool> openRules(BuildContext context, {int lesson = 0}) async =>
    await pushFx<bool>(context, (_) => RulesScreen(lesson: lesson)) ?? false;

enum _Phase {
  /// The coach makes the first move.
  watching,
  playing,

  /// A wrong move is on the board, about to be taken back.
  wrong,
  done,
}

const _red = Color(0xFFD9443E);

/// The rules of chess, one small task on the board after another.
class RulesScreen extends StatefulWidget {
  const RulesScreen({super.key, this.lesson = 0});

  /// Where to begin, in [rulesLessons].
  final int lesson;

  @override
  State<RulesScreen> createState() => _RulesScreenState();
}

class _RulesScreenState extends State<RulesScreen> {
  final _fx = GlobalKey<FxScopeState>();
  final _boardKey = GlobalKey();

  late int _lesson = widget.lesson;
  int _step = 0;
  late Practice _practice;

  _Phase _phase = _Phase.watching;
  Move? _lastMove;
  List<BoardArrow> _arrows = const [];
  String _words = '';
  int _said = 0;
  CoachMood _mood = CoachMood.happy;
  bool _card = false;

  /// Right moves in this step, for the rising scale.
  int _good = 0;

  /// Counts everything that starts afresh, so that late timers do nothing.
  int _round = 0;

  RulesLesson get _chapter => rulesLessons[_lesson];
  RulesStep get _task => _chapter.steps[_step];
  bool get _lastLesson => _lesson == rulesLessons.length - 1;
  bool get _lastStep => _step == _chapter.steps.length - 1;

  @override
  void initState() {
    super.initState();
    Sfx.instance.sitDown();
    _begin();
  }

  @override
  void dispose() {
    Sfx.instance.getUp();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // What happens

  void _say(String words, CoachMood mood) {
    _words = words;
    _mood = mood;
    _said++;
  }

  /// Sets up the step. The coach explains it, unless it is [again].
  void _begin({bool again = false}) {
    final round = ++_round;
    _practice = Practice(_task);
    _lastMove = null;
    _arrows = const [];
    _good = 0;
    _card = false;
    if (!again) {
      _say(_task.say, _step == 0 ? CoachMood.happy : CoachMood.neutral);
    }
    _phase = _task.first == null ? _Phase.playing : _Phase.watching;
    if (_task.first != null) {
      _later(1100, round, () {
        _lastMove = _practice.begin();
        _phase = _Phase.playing;
        Sfx.instance.place();
      });
    }
  }

  void _later(int milliseconds, int round, VoidCallback f) =>
      Timer(Duration(milliseconds: milliseconds), () {
        if (mounted && round == _round) setState(f);
      });

  void _play(Move move) {
    if (_phase != _Phase.playing) return;
    final round = _round;
    final taken = _practice.position.board.pieceAt(move.to) != null;
    final before = _lastMove;
    final verdict = _practice.play(move);
    Sfx.instance.place(capture: taken);
    setState(() {
      _lastMove = move;
      _arrows = const [];
      switch (verdict.outcome) {
        case Outcome.onward:
          _good++;
          _reward(move.to, verdict.star != null || taken);
        case Outcome.done:
          _phase = _Phase.done;
          _good++;
          _say(_task.done, _lastStep ? CoachMood.laughing : CoachMood.proud);
          _reward(move.to, true, big: true);
          if (_lastStep) _finish(round);
        case Outcome.wrong:
          _phase = _Phase.wrong;
          _say(verdict.say!, CoachMood.wince);
          Sfx.instance.play('invalid');
          if (verdict.reply case final reply?) {
            _arrows = [
              BoardArrow(reply.from, reply.to, color: BoardArrow.threat),
            ];
          }
      }
    });
    if (verdict.outcome == Outcome.wrong) {
      _fx.currentState?.shake(4);
      _later(verdict.reply == null ? 1300 : 1900, round, () {
        _practice.undo();
        _lastMove = before;
        _arrows = const [];
        _phase = _Phase.playing;
        _mood = CoachMood.neutral;
        // Nothing leads on from here.
        if (_task.goal != Goal.move && _stuck) _begin(again: true);
        // Back to what this is about, once the reason has been read.
        final said = _said;
        _later(4500, _round, () {
          if (said == _said) _say(_task.say, CoachMood.neutral);
        });
      });
    }
  }

  /// A pawn that ran past its star has to start over.
  bool get _stuck => _practice.targets.isEmpty;

  /// Light and sound for a right move onto [square].
  void _reward(Square square, bool collected, {bool big = false}) {
    if (!collected) return;
    Sfx.instance.step(_good + 2);
    if (big) Sfx.instance.play('star_2');
    Future<void>.delayed(const Duration(milliseconds: 240), () {
      if (!mounted) return;
      final board = _boardKey.currentContext;
      final size = board?.size?.width ?? 0;
      if (board == null || size <= 0) return;
      final cell = boardSquareSize(size);
      board.fx(boardSquareCenter(square, size, Side.white), (s, at) {
        s.fx
          ..flare(at, Palette.gold, size: cell * (big ? 4.5 : 2.6))
          ..stars(
            at,
            Palette.gold,
            count: big ? 24 : 12,
            speed: cell * (big ? 5 : 3.5),
            size: cell * 0.42,
          )
          ..shockwave(
            at,
            Palette.gold,
            radius: cell * (big ? 3.4 : 1.6),
            width: cell * 0.08,
          );
      });
    });
  }

  /// The lesson is done: remember it, and celebrate.
  void _finish(int round) {
    unawaited(
      client.learn.completeRules(_chapter.id).then((_) {}, onError: (_) {}),
    );
    if (_lastLesson) Settings.instance.knowsRules = false;
    _later(1500, round, () {
      _card = true;
      Sfx.instance.jingle(_lastLesson ? Jingle.victory : Jingle.treasure);
      final scope = _fx.currentState;
      if (scope == null) return;
      final size = scope.size;
      scope.fx.confetti(Offset.zero & size, count: _lastLesson ? 170 : 80);
      if (_lastLesson) {
        final random = Random();
        for (var i = 0; i < 5; i++) {
          scope.fx.firework(
            Offset(
              size.width * (0.12 + 0.76 * random.nextDouble()),
              size.height * (0.1 + 0.3 * random.nextDouble()),
            ),
            i.isEven ? Palette.gold : Palette.goldBright,
            delay: 0.2 + i * 0.35,
          );
        }
      }
    });
  }

  void _onward() => setState(() {
    if (!_lastStep) {
      _step++;
    } else if (!_lastLesson) {
      _lesson++;
      _step = 0;
    }
    _begin();
  });

  void _showMe() {
    if (_phase != _Phase.playing) return;
    setState(() {
      if (_practice.hint == null) {
        _begin(again: true);
        if (_task.first != null) return;
      }
      final hint = _practice.hint!;
      _arrows = [BoardArrow(hint.from, hint.to, color: BoardArrow.idea)];
      Sfx.instance.play('gem');
    });
  }

  // ---------------------------------------------------------------------------
  // Build

  @override
  Widget build(BuildContext context) => Scaffold(
    // Only windows on top of it are typed in.
    resizeToAvoidBottomInset: false,
    body: FxScope(
      key: _fx,
      child: AmbientBackground(
        spotlight: const Alignment(0, -0.75),
        intensity: _phase == _Phase.done ? 0.7 : 0.3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth, h = c.maxHeight;
                  final wide = Breakpoints.sideBySide(w, h);
                  return wide ? _wide(c) : _tall(c);
                },
              ),
            ),
            if (_card) _result(),
          ],
        ),
      ),
    ),
  );

  Widget _tall(BoxConstraints c) {
    final tablet = c.maxWidth >= Breakpoints.tablet;
    final low = c.maxHeight < 700;
    final width = tablet ? min(c.maxWidth, 760.0) : c.maxWidth;
    final goal = tablet ? 82.0 : (low ? 56.0 : 66.0);
    final actions = tablet ? 88.0 : (low ? 66.0 : 76.0);
    final fixed = (tablet ? 64.0 : 54.0) + goal + actions + 14;
    final board = min(
      width - (tablet ? 32 : 0),
      c.maxHeight - fixed - (tablet ? 190 : 116),
    ).clamp(200.0, 820.0);
    return Center(
      child: SizedBox(
        width: width,
        child: Column(
          children: [
            _bar(compact: !tablet),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: tablet ? 16 : 10),
              child: _goal(goal),
            ),
            const SizedBox(height: 6),
            Expanded(
              // No wider than the board, which is narrower in a low window.
              child: SizedBox(
                width: board - 12,
                child: _coach(),
              ),
            ),
            Entrance(
              delay: const Duration(milliseconds: 120),
              offset: Offset.zero,
              scale: 0.92,
              child: _board(board),
            ),
            _actions(actions),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _wide(BoxConstraints c) {
    if (SidewaysLayout.fits(c)) {
      return SidewaysLayout(
        size: c.biggest,
        board: _board,
        children: [
          _bar(compact: true),
          _goal(54),
          const SizedBox(height: 4),
          Expanded(child: _coach()),
          _actions(60),
        ],
      );
    }
    final side = (c.maxWidth * 0.3).clamp(
      c.maxWidth < Breakpoints.desktop ? 300.0 : 340.0,
      440.0,
    );
    final board = min(
      c.maxWidth - side - 80,
      c.maxHeight - 64 - 32,
    ).clamp(280.0, 940.0);
    return Column(
      children: [
        _bar(compact: false),
        Expanded(
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Entrance(
                  delay: const Duration(milliseconds: 100),
                  offset: const Offset(-30, 0),
                  scale: 0.94,
                  child: _board(board),
                ),
                const SizedBox(width: 28),
                Entrance(
                  delay: const Duration(milliseconds: 200),
                  offset: const Offset(36, 0),
                  child: SizedBox(
                    width: side,
                    height: board,
                    child: Panel(
                      highlight: _phase == _Phase.done,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _goal(board >= 440 ? 78 : 60),
                          const SizedBox(height: 10),
                          Expanded(child: _coach()),
                          const SizedBox(height: 6),
                          _actions(board >= 440 ? 78 : 62),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _bar({required bool compact}) => Entrance(
    offset: const Offset(0, -16),
    child: TopBar(
      onBack: () => Navigator.of(context).pop(false),
      compact: compact,
      title: _chapter.title,
    ),
  );

  /// What is to be done, always in sight.
  Widget _goal(double height) => SizedBox(
    height: height,
    child: Surface(
      margin: height * 0.12,
      child: Row(
        children: [
          Image.asset(
            pieceAsset(Side.white, _chapter.piece),
            height: height * 0.62,
          ),
          SizedBox(width: height * 0.1),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Label(
                  'Lesson ${_lesson + 1} of ${rulesLessons.length}',
                  size: height * 0.215,
                  color: Palette.parchment,
                ),
                SizedBox(height: height * 0.09),
                TitleText(_task.task, size: height * 0.33),
              ],
            ),
          ),
          SizedBox(width: height * 0.1),
          if (_chapter.steps.length > 1)
            Pips(
              total: _chapter.steps.length,
              found: _step + (_phase == _Phase.done ? 1 : 0),
              solved: _lastStep && _phase == _Phase.done,
              label: 'Task ${_step + 1} of ${_chapter.steps.length}',
            ),
        ],
      ),
    ),
  );

  Widget _coach() => CoachChat(
    mood: _mood,
    accent: _phase == _Phase.wrong ? _red : Palette.gold,
    speaking: _phase != _Phase.playing,
    lines: [
      CoachLine(
        id: 'said-$_said',
        accent: _phase == _Phase.wrong ? _red : Palette.gold,
        child: CoachText(
          _words,
          style: BubbleText.body,
          typed: true,
        ),
      ),
    ],
  );

  Widget _board(double size) {
    final position = _practice.position;
    final playing = _phase == _Phase.playing;
    return SizedBox.square(
      key: _boardKey,
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (_phase == _Phase.done || _phase == _Phase.wrong)
            Positioned.fill(
              child: BoardGlow(
                key: ValueKey('glow-$_said'),
                color: _phase == _Phase.done ? Palette.gold : _red,
                radius: size * 0.04,
                strength: _phase == _Phase.done ? 1 : 0.8,
              ),
            ),
          ChessBoardView(
            // Each task has its own pieces; they do not slide over.
            key: ValueKey('board-$_lesson-$_step'),
            position: position.board,
            orientation: Side.white,
            legalMoves: playing ? _practice.targets : const {},
            stars: _practice.stars,
            lastMove: _lastMove,
            arrows: _arrows,
            inCheck: position.inCheck,
            onMove: _play,
          ),
        ],
      ),
    );
  }

  Widget _actions(double height) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 380),
    switchInCurve: Curves.easeOutBack,
    child: _phase == _Phase.done
        ? SizedBox(
            key: const ValueKey('onward'),
            height: height,
            child: Center(
              child: GameButton.play(
                label: 'Next',
                width: 260,
                height: height * 0.92,
                onPressed: _lastStep
                    ? () => setState(() => _card = true)
                    : _onward,
              ),
            ),
          )
        : ActionBar(
            key: const ValueKey('playing'),
            height: height,
            items: [
              ActionItem(
                label: 'Show me',
                icon: FluentIcons.lightbulb_24_filled,
                tooltip: 'Show me the move',
                onTap: _phase == _Phase.playing ? _showMe : null,
              ),
              ActionItem(
                label: 'Start over',
                icon: FluentIcons.arrow_counterclockwise_24_filled,
                onTap: _phase == _Phase.playing && _good > 0
                    ? () => setState(() => _begin(again: true))
                    : null,
              ),
              ActionItem(
                label: 'Skip',
                icon: FluentIcons.next_24_filled,
                tooltip: 'I know this already',
                onTap: _lastLesson && _lastStep ? null : _onward,
              ),
            ],
          ),
  );

  Widget _result() {
    final last = _lastLesson;
    return ResultCard(
      title: last ? 'You know chess!' : 'Well done!',
      reason: last
          ? 'Those are all the rules. Now let us play. I will go easy on you.'
          : 'You have learned: ${_chapter.title.toLowerCase()}.',
      celebrate: true,
      onClose: () => setState(() => _card = false),
      children: [
        Image.asset(
          pieceAsset(
            Side.white,
            last ? Role.king : rulesLessons[_lesson + 1].piece,
          ),
          height: 92,
        ),
        const SizedBox(height: 4),
        Text(
          last ? 'Your first game' : 'Next: ${rulesLessons[_lesson + 1].title}',
          style: Typo.plain(18, color: Palette.ink),
        ),
        const SizedBox(height: 14),
        if (last)
          const SaveInvitation(
            text: 'Sign in, and I will remember how far you have come.',
            padding: EdgeInsets.only(bottom: 14),
          ),
        GameButton.play(
          label: last ? 'Play the coach' : 'Next lesson',
          width: 250,
          height: 66,
          onPressed: last ? () => Navigator.of(context).pop(true) : _onward,
        ),
        const SizedBox(height: 10),
        GameButton(
          label: last ? 'Not now' : 'Enough for now',
          color: ButtonColor.dark,
          width: 190,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
