import 'dart:async';
import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../audio/sfx.dart';
import '../game/chess_model.dart';
import '../game/game_controller.dart' show MaterialBalance;
import '../screens/game_screen.dart' show ConfirmDialog;
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/chess_board.dart';
import '../widgets/fx.dart';
import '../widgets/game_panels.dart';
import '../widgets/lettering.dart';
import '../widgets/motion.dart';
import 'invite_card.dart';
import 'match_controller.dart';
import 'match_talk.dart';

/// A game against another player: both players with their clocks, the board,
/// the moves, and a word in between.
class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key, required this.match});

  final MatchView match;

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  late MatchController _c = _begin(widget.match);
  final _fx = GlobalKey<FxScopeState>();

  /// The move shown while looking back, or null for the game as it is.
  int? _viewPly;
  bool _celebrated = false;
  bool _resultOpen = false;
  bool _low = false;

  MatchController _begin(MatchView match) {
    _celebrated =
        match.status != MatchStatus.active &&
        match.status != MatchStatus.waiting;
    _resultOpen = _celebrated;
    _low = false;
    return MatchController(match)
      ..addListener(_changed)
      ..trouble.addListener(_showTrouble)
      ..clocks.addListener(_watchClock);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _showTrouble() {
    final text = _c.trouble.value;
    if (text == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// A bell when the own time gets short.
  void _watchClock() {
    if (_low || _c.isOver || _c.match.tempo == Tempo.relaxed) return;
    final clocks = _c.clocks.value;
    final mine = _c.mySide == Side.white ? clocks.white : clocks.black;
    if (mine > 0 && mine < 20000 && _c.match.clockRunning) {
      _low = true;
      Sfx.instance.play('bell');
    }
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    if (_c.match.rematchId != null && _resultOpen && _c.isOver) {
      unawaited(_openRematch(_c.match.rematchId!));
      return;
    }
    if (_c.isOver && !_celebrated) {
      _celebrated = true;
      final won = _c.won;
      Sfx.instance.jingle(won == false ? Jingle.fail : Jingle.victory);
      if (won == true) {
        final fx = _fx.currentState;
        if (fx != null && !calm(context)) {
          fx.flash(Palette.gold);
          fx.fx.confetti(Offset.zero & fx.size, count: 150);
          for (var i = 0; i < 4; i++) {
            fx.fx.firework(
              Offset(
                fx.size.width * (0.2 + 0.2 * i),
                fx.size.height * (0.16 + 0.12 * (i % 2)),
              ),
              const [Palette.gold, Palette.moon, Palette.goldLight][i % 3],
              delay: 0.2 + 0.35 * i,
            );
          }
        }
      }
      // The king falls first.
      Timer(const Duration(milliseconds: 1300), () {
        if (mounted) setState(() => _resultOpen = true);
      });
    }
  }

  Future<void> _openRematch(int id) async {
    final old = _c;
    _c = _begin(
      old.match.copyWith(
        id: id,
        status: MatchStatus.active,
        moves: const [],
        sanMoves: const [],
        fen: BoardState.initialFen,
        legalMoves: const {},
        rematchId: null,
        endReason: null,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
      ),
    );
    _viewPly = null;
    old
      ..removeListener(_changed)
      ..dispose();
    setState(() {});
  }

  void _view(int? ply) => setState(() => _viewPly = ply);

  Future<void> _resign() async {
    final sure = await showDialog<bool>(
      context: context,
      barrierColor: Palette.veil,
      builder: (_) => _c.match.moves.length < 2
          ? const ConfirmDialog(
              title: 'Call it off?',
              body: 'The game has not really begun, so nobody loses.',
              confirm: 'Call it off',
            )
          : const ConfirmDialog(
              title: 'Resign?',
              body: 'Your opponent wins the game.',
              confirm: 'Resign',
            ),
    );
    if (sure == true) await _c.resign();
  }

  Future<void> _talk() => showDialog<void>(
    context: context,
    barrierColor: Palette.veil,
    builder: (_) => TalkDialog(controller: _c),
  );

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _step(-1),
      const SingleActivator(LogicalKeyboardKey.arrowRight): () => _step(1),
    },
    child: Focus(
      autofocus: true,
      child: Scaffold(
        body: FxScope(
          key: _fx,
          child: AmbientBackground(
            spotlight: const Alignment(0, -0.75),
            tint: _c.isOver && _c.won == true
                ? Palette.goldBright
                : Palette.gold,
            intensity: _c.isOver && _c.won == true ? 0.9 : 0.3,
            child: SafeArea(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  LayoutBuilder(
                    builder: (context, c) =>
                        c.maxWidth >= Breakpoints.desktop ||
                            c.maxWidth > c.maxHeight * 1.1
                        ? _wide(c.biggest)
                        : _tall(c.biggest),
                  ),
                  if (_c.isWaiting)
                    ColoredBox(
                      color: Palette.veil,
                      child: Center(
                        child: SingleChildScrollView(
                          child: InviteCard(
                            match: _c.match,
                            onWithdraw: () async {
                              final navigator = Navigator.of(context);
                              await _c.resign();
                              navigator.pop();
                            },
                          ),
                        ),
                      ),
                    ),
                  if (_resultOpen && _c.isOver && _viewPly == null)
                    _Result(
                      controller: _c,
                      onClose: () => setState(() => _resultOpen = false),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  void _step(int delta) {
    final last = _c.sanMoves.length - 1;
    final next = (_viewPly ?? last) + delta;
    _view(next >= last ? null : max(-1, next));
  }

  // -------------------------------------------------------------------- Layout

  Widget _top({required double height}) => SizedBox(
    height: height,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          RoundButton(
            label: 'Back',
            icon: FluentIcons.chevron_left_24_filled,
            size: min(46, height * 0.84),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _status,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Typo.plain(20, color: Palette.parchment),
            ),
          ),
          Text(
            '${_c.match.tempo.label}  ·  '
            '${_c.match.rated ? 'Rated' : 'Friendly'}',
            style: Typo.body(13, color: Palette.muted),
          ),
          const SizedBox(width: 6),
        ],
      ),
    ),
  );

  String get _status {
    if (!_c.connected) return 'Reconnecting';
    if (_c.isWaiting) return 'Your invitation';
    if (_c.isOver) return resultTitle(_c);
    if (_c.match.drawOfferedByMe) return 'Draw offered';
    return _c.position.turn == _c.mySide
        ? (_c.isCheck ? 'You are in check' : 'Your move')
        : '${_c.match.opponent?.name ?? 'Your opponent'} moves';
  }

  Widget _tall(Size size) {
    final tablet = size.width >= Breakpoints.tablet;
    final low = size.height < 700;
    final top = tablet ? 60.0 : 46.0;
    final bar = tablet ? 76.0 : (low ? 54.0 : 62.0);
    final strip = tablet ? 48.0 : 40.0;
    final actions = tablet ? 88.0 : (low ? 62.0 : 74.0);
    final width = tablet ? min(size.width - 48, 860.0) : size.width;
    final board = min(
      width,
      size.height - top - 2 * bar - strip - actions - 28,
    ).clamp(200.0, 860.0);
    return Center(
      child: SizedBox(
        width: max(board, min(width, 520)),
        child: Column(
          children: [
            _top(height: top),
            const Spacer(),
            _player(opponent: true, height: bar),
            const SizedBox(height: 4),
            _board(board),
            const SizedBox(height: 4),
            _player(opponent: false, height: bar),
            const Spacer(),
            _strip(strip),
            _actions(actions),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _wide(Size size) {
    final low = size.height < 520;
    final top = low ? 44.0 : 60.0;
    final side = (size.width * 0.33).clamp(290.0, 430.0);
    final board = min(
      size.height - (low ? 12 : top + 24),
      size.width - side - 60,
    ).clamp(220.0, 1000.0);
    final bar = low ? 52.0 : 72.0;
    final panel = SizedBox(
      width: side,
      height: low ? size.height - 12 : board,
      child: Column(
        children: [
          if (low) _top(height: top),
          _player(opponent: true, height: bar),
          const SizedBox(height: 8),
          Expanded(
            child: low
                ? Center(child: _strip(40))
                : Panel(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Column(
                      children: [
                        _strip(44),
                        const SizedBox(height: 8),
                        Expanded(child: TalkPanel(controller: _c)),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          _actions(low ? 56 : 78, talk: low),
          const SizedBox(height: 8),
          _player(opponent: false, height: bar),
        ],
      ),
    );
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [_board(board), const SizedBox(width: 24), panel],
    );
    return low
        ? row
        : Column(
            children: [
              _top(height: top),
              Expanded(child: row),
            ],
          );
  }

  Widget _player({required bool opponent, required double height}) {
    final side = opponent ? _c.mySide.opposite : _c.mySide;
    return PlayerPlate(
      card: opponent ? _c.match.opponent : _c.match.me,
      side: side,
      height: height,
      turn: _c.match.status == MatchStatus.active && _c.position.turn == side,
      balance: MaterialBalance(_c.position),
      clocks: _c.clocks,
      tempo: _c.match.tempo,
      said: _c.said.stream.where((m) => (m.mine != true) == opponent),
      below: !opponent,
    );
  }

  Widget _strip(double height) => MoveStrip(
    sanMoves: _c.sanMoves,
    selectedPly: _viewPly,
    onSelect: _view,
    height: height,
  );

  Widget _actions(double height, {bool talk = true}) {
    final match = _c.match;
    if (match.drawOfferedToMe && !_c.isOver) {
      return PopIn(
        from: 0.8,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Draw?',
                  textAlign: TextAlign.center,
                  style: Typo.plain(22),
                ),
              ),
              GameButton(
                label: 'Agree',
                height: min(54, height),
                onPressed: _c.offerDraw,
              ),
              const SizedBox(width: 8),
              GameButton(
                label: 'Play on',
                color: ButtonColor.dark,
                height: min(54, height),
                onPressed: _c.declineDraw,
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      );
    }
    return ActionBar(
      height: height,
      items: [
        if (_c.isOver)
          ActionItem(
            label: 'Result',
            icon: FluentIcons.trophy_24_filled,
            highlight: true,
            onTap: () => setState(() {
              _viewPly = null;
              _resultOpen = true;
            }),
          )
        else ...[
          ActionItem(
            label: 'Resign',
            icon: FluentIcons.flag_24_filled,
            onTap: match.status == MatchStatus.active ? _resign : null,
          ),
          ActionItem(
            label: 'Draw',
            icon: FluentIcons.handshake_24_filled,
            tooltip: 'Offer a draw',
            highlight: match.drawOfferedByMe,
            onTap:
                match.status == MatchStatus.active &&
                    !match.drawOfferedByMe &&
                    match.moves.length > 1
                ? _c.offerDraw
                : null,
          ),
        ],
        if (talk)
          ActionItem(
            label: match.chatAllowed ? 'Chat' : 'React',
            icon: FluentIcons.chat_24_filled,
            onTap: match.opponent == null ? null : _talk,
          ),
      ],
    );
  }

  Widget _board(double size) {
    final browsing = _viewPly != null;
    final ply = _viewPly;
    final san = ply == null
        ? _c.sanMoves.lastOrNull ?? ''
        : ply < 0
        ? ''
        : _c.sanMoves[ply];
    return SizedBox.square(
      dimension: size,
      child: ChessBoardView(
        key: ValueKey(_c.match.id),
        position: ply == null ? _c.position : _c.positionAt(ply),
        orientation: _c.mySide,
        legalMoves: browsing ? const {} : _c.legalMoves,
        lastMove: ply == null
            ? _c.lastMove
            : ply < 0
            ? null
            : Move.parse(_c.match.moves[ply]),
        inCheck: san.endsWith('+') || san.endsWith('#'),
        mated: san.endsWith('#'),
        effects: !browsing,
        onMove: _c.play,
      ),
    );
  }
}

String resultTitle(MatchController c) => switch (c.won) {
  true => 'You won',
  false => 'You lost',
  null when c.match.status == MatchStatus.aborted => 'Not played',
  null => 'Draw',
};

String resultReason(MatchController c) {
  final winner = c.won == true;
  return switch (c.match.endReason) {
    MatchEndReason.checkmate => 'By checkmate',
    MatchEndReason.resignation =>
      winner ? 'Your opponent resigned' : 'You resigned',
    MatchEndReason.timeout =>
      winner ? 'Your opponent ran out of time' : 'You ran out of time',
    MatchEndReason.stalemate => 'By stalemate',
    MatchEndReason.insufficientMaterial => 'Neither side can checkmate',
    MatchEndReason.threefoldRepetition => 'The position came up three times',
    MatchEndReason.fiftyMoveRule => 'Fifty moves without progress',
    MatchEndReason.agreement => 'By agreement',
    MatchEndReason.notStarted || null => 'The game never began',
  };
}

/// Name, rating, taken pieces and clock of one player. What they say pops up
/// beside their name.
class PlayerPlate extends StatelessWidget {
  const PlayerPlate({
    super.key,
    required this.card,
    required this.side,
    required this.height,
    required this.turn,
    required this.balance,
    required this.clocks,
    required this.tempo,
    required this.said,
    required this.below,
  });

  final PlayerCard? card;
  final Side side;
  final double height;
  final bool turn;
  final MaterialBalance balance;
  final ValueNotifier<({int white, int black})> clocks;
  final Tempo tempo;
  final Stream<MatchMessage> said;

  /// Whether it is under the board, so that bubbles rise from it.
  final bool below;

  @override
  Widget build(BuildContext context) {
    final card = this.card;
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: height * 0.86,
                  child: Plate(
                    'ui/slot_square${turn ? '_on' : ''}',
                    scale: height / 90,
                    child: DecoratedBox(
                      // The black king needs some light behind him.
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            Palette.paper.withValues(
                              alpha: side == Side.black ? 0.75 : 0,
                            ),
                            Palette.paper.withValues(alpha: 0),
                          ],
                          stops: const [0.25, 1],
                        ),
                      ),
                      child: Image.asset(
                        pieceAsset(side, Role.king),
                        height: height * 0.62,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (card != null) ...[
                            Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: card.online
                                    ? Palette.win
                                    : Palette.muted.withValues(alpha: 0.5),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: Text(
                              card?.name ?? 'Your friend',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Typo.plain(height * 0.3),
                            ),
                          ),
                          if (card != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              '${card.rating}${card.provisional ? '?' : ''}',
                              style: Typo.plain(
                                height * 0.25,
                                color: Palette.gold,
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: height * 0.05),
                      TakenPieces(
                        balance: balance,
                        side: side,
                        size: height * 0.29,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (card != null)
                  _Clock(
                    clocks: clocks,
                    side: side,
                    height: height * 0.72,
                    running: turn,
                    tempo: tempo,
                  ),
              ],
            ),
            Positioned(
              left: height * 0.9,
              right: 0,
              top: below ? null : height * 0.12,
              bottom: below ? height * 0.12 : null,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SaidBubble(said: said, size: height),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Clock extends StatelessWidget {
  const _Clock({
    required this.clocks,
    required this.side,
    required this.height,
    required this.running,
    required this.tempo,
  });

  final ValueNotifier<({int white, int black})> clocks;
  final Side side;
  final double height;
  final bool running;
  final Tempo tempo;

  static String text(int ms, Tempo tempo) {
    final seconds = (ms / 1000).ceil();
    if (tempo == Tempo.relaxed) {
      final hours = seconds ~/ 3600;
      if (hours >= 24) {
        final days = (hours / 24).round();
        return days == 1 ? '1 day' : '$days days';
      }
      if (hours > 0) return '$hours h';
      return '${max(1, seconds ~/ 60)} min';
    }
    String two(int n) => n.toString().padLeft(2, '0');
    return '${seconds ~/ 60}:${two(seconds % 60)}';
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: clocks,
    builder: (context, value, _) {
      final ms = side == Side.white ? value.white : value.black;
      final low = running && tempo != Tempo.relaxed && ms < 20000;
      return SizedBox(
        width: height * 2.05,
        height: height,
        child: Plate(
          low
              ? 'ui/button_red'
              : running
              ? 'ui/button_gold'
              : 'ui/button_dark',
          scale: height / 60,
          child: Label(
            text(ms, tempo),
            size: height * 0.46,
            weight: FontWeight.w800,
            color: running && !low ? Palette.ink : Palette.paper,
          ),
        ),
      );
    },
  );
}

/// How the game ended, what it did to the rating, and another one.
class _Result extends StatelessWidget {
  const _Result({required this.controller, required this.onClose});

  final MatchController controller;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final match = controller.match;
    final won = controller.won;
    final change = match.ratingChange;
    final rating = match.me.rating;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onClose,
      child: ColoredBox(
        color: Palette.veil,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: PopIn(
                from: 0.7,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    if (won == true)
                      const Positioned(
                        top: -110,
                        child: Rays(size: 360),
                      ),
                    Panel.dialog(
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              resultTitle(controller),
                              style: Typo.title(40, color: Palette.ink),
                            ),
                            Text(
                              resultReason(controller),
                              textAlign: TextAlign.center,
                              style: Typo.body(15, color: Palette.inkMuted),
                            ),
                            if (match.rated && change != null) ...[
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CountUp(
                                    from: rating - change,
                                    value: rating,
                                    duration: const Duration(
                                      milliseconds: 1400,
                                    ),
                                    builder: (context, v) => Text(
                                      '$v',
                                      style: Typo.plain(
                                        36,
                                        color: Palette.ink,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    change >= 0 ? '+$change' : '−${-change}',
                                    style: Typo.plain(
                                      22,
                                      color: change >= 0
                                          ? const Color(0xFF3F7A3A)
                                          : const Color(0xFFB23A2C),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 20),
                            if (match.status != MatchStatus.aborted) ...[
                              if (match.rematchOfferedToMe)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    '${match.opponent?.name} wants to play '
                                    'again',
                                    textAlign: TextAlign.center,
                                    style: Typo.body(15, color: Palette.ink),
                                  ),
                                ),
                              GameButton.play(
                                label: match.rematchOfferedByMe
                                    ? 'Waiting'
                                    : 'Play again',
                                width: 240,
                                height: 68,
                                busy: match.rematchOfferedByMe,
                                onPressed: controller.rematch,
                              ),
                              const SizedBox(height: 10),
                            ],
                            GameButton(
                              label: 'Done',
                              color: ButtonColor.dark,
                              width: 160,
                              height: 50,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: -8,
                      right: -8,
                      child: CloseStone(onPressed: onClose),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
