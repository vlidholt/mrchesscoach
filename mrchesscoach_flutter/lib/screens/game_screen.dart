import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../audio/sfx.dart';
import '../client.dart';
import '../game/chess_model.dart';
import '../game/game_controller.dart';
import '../settings.dart';
import '../rules/rules.dart';
import '../theme.dart';
import '../widgets/ask_coach_dialog.dart';
import '../widgets/art.dart';
import '../widgets/chess_board.dart';
import '../widgets/coach_panel.dart';
import '../widgets/fx.dart';
import '../widgets/move_talk.dart';
import '../widgets/game_panels.dart';
import '../widgets/move_badge.dart';
import '../widgets/opposite.dart';
import '../widgets/result_card.dart';
import 'review_screen.dart';
import '../widgets/connection.dart';
import '../widgets/save_progress.dart';

/// What a game practises, if it is part of a lesson or opening course.
class GameLesson {
  const GameLesson({
    required this.title,
    required this.goal,
    this.tips = const [],
    this.openingPlies = 0,
  });

  final String title;

  /// One line describing the goal, e.g. "Hold the draw for 15 moves".
  final String goal;
  final List<String> tips;

  /// Plies of an opening course played before the game started.
  final int openingPlies;
}

/// Plays one game against the coach, who also coaches you through it.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.game,
    required this.levels,
    this.lesson,
    this.fromTable = false,
  });

  final ChessGame game;
  final List<ChessLevel> levels;
  final GameLesson? lesson;

  /// Whether it is opened with a [TableRoute], so that the board comes from
  /// the table on the first page.
  final bool fromTable;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with BackOnline {
  late GameController _controller;
  late Side _orientation;
  bool _overlayDismissed = false;
  bool _startingRematch = false;

  /// The ply whose position is shown while browsing (−1 is the start), or
  /// null for the live game.
  int? _viewPly;

  final _fx = GlobalKey<FxScopeState>();
  final _talk = GlobalKey<MoveTalkState>();
  Color _tint = Palette.gold;
  double _intensity = 0.3;
  Timer? _tintTimer;

  int? _seenFeedback;
  GameStatus? _seenStatus;

  @override
  void initState() {
    super.initState();
    Sfx.instance.sitDown();
    _controller = _createController(widget.game);
  }

  @override
  void backOnline() => _controller.refresh();

  GameController _createController(ChessGame game) {
    final controller =
        GameController(
            game,
            level: widget.levels
                .where((l) => l.index == game.level)
                .firstOrNull,
            openingPlies: widget.lesson?.openingPlies ?? 0,
          )
          ..onMessage = _showMessage
          ..addListener(_onChanged);
    _orientation = controller.playerSide;
    _overlayDismissed = false;
    _viewPly = null;
    _seenFeedback = controller.playerFeedback?.id;
    _seenStatus = game.status;
    return controller;
  }

  void _onChanged() {
    if (!mounted) return;
    final c = _controller;
    // Something new happened: jump back to the live game.
    if (c.pending != null) _viewPly = null;
    _react(c);
    setState(() {
      if (!c.isOver) _overlayDismissed = false;
    });
  }

  /// Screen-wide effects for big moments.
  void _react(GameController c) {
    final fx = _fx.currentState;
    final feedback = c.playerFeedback;
    if (feedback != null && feedback.id != _seenFeedback) {
      _seenFeedback = feedback.id;
      if (c.coachOn) {
        switch (feedback.classification) {
          case MoveClass.brilliant:
            fx?.flash(MoveClass.brilliant.color);
            _ring('power_create');
            _pulse(MoveClass.brilliant.color, 1);
          case MoveClass.great:
            _pulse(MoveClass.great.color, 0.9);
            _ring('prism');
          case MoveClass.best:
            _pulse(Palette.gold, 0.8);
            _ring('gem');
          case MoveClass.mistake:
            fx?.shake(5);
            _pulse(MoveClass.mistake.color, 0.6);
            _ring('mystery');
          case MoveClass.miss || MoveClass.blunder:
            fx?.shake(13);
            fx?.flash(const Color(0xFFD9443E));
            _pulse(const Color(0xFFD9443E), 0.8);
            _ring('invalid');
          default:
        }
      }
    }
    final status = c.game.status;
    if (status != _seenStatus) {
      final was = _seenStatus;
      _seenStatus = status;
      if (was == GameStatus.active) {
        _celebrate(status);
        // The king falls first.
        _overlayDismissed = true;
        Timer(const Duration(milliseconds: 1300), () {
          if (mounted && _controller == c && c.isOver) {
            setState(() => _overlayDismissed = false);
          }
        });
      }
    }
  }

  /// The sound of a verdict, once the piece has landed.
  void _ring(String sound) {
    // The end of the game has its own music.
    if (_controller.isOver) return;
    Timer(const Duration(milliseconds: 260), () {
      if (mounted) Sfx.instance.play(sound);
    });
  }

  void _celebrate(GameStatus status) {
    final trophy = _controller.game.trophyWon == true;
    Sfx.instance.jingle(switch (status) {
      GameStatus.playerWon when trophy => Jingle.treasure,
      GameStatus.playerWon || GameStatus.draw => Jingle.victory,
      _ => Jingle.fail,
    });
    final fx = _fx.currentState;
    if (fx == null) return;
    final size = fx.size;
    if (status == GameStatus.playerWon) {
      fx.fx.confetti(Offset.zero & size, count: 180);
      final rnd = Random();
      for (var i = 0; i < 6; i++) {
        fx.fx.firework(
          Offset(
            size.width * (0.15 + 0.7 * rnd.nextDouble()),
            size.height * (0.12 + 0.35 * rnd.nextDouble()),
          ),
          [Palette.gold, MoveClass.brilliant.color, const Color(0xFFF1D79B)][i %
              3],
          delay: 0.25 + i * 0.35,
        );
      }
      fx.flash(Palette.gold);
      _pulse(Palette.gold, 1, seconds: 5);
    } else if (status == GameStatus.draw) {
      fx.fx.confetti(
        Offset.zero & size,
        count: 60,
        colors: const [Palette.parchment, Palette.draw, Palette.gold],
      );
    } else {
      _pulse(const Color(0xFF8C8270), 0.2, seconds: 4);
    }
  }

  /// Tints the room's light for a moment.
  void _pulse(Color tint, double intensity, {double seconds = 1.8}) {
    _tintTimer?.cancel();
    setState(() {
      _tint = tint;
      _intensity = intensity;
    });
    _tintTimer = Timer(Duration(milliseconds: (seconds * 1000).round()), () {
      if (!mounted) return;
      setState(() {
        _tint = Palette.gold;
        _intensity = 0.3;
      });
    });
  }

  @override
  void dispose() {
    Sfx.instance.getUp();
    _tintTimer?.cancel();
    _controller
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    // Without a connection there is a card that says so.
    if (!mounted || client.offline.value) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _resign() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (context) => const ConfirmDialog(
        title: 'Resign this game?',
        body:
            'I\'ll count it as a win for me. We can still go through it '
            'together afterwards.',
        confirm: 'Resign',
      ),
    );
    if (confirmed == true) await _controller.resign();
  }

  void _ask() {
    final c = _controller..noteHelp();
    showAskCoach(
      context,
      talk: _talk.currentState,
      conversationKey: 'game-${c.game.id}-${c.game.moves.length}',
      fen: c.game.fen,
      recentSan: c.sanMoves,
      studentColor: c.game.playerColor,
    );
  }

  Future<void> _review() async {
    // Seen once is enough: behind the review the board is free.
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _overlayDismissed = true);
    });
    await Navigator.of(context).push(
      FxPageRoute<void>(
        builder: (_) =>
            ReviewScreen(gameId: _controller.game.id!, levels: widget.levels),
      ),
    );
  }

  Future<void> _rematch() async {
    setState(() => _startingRematch = true);
    try {
      final old = _controller.game;
      final ChessGame game;
      if (old.lessonId != null && old.startFen != null) {
        game = await client.learn.startLesson(old.lessonId!);
      } else if (old.lessonId != null) {
        game = await client.learn.startOpeningGame(old.lessonId!, old.level);
      } else {
        game = await client.game.startGame(
          old.level,
          old.playerColor,
          old.coachEnabled,
        );
      }
      if (!mounted) return;
      setState(() {
        _controller
          ..removeListener(_onChanged)
          ..dispose();
        _controller = _createController(game);
      });
      _fx.currentState?.flash(Palette.gold);
    } catch (_) {
      _showMessage('Could not start a new game. Try again.');
    } finally {
      if (mounted) setState(() => _startingRematch = false);
    }
  }

  // ---------------------------------------------------------------------------
  // Browsing

  void _view(int? ply) {
    final moves = _controller.game.moves.length;
    setState(() {
      _viewPly = ply == null || ply >= moves - 1 ? null : max(-1, ply);
    });
  }

  BoardState _positionAt(int ply) {
    final game = _controller.game;
    var board = game.startFen == null
        ? BoardState.initial
        : BoardState.fromFen(game.startFen!);
    for (var i = 0; i <= ply && i < game.moves.length; i++) {
      final move = Move.parse(game.moves[i]);
      if (move != null) board = board.play(move);
    }
    return board;
  }

  /// What the coach may be talking about: the board as it is, and as it was a
  /// move ago.
  List<RulesPosition> _talkedAbout() {
    final ply = _viewPly ?? _controller.game.moves.length - 1;
    return [
      .of(_viewPly == null ? _controller.position : _positionAt(ply)),
      if (ply >= 0) .of(_positionAt(ply - 1)),
    ];
  }

  void _step(int delta) {
    final last = _controller.game.moves.length - 1;
    final current = _viewPly ?? last;
    _view((current + delta).clamp(-1, last));
  }

  // ---------------------------------------------------------------------------
  // Build

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FxScope(
        key: _fx,
        child: AmbientBackground(
          spotlight: const Alignment(0, -0.75),
          tint: _tint,
          intensity: _intensity,
          child: SafeArea(
            child: MoveTalk(
              key: _talk,
              boards: _talkedAbout(),
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                      _step(-1),
                  const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                      _step(1),
                  const SingleActivator(LogicalKeyboardKey.escape): () =>
                      _view(null),
                },
                child: Focus(
                  autofocus: true,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ListenableBuilder(
                        listenable: Settings.instance,
                        builder: (context, _) => LayoutBuilder(
                          builder: (context, constraints) {
                            final w = constraints.maxWidth;
                            final h = constraints.maxHeight;
                            final wide = Breakpoints.sideBySide(w, h);
                            return wide
                                ? _buildWide(constraints)
                                : _buildColumn(constraints);
                          },
                        ),
                      ),
                      if (_controller.isOver &&
                          !_overlayDismissed &&
                          _viewPly == null)
                        _GameOver(
                          game: _controller.game,
                          level: _controller.level,
                          lesson: widget.lesson,
                          canUndo: _controller.canUndo,
                          busy: _startingRematch,
                          onRematch: _rematch,
                          onUndo: _controller.undo,
                          onReview: _review,
                          onLook: () =>
                              setState(() => _overlayDismissed = true),
                          onLobby: () => Navigator.of(context).pop(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Layouts

  /// Phones and tablets in portrait: everything stacked, nothing scrolls.
  Widget _buildColumn(BoxConstraints c) {
    final tablet = c.maxWidth >= Breakpoints.tablet;
    final width = min(c.maxWidth, tablet ? 800.0 : c.maxWidth);
    // The rows under the board are kept tight so the coach has room to talk.
    final actionHeight = tablet ? 76.0 : 60.0;
    final stripHeight = tablet ? 44.0 : 36.0;
    final materialHeight = tablet ? 26.0 : 20.0;
    final topBar = tablet ? 64.0 : 54.0;
    const evalHeight = 22.0;
    final chatMin = tablet ? 190.0 : 116.0;
    final fixed =
        topBar +
        evalHeight +
        materialHeight +
        6 +
        stripHeight +
        actionHeight +
        6;
    final boardSize = min(
      width - (tablet ? 24 : 0),
      c.maxHeight - fixed - chatMin,
    ).clamp(200.0, 860.0);
    return Center(
      child: SizedBox(
        width: width,
        child: Column(
          children: [
            _topBar(compact: !tablet),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
              child: EvalStrip(
                game: _controller.game,
                playerSide: _controller.playerSide,
                height: evalHeight - 8,
              ),
            ),
            Expanded(
              // No wider than the board, which is narrower in a low window.
              child: SizedBox(
                width: boardSize - 12,
                child: GameCoachChat(
                  controller: _controller,
                  lessonTips: widget.lesson?.tips ?? const [],
                  sink: boardSize * 0.025,
                ),
              ),
            ),
            _board(boardSize),
            Container(
              // In line with the board, which is narrower on a tablet.
              width: boardSize,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
              child: MaterialRow(
                balance: MaterialBalance(
                  _controller.position,
                  from: _controller.game.startFen,
                ),
                playerSide: _controller.playerSide,
                size: materialHeight - 4,
              ),
            ),
            MoveStrip(
              sanMoves: _controller.sanMoves,
              selectedPly: _viewPly,
              onSelect: _view,
              verdicts: _verdicts,
              plyOffset: _plyOffset,
              height: stripHeight,
            ),
            _bottomBar(actionHeight),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  /// Landscape tablets and desktops: the board, and a panel beside it.
  Widget _buildWide(BoxConstraints c) {
    // A phone on its side: every line counts.
    final low = c.maxHeight < 520;
    final side = low
        ? (c.maxWidth * 0.42).clamp(280.0, 400.0)
        : (c.maxWidth * 0.34).clamp(
            c.maxWidth < Breakpoints.desktop ? 300.0 : 350.0,
            540.0,
          );
    const evalWidth = 18.0;
    final topBar = low ? 0.0 : 64.0;
    final material = low ? 0.0 : 30.0;
    final boardSize = min(
      c.maxWidth - side - evalWidth - (low ? 44 : 84),
      c.maxHeight - topBar - material - (low ? 12 : 32),
    ).clamp(240.0, 1100.0);
    // As high as the board, but in a small window his words need more.
    final panel = max(
      boardSize + material,
      min(560.0, c.maxHeight - topBar - 16),
    );
    final board = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: boardSize * 0.92,
          child: EvalBar(
            game: _controller.game,
            orientation: _orientation,
            width: evalWidth,
          ),
        ),
        SizedBox(width: low ? 8 : 16),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _board(boardSize),
            if (!low)
              Container(
                width: boardSize * 0.94,
                height: material,
                alignment: Alignment.bottomCenter,
                child: MaterialRow(
                  balance: MaterialBalance(
                    _controller.position,
                    from: _controller.game.startFen,
                  ),
                  playerSide: _controller.playerSide,
                  size: 22,
                ),
              ),
          ],
        ),
        SizedBox(width: low ? 10 : 24),
        SizedBox(
          width: side,
          height: low ? c.maxHeight - 8 : panel,
          child: low ? _lowPanel() : _sidePanel(tight: panel < 640),
        ),
      ],
    );
    return low
        ? Center(child: board)
        : Column(
            children: [
              _topBar(compact: false),
              Expanded(child: Center(child: board)),
            ],
          );
  }

  /// Beside the board on a phone on its side.
  Widget _lowPanel() => Column(
    children: [
      _topBar(compact: true),
      Expanded(
        child: GameCoachChat(
          controller: _controller,
          lessonTips: widget.lesson?.tips ?? const [],
        ),
      ),
      MoveStrip(
        sanMoves: _controller.sanMoves,
        selectedPly: _viewPly,
        onSelect: _view,
        verdicts: _verdicts,
        plyOffset: _plyOffset,
        height: 36,
      ),
      _bottomBar(58),
    ],
  );

  /// Beside the board. When [tight], the moves are a strip instead of a list.
  Widget _sidePanel({required bool tight}) {
    final c = _controller;
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 9,
            child: GameCoachChat(
              controller: c,
              lessonTips: widget.lesson?.tips ?? const [],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 0.7,
            color: Palette.goldDeep.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 8),
          if (tight)
            MoveStrip(
              sanMoves: c.sanMoves,
              selectedPly: _viewPly,
              onSelect: _view,
              verdicts: _verdicts,
              plyOffset: _plyOffset,
              height: 36,
            )
          else ...[
            Row(
              children: [
                Text('Moves', style: Typo.plain(17, color: Palette.gold)),
                const Spacer(),
                StepButton(
                  icon: FluentIcons.chevron_left_24_filled,
                  tooltip: 'Previous move (←)',
                  onTap: c.game.moves.isNotEmpty && (_viewPly ?? 0) > -1
                      ? () => _step(-1)
                      : null,
                ),
                StepButton(
                  icon: FluentIcons.chevron_right_24_filled,
                  tooltip: 'Next move (→)',
                  onTap: _viewPly != null ? () => _step(1) : null,
                ),
              ],
            ),
            Expanded(
              flex: 4,
              child: MoveList(
                sanMoves: c.sanMoves,
                verdicts: _verdicts,
                selectedPly: _viewPly,
                plyOffset: _plyOffset,
                onTap: _view,
              ),
            ),
          ],
          const SizedBox(height: 8),
          _bottomBar(66),
        ],
      ),
    );
  }

  int get _plyOffset {
    final fen = _controller.game.startFen;
    return fen != null && fen.split(' ')[1] == 'b' ? 1 : 0;
  }

  Map<int, MoveClass> get _verdicts => {
    for (final e in _controller.verdicts.entries)
      if (_controller.coachOn || _controller.isOver)
        e.key: e.value.classification,
  };

  Widget _topBar({required bool compact}) {
    final c = _controller;
    final lesson = widget.lesson;
    final level = c.level;
    final status = _StatusLine.of(c);
    return TopBar(
      onBack: () => Navigator.of(context).pop(),
      compact: compact,
      title: lesson?.title ?? level?.name ?? 'Mr. Chess Coach',
      subtitle: status != null
          ? _StatusLine(status: status)
          : Text(
              lesson?.goal ??
                  (level == null ? '' : 'My strength: ${level.rating}'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Typo.body(12.5, color: Palette.parchment),
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (lesson == null && level != null && c.game.lessonId == null) ...[
            TrophyChance(
              level: level,
              possible: c.game.trophyPossible == true && !c.helped,
              size: compact ? 42 : 48,
            ),
          ],
        ],
      ),
    );
  }

  Widget _bottomBar(double height) {
    final c = _controller;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.4),
            end: Offset.zero,
          ).animate(a),
          child: child,
        ),
      ),
      child: c.awaitingDecision && c.playerFeedback != null
          ? Padding(
              key: const ValueKey('pause'),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: PauseBar(controller: c, height: height),
            )
          : KeyedSubtree(
              key: ValueKey('actions-${c.isOver}'),
              child: ActionBar(height: height, items: _actions()),
            ),
    );
  }

  List<ActionItem> _actions() {
    final c = _controller;
    if (c.isOver) {
      return [
        ActionItem(
          label: 'Play again',
          icon: FluentIcons.arrow_counterclockwise_24_filled,
          busy: _startingRematch,
          onTap: _rematch,
        ),
        ActionItem(
          label: 'Review',
          icon: FluentIcons.data_trending_24_filled,
          highlight: true,
          onTap: _review,
        ),
        ActionItem(
          label: 'Ask',
          icon: FluentIcons.chat_multiple_24_filled,
          onTap: _ask,
        ),
        ActionItem(
          label: 'Take back',
          icon: FluentIcons.arrow_undo_24_filled,
          busy: c.pending == PendingAction.undo,
          onTap: c.canUndo ? c.undo : null,
        ),
      ];
    }
    final hintLevel = c.hint?.level ?? 0;
    return [
      ActionItem(
        label: 'Resign',
        icon: FluentIcons.flag_24_filled,
        tooltip: 'Resign the game',
        busy: c.pending == PendingAction.resign,
        onTap: c.pending == null ? _resign : null,
      ),
      ActionItem(
        label: switch (hintLevel) {
          1 => 'More',
          2 => 'Show me',
          _ => 'Hint',
        },
        icon: FluentIcons.lightbulb_24_filled,
        tooltip: 'Hint: first the idea, then the piece, then the move',
        highlight: c.hint != null,
        busy: c.pending == PendingAction.hint,
        onTap: c.canMove && hintLevel < 3 ? c.nextHint : null,
      ),
      ActionItem(
        label: 'Threats',
        icon: FluentIcons.warning_24_filled,
        tooltip: 'What am I threatening?',
        highlight: c.threat != null,
        busy: c.pending == PendingAction.threat,
        onTap: c.canMove ? c.findThreat : null,
      ),
      ActionItem(
        label: 'Ask',
        icon: FluentIcons.chat_multiple_24_filled,
        tooltip: 'Ask me about this position',
        onTap: _ask,
      ),
      ActionItem(
        label: 'Undo',
        icon: FluentIcons.arrow_undo_24_filled,
        tooltip: 'Take back your last move',
        busy: c.pending == PendingAction.undo,
        onTap: c.canUndo ? c.undo : null,
      ),
    ];
  }

  Widget _board(double size) {
    final c = _controller;
    final browsing = _viewPly != null;
    final viewPly = _viewPly;
    final position = viewPly == null ? c.position : _positionAt(viewPly);
    final lastMove = viewPly == null
        ? c.lastMove
        : (viewPly >= 0 ? Move.parse(c.game.moves[viewPly]) : null);
    final arrows = browsing
        ? const <BoardArrow>[]
        : <BoardArrow>[
            if (c.hint?.level == 3) ?BoardArrow.fromUci(c.hint!.uci),
            if (c.threat?.uci != null)
              ?BoardArrow.fromUci(c.threat!.uci, color: BoardArrow.threat),
            if (c.bestMoveArrow != null)
              ?BoardArrow.fromUci(c.bestMoveArrow, color: BoardArrow.best),
            if (c.awaitingDecision && c.playerFeedback?.replyUci != null)
              ?BoardArrow.fromUci(
                c.playerFeedback!.replyUci,
                color: BoardArrow.threat,
              ),
          ];
    // The ply of the move on the board. While a move waits for the server it
    // is already shown (sanMoves) but not yet in game.moves; it has no
    // verdict yet, so no badge from the previous ply may land on it.
    final shownPly = viewPly ?? c.sanMoves.length - 1;
    final verdict = c.verdicts[shownPly];
    final showBadge =
        verdict != null &&
        lastMove != null &&
        (c.coachOn || c.isOver) &&
        (verdict.byPlayer || verdict.classification.isError);
    final hintSquare = !browsing && c.hint != null && c.hint!.level == 2
        ? Square.parse(c.hint!.square ?? '')
        : null;
    final san = viewPly == null || viewPly < 0 ? '' : c.sanMoves[viewPly];
    final inCheck = browsing
        ? san.endsWith('+') || san.endsWith('#')
        : c.isCheck;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _FromTable(
            on: widget.fromTable,
            position: position,
            orientation: _orientation,
            child: ChessBoardView(
              position: position,
              orientation: _orientation,
              legalMoves: browsing ? const {} : c.legalMoves,
              lastMove: lastMove,
              arrows: arrows,
              markedSquare: hintSquare,
              badge: showBadge ? (lastMove.to, verdict.classification) : null,
              inCheck: inCheck,
              mated: san.isEmpty && !browsing
                  ? c.sanMoves.lastOrNull?.endsWith('#') ?? false
                  : san.endsWith('#'),
              onMove: c.play,
              effects: !browsing,
            ),
          ),
          if (browsing)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _view(null),
                child: Align(
                  alignment: const Alignment(0, -0.97),
                  child: Entrance(
                    key: const ValueKey('browsing'),
                    offset: const Offset(0, -10),
                    duration: const Duration(milliseconds: 350),
                    child: _BrowsePill(
                      label: viewPly! < 0
                          ? 'Starting position'
                          : 'Move ${(viewPly + _plyOffset) ~/ 2 + 1}'
                                '${(viewPly + _plyOffset).isEven ? '' : '…'}'
                                ' $san',
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BrowsePill extends StatelessWidget {
  const _BrowsePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        color: Palette.onyx.withValues(alpha: 0.86),
        border: Border.all(color: Palette.gold, width: 1),
        boxShadow: [BoxShadow(color: Palette.goldGlow, blurRadius: 14)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Typo.body(
              12.5,
              color: Palette.ivory,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Palette.gold,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  FluentIcons.fast_forward_24_filled,
                  size: 14,
                  color: Palette.onyx,
                ),
                const SizedBox(width: 3),
                Text(
                  'Back to game',
                  style: Typo.body(
                    11.5,
                    color: Palette.onyx,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FromTable extends StatelessWidget {
  const _FromTable({
    required this.on,
    required this.position,
    required this.orientation,
    required this.child,
  });

  final bool on;
  final BoardState position;
  final Side orientation;
  final Widget child;

  @override
  Widget build(BuildContext context) => on
      ? FlightTarget(
          position: position,
          orientation: orientation,
          child: child,
        )
      : child;
}

/// The trophy of this level, bright for as long as it can be won in this
/// game.
class TrophyChance extends StatelessWidget {
  const TrophyChance({
    super.key,
    required this.level,
    required this.possible,
    this.size = 44,
  });

  final ChessLevel level;
  final bool possible;
  final double size;

  @override
  Widget build(BuildContext context) {
    final text = possible
        ? 'Beat me without help or undo, and the ${level.name} trophy is yours.'
        : 'You had help in this game, so the trophy waits for the next one.';
    return Tooltip(
      message: text,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 4),
      child: SizedBox(
        width: size * 0.86,
        height: size,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 500),
          opacity: possible ? 1 : 0.35,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: possible ? 1 : 0),
            duration: const Duration(milliseconds: 500),
            builder: (context, color, child) => ColorFiltered(
              colorFilter: ColorFilter.saturation(color),
              child: child,
            ),
            child: ArtImage('ui/trophy_${level.index + 1}', height: size),
          ),
        ),
      ),
    );
  }
}

/// A line under the title for the moments that matter: check, a pause, the
/// result. Nothing while the game simply goes on.
class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.status});

  final (String, Color) status;

  static (String, Color)? of(GameController c) => switch (c.game.status) {
    GameStatus.playerWon => ('You won!', Palette.win),
    GameStatus.computerWon => ('I won this one', Palette.loss),
    GameStatus.draw => ('Draw', Palette.draw),
    GameStatus.abandoned => ('Abandoned', Palette.muted),
    GameStatus.active when c.awaitingDecision => ('Paused', Palette.gold),
    GameStatus.active when c.isCheck && c.canMove => ('Check!', Palette.loss),
    GameStatus.active => null,
  };

  @override
  Widget build(BuildContext context) {
    final (text, color) = status;
    return Row(
      key: ValueKey(text),
      mainAxisSize: MainAxisSize.min,
      children: [
        _PulseDot(color: color, pulsing: true),
        const SizedBox(width: 7),
        Text(
          text,
          style: Typo.body(12, color: color, weight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot({required this.color, required this.pulsing});

  final Color color;
  final bool pulsing;

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = widget.pulsing ? _c.value : 0.5;
        return Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color,
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.3 + 0.5 * t),
                blurRadius: 4 + 8 * t,
              ),
            ],
          ),
        );
      },
    );
  }
}

String reasonText(GameEndReason? reason) => switch (reason) {
  GameEndReason.checkmate => 'by checkmate',
  GameEndReason.resignation => 'by resignation',
  GameEndReason.stalemate => 'by stalemate',
  GameEndReason.insufficientMaterial => 'by insufficient material',
  GameEndReason.threefoldRepetition => 'by threefold repetition',
  GameEndReason.fiftyMoveRule => 'by the fifty-move rule',
  GameEndReason.goalReached => 'Lesson goal reached',
  GameEndReason.abandoned || null => '',
};

class _GameOver extends StatelessWidget {
  const _GameOver({
    required this.game,
    required this.level,
    required this.lesson,
    required this.canUndo,
    required this.busy,
    required this.onRematch,
    required this.onUndo,
    required this.onReview,
    required this.onLook,
    required this.onLobby,
  });

  final ChessGame game;
  final ChessLevel? level;
  final GameLesson? lesson;
  final bool canUndo;
  final bool busy;
  final VoidCallback onRematch;
  final VoidCallback onUndo;
  final VoidCallback onReview;
  final VoidCallback onLook;
  final VoidCallback onLobby;

  @override
  Widget build(BuildContext context) {
    final goal = game.endReason == GameEndReason.goalReached;
    final won = goal || game.status == GameStatus.playerWon;
    final trophy = game.trophyWon == true && level != null;
    final reason = reasonText(game.endReason);
    return ResultCard(
      title: switch (game.status) {
        _ when goal => 'Well done',
        GameStatus.playerWon => 'You won',
        GameStatus.computerWon => 'I won',
        _ => 'Draw',
      },
      reason: goal
          ? lesson?.goal ?? ''
          : reason.isEmpty
          ? ''
          : reason[0].toUpperCase() + reason.substring(1),
      celebrate: won,
      medal: trophy ? 'ui/trophy_${level!.index + 1}' : null,
      medalLabel: trophy ? 'The ${level!.name} trophy is yours' : null,
      onClose: onLook,
      children: [
        if (won)
          SaveInvitation(
            text: trophy
                ? 'Sign in, and this trophy is yours for good.'
                : 'Sign in, and I will remember this win.',
            padding: const EdgeInsets.only(bottom: 14),
          ),
        GameButton.play(
          label: 'Review with me',
          width: 270,
          height: 66,
          onPressed: onReview,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: GameButton(
                label: 'Play again',
                height: 52,
                busy: busy,
                onPressed: onRematch,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GameButton(
                label: canUndo && !won ? 'Take back' : 'Done',
                color: ButtonColor.dark,
                height: 52,
                onPressed: canUndo && !won ? onUndo : onLobby,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class TextAction extends StatelessWidget {
  const TextAction({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: Palette.gold),
      child: Text(
        label,
        style: Typo.body(13, color: Palette.gold, weight: FontWeight.w700),
      ),
    );
  }
}

/// The bar at the top of a screen: back, a title, and actions.
class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.onBack,
    this.compact = false,
    this.title,
    this.titleBadge,
    this.subtitle,
    this.trailing,
  });

  final VoidCallback onBack;
  final bool compact;

  /// Without one, the bar only shows the subtitle.
  final String? title;

  /// A small chip next to the title, e.g. the level. Only shown with a [title].
  final String? titleBadge;
  final Widget? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: compact ? 54 : 64,
      child: Padding(
        padding: EdgeInsets.fromLTRB(compact ? 8 : 16, 4, compact ? 8 : 16, 4),
        child: Row(
          children: [
            RoundButton(
              label: 'Back',
              icon: FluentIcons.chevron_left_24_filled,
              size: compact ? 42 : 48,
              onPressed: onBack,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title case final title?)
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: Typo.display(
                              compact ? 24 : 28,
                              color: Palette.gold,
                            ),
                          ),
                        ),
                        if (titleBadge case final badge?) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: Palette.goldDeep.withValues(alpha: 0.7),
                              ),
                            ),
                            child: Text(
                              badge,
                              style: Typo.body(
                                11,
                                color: Palette.parchment,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  if (subtitle case final s?) ...[
                    if (title != null) const SizedBox(height: 2),
                    s,
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.body,
    required this.confirm,
    this.keep = 'Keep playing',
  });

  final String title;
  final String body;
  final String confirm;
  final String keep;

  @override
  Widget build(BuildContext context) => PaperDialog(
    title: title,
    width: 380,
    closable: false,
    child: Column(
      children: [
        Text(
          body,
          textAlign: TextAlign.center,
          style: Typo.body(15, color: Palette.ink),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: GameButton(
                label: confirm,
                color: ButtonColor.red,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GameButton(
                label: keep,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
