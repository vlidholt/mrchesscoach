import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart' hide Matrix4;
import 'package:mrchesscoach_client/mrchesscoach_client.dart' show MoveClass;

import '../audio/sfx.dart';
import '../board/geometry.dart';
import '../board/marks.dart';
import '../board/piece_film.dart';
import '../game/chess_model.dart';
import '../dev/remote.dart';
import '../theme.dart';
import 'fx.dart';
import 'move_talk.dart';
import 'motion.dart';
import 'move_badge.dart';
import 'stars.dart';

/// The picture of a piece, for the 2D board and for lists.
String pieceAsset(Side color, Role role) =>
    'assets/images/pieces/${color == Side.white ? 'w' : 'b'}${role.letter}.webp';

const _boardAsset = 'assets/images/board.webp';

/// Every piece and board image, for precaching.
Iterable<String> get allBoardAssets => [
  _boardAsset,
  for (final side in Side.values)
    for (final role in Role.values) pieceAsset(side, role),
];

const _slide = Duration(milliseconds: 280);

/// The centre of [square] on a [ChessBoardView] [size] pixels wide, seen
/// from [orientation]. For effects fired from outside the board.
Offset boardSquareCenter(Square square, double size, Side orientation) =>
    BoardGeometry(size, orientation).center(square);

/// The width of one square on a [ChessBoardView] [size] pixels wide.
double boardSquareSize(double size) => size * (1 - 2 * BoardGeometry.edge) / 8;

/// An arrow drawn on the board, e.g. a hint or a threat.
class BoardArrow {
  const BoardArrow(this.from, this.to, {this.color = Palette.gold});

  /// An arrow for a UCI move such as `e2e4`; null if it can't be parsed.
  static BoardArrow? fromUci(String? uci, {Color color = Palette.gold}) {
    final move = uci == null ? null : Move.parse(uci);
    return move == null ? null : BoardArrow(move.from, move.to, color: color);
  }

  final Square from;
  final Square to;
  final Color color;

  String get key => '${from.name}${to.name}${color.toARGB32()}';

  static const best = Color(0xFF8BC34A);
  static const threat = Color(0xFFE5533D);
  static const idea = Color(0xFF6FA8DC);
}

/// An interactive chessboard, in 3D or seen from straight above, as the
/// player likes it.
class ChessBoardView extends StatefulWidget {
  const ChessBoardView({
    super.key,
    required this.position,
    required this.orientation,
    required this.legalMoves,
    required this.onMove,
    this.lastMove,
    this.arrows = const [],
    this.inCheck = false,
    this.markedSquare,
    this.stars = const {},
    this.badge,
    this.effects = true,
    this.mated = false,
  });

  final BoardState position;

  /// The side shown at the bottom.
  final Side orientation;

  /// Legal destinations for the pieces the user may move. Empty when the
  /// board is read-only.
  final Map<Square, Set<Square>> legalMoves;

  final void Function(Move move) onMove;
  final Move? lastMove;

  /// Whether the side to move is in check.
  final bool inCheck;

  /// Whether that check ends the game. The king falls.
  final bool mated;

  /// Arrows to draw, e.g. a hint, the best move or a threat.
  final List<BoardArrow> arrows;

  /// A square to draw attention to (hint: "this piece").
  final Square? markedSquare;

  /// Squares with a star to collect, in the rules lessons.
  final Set<Square> stars;

  /// A verdict badge shown on a square, usually the last move's target.
  final (Square, MoveClass)? badge;

  /// Particles and light for moves, captures, checks and verdicts. Off while
  /// browsing through earlier positions.
  final bool effects;

  @override
  State<ChessBoardView> createState() => _ChessBoardViewState();
}

class _ChessBoardViewState extends State<ChessBoardView> {
  var _sprites = <_Sprite>[];
  final _ghosts = <_Sprite>[];

  /// Captured pieces that fly off, and the way they were hit.
  final _knocked = <(_Sprite, Offset)>[];
  int _nextId = 0;

  Square? _selected;
  _Drag? _drag;
  _Press? _press;

  /// Sprites that should jump instead of slide (they were dropped by hand).
  final _instant = <int>{};
  final _instantSquares = <Square>{};

  /// A pawn move waiting for the user to pick the promotion piece.
  ({Square from, Square to})? _promotion;

  /// Glowing streaks behind pieces that are sliding.
  final _trails = <_Trail>[];
  int _nextTrail = 0;

  /// The current board geometry, for effects fired outside of build.
  BoardGeometry? _geometry;

  @override
  void initState() {
    super.initState();
    // Plays a move on the board that was opened last, by dragging.
    DevRemote.on('move', (args) async {
      final uci = args['uci']!;
      final g = _geometry!;
      final box = context.findRenderObject()! as RenderBox;
      final frame = DevRemote.screen.currentContext!.findRenderObject();
      final from = box.localToGlobal(
        g.center(Square.parse(uci.substring(0, 2))!),
        ancestor: frame,
      );
      final to = box.localToGlobal(
        g.center(Square.parse(uci.substring(2, 4))!),
        ancestor: frame,
      );
      return DevRemote.perform('drag', {
        'x': '${from.dx}',
        'y': '${from.dy}',
        'x2': '${to.dx}',
        'y2': '${to.dy}',
        'ms': '200',
      });
    });
    // Where the pieces stand on it, such as `Ke1`, and whose turn it is.
    DevRemote.on(
      'board',
      (_) async => [
        widget.position.turn.name,
        for (final MapEntry(key: square, value: piece)
            in widget.position.pieces.entries)
          '${piece.color.name} ${piece.role.name} ${square.name}',
      ],
    );
    _sprites = [
      for (final MapEntry(key: square, value: piece)
          in widget.position.pieces.entries)
        _Sprite(_nextId++, piece, square),
    ];
  }

  @override
  void didUpdateWidget(ChessBoardView old) {
    super.didUpdateWidget(old);
    if (old.position.placementKey != widget.position.placementKey) {
      _reconcile(widget.position);
    }
    if (widget.effects) {
      final badge = widget.badge;
      if (badge != null && badge != old.badge) {
        // Skip the flare if the badge is gone by then (a quick take-back).
        _later(_slide, () {
          if (widget.badge == badge) _verdictFx(badge.$1, badge.$2);
        });
      }
      if (widget.inCheck && !old.inCheck) {
        final king = widget.position.kingOf(widget.position.turn);
        if (king != null) {
          _later(_slide, () {
            if (!widget.inCheck || !widget.effects) return;
            Sfx.instance.play('bell');
            _checkFx(king);
          });
        }
      }
    }
    if (widget.legalMoves.isEmpty) {
      _selected = null;
      _drag = null;
      _promotion = null;
    }
  }

  /// Matches the new board against the current sprites so that moved pieces
  /// keep their identity and slide, and captured ones fade out.
  void _reconcile(BoardState board) {
    final remaining = [..._sprites];
    final next = <_Sprite>[];
    final added = <(Square, Piece)>[];
    final moves = <(Square, Square, Piece, bool)>[];

    for (final MapEntry(key: square, value: piece) in board.pieces.entries) {
      final same = remaining.where(
        (s) => s.square == square && s.piece == piece,
      );
      if (same.isNotEmpty) {
        next.add(same.first);
        remaining.remove(same.first);
      } else {
        added.add((square, piece));
      }
    }

    for (final (square, piece) in added) {
      // A piece of the same kind that left its square moved here; a pawn
      // that vanished from the 7th rank may have been promoted.
      var candidates = remaining.where((s) => s.piece == piece).toList();
      if (candidates.isEmpty && (square.rank == 0 || square.rank == 7)) {
        candidates = remaining
            .where(
              (s) => s.piece.color == piece.color && s.piece.role == Role.pawn,
            )
            .toList();
      }
      if (candidates.isNotEmpty) {
        candidates.sort(
          (a, b) => _distance(
            a.square,
            square,
          ).compareTo(_distance(b.square, square)),
        );
        final moved = candidates.first;
        remaining.remove(moved);
        next.add(_Sprite(moved.id, piece, square));
        moves.add((
          moved.square,
          square,
          piece,
          moved.piece.role != piece.role,
        ));
      } else {
        next.add(_Sprite(_nextId++, piece, square));
      }
    }

    if (widget.effects && moves.length <= 2) {
      for (final (from, to, piece, promoted) in moves) {
        _moveFx(
          from,
          to,
          piece,
          promoted,
          instant: _instantSquares.contains(from),
        );
      }
      for (final ghost in remaining) {
        final from = moves.firstOrNull?.$1;
        final at = _instantSquares.isEmpty ? _slide * 0.75 : Duration.zero;
        _later(at, () => _captureFx(ghost.square, ghost.piece, from: from));
      }
      if (moves.isNotEmpty) {
        final capture = remaining.isNotEmpty;
        _later(
          _instantSquares.isEmpty ? _slide * 0.85 : Duration.zero,
          () => Sfx.instance.place(capture: capture),
        );
        // Castling: the rook follows the king.
        if (moves.length == 2) {
          _later(
            _slide * 0.85 + const Duration(milliseconds: 110),
            Sfx.instance.place,
          );
        }
        if (moves.any((m) => m.$4)) {
          _later(_slide, () => Sfx.instance.play('power_create'));
        }
      }
    }
    final byHand = _instantSquares.isNotEmpty;
    _instantSquares.clear();

    // Whatever is left was captured. It stands there until it is hit.
    final hit = widget.effects && moves.isNotEmpty && moves.length <= 2;
    for (final ghost in remaining) {
      if (byHand && !hit) continue;
      if (!byHand) _ghosts.add(ghost);
      final way = hit
          ? (ghost.square.file - moves.first.$1.file).toDouble()
          : 0.0;
      final up = hit
          ? (moves.first.$1.rank - ghost.square.rank).toDouble()
          : 0.0;
      final push =
          Offset(way, up) * (widget.orientation == Side.white ? 1 : -1);
      void strike() => setState(() {
        _ghosts.remove(ghost);
        if (!hit || MediaQuery.disableAnimationsOf(context)) return;
        final knocked = (
          ghost,
          push.distance == 0 ? const Offset(0, -1) : push / push.distance,
        );
        _knocked.add(knocked);
        _later(
          KnockedPiece.duration,
          () => setState(() => _knocked.remove(knocked)),
        );
      });
      _later(byHand ? Duration.zero : _slide * 0.7, strike);
    }
    _sprites = next;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _instant.isNotEmpty) setState(_instant.clear);
    });
  }

  static int _distance(Square a, Square b) =>
      max((a.file - b.file).abs(), (a.rank - b.rank).abs());

  bool _isPromotion(Square from, Square to) {
    final piece = widget.position.pieceAt(from);
    return piece?.role == Role.pawn && (to.rank == 0 || to.rank == 7);
  }

  void _attempt(Square from, Square to, {bool dropped = false}) {
    if (!(widget.legalMoves[from]?.contains(to) ?? false)) return;
    if (dropped) {
      final sprite = _sprites.where((s) => s.square == from).firstOrNull;
      if (sprite != null) _instant.add(sprite.id);
      _instantSquares.add(from);
    }
    setState(() => _selected = null);
    if (_isPromotion(from, to)) {
      setState(() => _promotion = (from: from, to: to));
      return;
    }
    widget.onMove(Move(from, to));
  }

  void _promote(Role role) {
    final p = _promotion;
    if (p == null) return;
    setState(() => _promotion = null);
    widget.onMove(Move(p.from, p.to, role));
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.maxWidth;
          final g = _geometry;
          return _buildBoard(
            g != null && g.size == size && g.orientation == widget.orientation
                ? g
                : _geometry = BoardGeometry(size, widget.orientation),
          );
        },
      ),
    );
  }

  Widget _buildBoard(BoardGeometry g) {
    final interactive = widget.legalMoves.isNotEmpty;
    return MouseRegion(
      cursor: interactive ? SystemMouseCursors.click : SystemMouseCursors.basic,
      // Raw pointer events rather than tap and pan recognizers: a press on a
      // piece selects it, and the release decides between tap and drop.
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: interactive ? (e) => _pointerDown(g, e) : null,
        onPointerMove: interactive
            ? (e) => _pointerMove(g, e.localPosition)
            : null,
        onPointerUp: interactive ? (e) => _pointerUp(g, e.localPosition) : null,
        onPointerCancel: (_) => setState(() {
          _press = null;
          _drag = null;
        }),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: _flatBoard(g, _marks(g))),
            // Too small to read on preview boards.
            if (g.size >= 180)
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: _CoordinatesPainter(g)),
                  ),
                ),
              ),
            for (final trail in _trails) _trail(g, trail),
            for (final (sprite, push) in _knocked)
              Positioned.fill(
                key: ValueKey('knocked-${sprite.id}'),
                child: IgnorePointer(
                  child: KnockedPiece(
                    piece: sprite.piece,
                    from: g.center(sprite.square),
                    square: g.square,
                    push: push,
                  ),
                ),
              ),
            if (widget.badge case (final square, final cls))
              _badge(g, square, cls),
            if (_promotion case final p?) _promotionPicker(g, p.to),
          ],
        ),
      ),
    );
  }

  /// What the player wants to see of the coach's words. It takes the place of
  /// the other arrows, so that there is only one thing to look at.
  TalkedMove? get _talked => MoveTalk.shownOn(context);

  List<BoardArrow> get _arrows => switch (_talked) {
    null => widget.arrows,
    final talked => [?talked.arrow],
  };

  /// What lies on the squares.
  Set<(Mark, Square)> _marks(BoardGeometry g) {
    final focus = _drag?.from ?? _selected;
    final targets = focus == null
        ? const <Square>{}
        : widget.legalMoves[focus] ?? const {};
    final aim = _drag == null ? null : g.squareAt(_drag!.pointer);
    return {
      if (widget.lastMove case final m?) ...{
        (Mark.from, m.from),
        (Mark.to, m.to),
      },
      if (widget.inCheck)
        if (widget.position.kingOf(widget.position.turn) case final king?)
          (Mark.check, king),
      if (_talked case final talked?) ...{
        (Mark.idea, talked.to),
        if (talked.from case final from?) (Mark.idea, from),
      } else if (widget.markedSquare case final square?)
        (Mark.idea, square),
      if (focus != null) (Mark.focus, focus),
      if (aim != null && targets.contains(aim)) (Mark.aim, aim),
      for (final t in targets)
        (
          widget.position.pieceAt(t) == null ? Mark.free : Mark.capture,
          t,
        ),
    };
  }

  Widget _flatBoard(BoardGeometry g, Set<(Mark, Square)> marks) {
    final fallen = widget.mated
        ? widget.position.kingOf(widget.position.turn)
        : null;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The shadow of the board on the table.
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(g.size * 0.012),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xBF000000),
                  blurRadius: g.size * 0.07,
                  offset: Offset(0, g.size * 0.03),
                ),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: Image.asset(
            _boardAsset,
            fit: BoxFit.fill,
            // The picture is large; small boards must not hold all of it.
            cacheWidth: g.size < 280 ? 512 : null,
            filterQuality: FilterQuality.medium,
          ),
        ),
        for (final (kind, square) in marks)
          Positioned.fromRect(
            key: ValueKey('$kind-${square.name}'),
            rect: g.rect(square),
            child: IgnorePointer(child: _FlatMark(kind)),
          ),
        for (final square in widget.stars)
          Positioned.fromRect(
            key: ValueKey('star-${square.name}'),
            rect: g.rect(square),
            child: IgnorePointer(child: _StarToCollect(size: g.square * 0.62)),
          ),
        for (final ghost in _ghosts) _ghost(g, ghost),
        for (final s in _sprites) _piece(g, s, fallen: s.square == fallen),
        for (final h in _arrows)
          Positioned.fill(
            key: ValueKey(h.key),
            child: IgnorePointer(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
                builder: (context, t, _) => CustomPaint(
                  painter: _ArrowPainter(
                    g.center(h.from),
                    g.center(h.to),
                    g.square,
                    t,
                    h.color,
                  ),
                ),
              ),
            ),
          ),
        if (_drag case final d?) _dragged(g, d),
      ],
    );
  }

  Widget _badge(BoardGeometry g, Square square, MoveClass cls) {
    final wide = g.square;
    final size = max(18.0, wide * 0.42);
    final at = g.rect(square).topRight - Offset(size * 0.72, size * 0.28);
    return Positioned(
      key: ValueKey('badge-${square.name}-${cls.name}'),
      left: at.dx,
      top: at.dy,
      width: size,
      height: size,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 420),
          curve: Curves.elasticOut,
          builder: (context, t, child) =>
              Transform.scale(scale: t.clamp(0, 1.3), child: child),
          child: MoveBadge(cls, size: size),
        ),
      ),
    );
  }

  void _pointerDown(BoardGeometry g, PointerDownEvent event) {
    MoveTalk.maybeOf(context)?.clear();
    if (_promotion != null) return;
    final local = event.localPosition;
    final square = g.squareAt(local);
    final selected = _selected;
    if (square == null) {
      setState(() => _selected = null);
      return;
    }
    // Tap-to-move: the second press lands on a legal target.
    if (selected != null &&
        (widget.legalMoves[selected]?.contains(square) ?? false)) {
      _attempt(selected, square);
      return;
    }
    if (widget.legalMoves.containsKey(square)) {
      if (selected != square) Sfx.instance.play('pick');
      setState(() {
        _selected = square;
        _press = _Press(
          square,
          local,
          wasSelected: selected == square,
          byTouch: event.kind == PointerDeviceKind.touch,
        );
      });
    } else {
      setState(() => _selected = null);
    }
  }

  void _pointerMove(BoardGeometry g, Offset local) {
    final press = _press;
    if (press == null) return;
    if (_drag == null && (local - press.start).distance < 6) return;
    final piece = widget.position.pieceAt(press.square);
    if (piece == null) return;
    setState(
      () => _drag = _Drag(
        press.square,
        piece,
        local,
        start: press.start,
        byTouch: press.byTouch,
      ),
    );
  }

  void _pointerUp(BoardGeometry g, Offset local) {
    final press = _press;
    final dragged = _drag != null;
    final target = dragged ? g.squareAt(local) : null;
    setState(() {
      _press = null;
      _drag = null;
    });
    if (press == null) return;
    if (target != null &&
        target != press.square &&
        (widget.legalMoves[press.square]?.contains(target) ?? false)) {
      _attempt(press.square, target, dropped: true);
    } else if (!dragged && press.wasSelected) {
      // A second click on the selected piece puts it back down.
      setState(() => _selected = null);
    }
  }

  // ---------------------------------------------------------------------------
  // Effects

  void _later(Duration delay, VoidCallback f) {
    Timer(delay, () {
      if (mounted) f();
    });
  }

  /// Fires an effect at the centre of [square].
  void _fxAt(
    Square square,
    void Function(FxScopeState s, Offset at, double sq) f,
  ) {
    final g = _geometry;
    if (g == null) return;
    context.fx(g.center(square), (s, at) => f(s, at, g.square));
  }

  void _moveFx(
    Square from,
    Square to,
    Piece piece,
    bool promoted, {
    required bool instant,
  }) {
    final mine = piece.color == widget.orientation;
    final color = mine ? Palette.gold : const Color(0xFFBFD4FF);
    if (!instant && !MediaQuery.of(context).disableAnimations) {
      final trail = _Trail(_nextTrail++, from, to, color);
      _trails.add(trail);
      _later(_slide + const Duration(milliseconds: 420), () {
        setState(() => _trails.remove(trail));
      });
    }
    _later(instant ? Duration.zero : _slide * 0.9, () {
      _fxAt(to, (s, at, sq) {
        s.fx
          ..shockwave(at, color, radius: sq * 0.75, life: 0.4, width: sq * 0.04)
          ..motes(
            at.translate(0, sq * 0.3),
            color.withValues(alpha: 0.7),
            count: 5,
            radius: sq * 0.3,
            size: sq * 0.18,
            rise: sq * 0.6,
            life: 0.8,
          );
        if (promoted) {
          s.fx
            ..flare(at, Palette.gold, size: sq * 3)
            ..stars(at, Palette.gold, count: 16, speed: sq * 4, size: sq * 0.4)
            ..shockwave(at, Palette.gold, radius: sq * 2.4, width: sq * 0.08);
        }
      });
    });
  }

  void _captureFx(Square square, Piece piece, {Square? from}) {
    final color = piece.color == Side.white
        ? const Color(0xFFF4F1EA)
        : const Color(0xFF3A3A40);
    _fxAt(square, (s, at, sq) {
      s.fx
        ..shatter(at, color, size: sq * 0.6, count: 10)
        ..sparks(
          at,
          Palette.gold,
          count: 18,
          speed: sq * 5,
          size: max(1.5, sq * 0.035),
          gravity: sq * 10,
          life: 0.6,
        )
        ..flare(at, const Color(0xFFFFE2A8), size: sq * 1.6, life: 0.35);
    });
  }

  void _checkFx(Square king) {
    _fxAt(king, (s, at, sq) {
      s.fx
        ..shockwave(
          at,
          const Color(0xFFFF5A3C),
          radius: sq * 2.2,
          width: sq * 0.07,
        )
        ..shockwave(
          at,
          const Color(0xFFFF8A5C),
          radius: sq * 1.4,
          width: sq * 0.05,
          delay: 0.12,
        )
        ..sparks(
          at,
          const Color(0xFFFF6A3C),
          count: 16,
          speed: sq * 4,
          size: max(1.5, sq * 0.03),
          gravity: sq * 6,
          life: 0.6,
        );
    });
  }

  void _verdictFx(Square square, MoveClass cls) {
    final color = cls.color;
    _fxAt(square, (s, at, sq) {
      final fx = s.fx;
      switch (cls) {
        case MoveClass.brilliant:
          fx
            ..flare(at, color, size: sq * 4.2, life: 0.9)
            ..stars(at, color, count: 22, speed: sq * 5, size: sq * 0.45)
            ..sparks(
              at,
              Colors.white,
              count: 30,
              speed: sq * 7,
              size: 2.5,
              gravity: sq * 4,
            )
            ..shockwave(at, color, radius: sq * 3.4, width: sq * 0.1)
            ..shockwave(
              at,
              Colors.white,
              radius: sq * 2.2,
              width: sq * 0.05,
              delay: 0.1,
            );
        case MoveClass.great:
          fx
            ..flare(at, color, size: sq * 3.2, life: 0.8)
            ..stars(at, color, count: 14, speed: sq * 4, size: sq * 0.4)
            ..shockwave(at, color, radius: sq * 2.6, width: sq * 0.08);
        case MoveClass.best:
          fx
            ..flare(at, color, size: sq * 2.2, life: 0.6)
            ..stars(at, Palette.gold, count: 8, speed: sq * 3, size: sq * 0.32)
            ..sparks(
              at,
              Palette.gold,
              count: 16,
              speed: sq * 4,
              size: 2,
              gravity: sq * 6,
              life: 0.7,
            );
        case MoveClass.excellent || MoveClass.good || MoveClass.book:
          fx.motes(
            at,
            color,
            count: 7,
            radius: sq * 0.35,
            size: sq * 0.22,
            rise: sq * 0.8,
          );
        case MoveClass.inaccuracy:
          fx
            ..smoke(
              at,
              size: sq * 0.7,
              count: 6,
              color: const Color(0xFF5A4A1E),
            )
            ..shockwave(at, color, radius: sq * 1.2, width: sq * 0.04);
        case MoveClass.mistake:
          fx
            ..smoke(at, size: sq * 0.9, count: 9)
            ..shockwave(at, color, radius: sq * 1.8, width: sq * 0.06);
        case MoveClass.miss || MoveClass.blunder:
          fx
            ..smoke(at, size: sq * 1.1, count: 14)
            ..sparks(
              at,
              color,
              count: 24,
              speed: sq * 5,
              size: 2.5,
              gravity: sq * 8,
              life: 0.8,
            )
            ..shockwave(at, color, radius: sq * 2.8, width: sq * 0.09)
            ..shockwave(
              at,
              color,
              radius: sq * 1.6,
              width: sq * 0.05,
              delay: 0.15,
            );
      }
    });
  }

  Widget _trail(BoardGeometry g, _Trail trail) {
    return Positioned.fill(
      key: ValueKey('trail-${trail.id}'),
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: _slide + const Duration(milliseconds: 400),
          builder: (context, t, _) => CustomPaint(
            painter: _TrailPainter(
              g.center(trail.from),
              g.center(trail.to),
              g.square,
              t,
              _slide.inMilliseconds / (_slide.inMilliseconds + 400),
              trail.color,
            ),
          ),
        ),
      ),
    );
  }

  Widget _piece(BoardGeometry g, _Sprite s, {bool fallen = false}) {
    final dragging = _drag?.from == s.square;
    return AnimatedPositioned.fromRect(
      key: ValueKey(s.id),
      rect: g.rect(s.square),
      duration: _instant.contains(s.id) ? Duration.zero : _slide,
      curve: Curves.easeOutCubic,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: dragging ? 0.3 : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedRotation(
            turns: fallen ? 0.25 : 0,
            alignment: const Alignment(0, 0.4),
            duration: fallen
                ? const Duration(milliseconds: 700)
                : Duration.zero,
            curve: Curves.bounceOut,
            child: _PieceImage(piece: s.piece, size: g.square),
          ),
        ),
      ),
    );
  }

  Widget _ghost(BoardGeometry g, _Sprite s) => Positioned.fromRect(
    key: ValueKey('ghost-${s.id}'),
    rect: g.rect(s.square),
    child: IgnorePointer(
      child: _PieceImage(piece: s.piece, size: g.square),
    ),
  );

  Widget _dragged(BoardGeometry g, _Drag d) {
    final size = g.square * 1.3;
    return Positioned(
      left: d.pointer.dx - size / 2,
      top: d.pointer.dy - size * (d.byTouch ? 0.85 : 0.6),
      width: size,
      height: size,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: size * 0.25,
                offset: Offset(0, size * 0.2),
              ),
              BoxShadow(
                color: Palette.gold.withValues(alpha: 0.35),
                blurRadius: size * 0.4,
              ),
            ],
          ),
          child: _PieceImage(piece: d.piece, size: size),
        ),
      ),
    );
  }

  Widget _promotionPicker(BoardGeometry g, Square to) {
    final color = widget.position.turn;
    final roles = [Role.queen, Role.knight, Role.rook, Role.bishop];
    final wide = max(g.square, 54.0);
    final topRect = Rect.fromCenter(
      center: g.center(to),
      width: wide,
      height: wide,
    );
    // The picker grows from the promotion square towards the centre.
    final downwards = topRect.top < g.size / 2;
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _promotion = null),
        child: ColoredBox(
          color: Colors.black.withValues(alpha: 0.55),
          child: Stack(
            children: [
              for (final (i, role) in roles.indexed)
                Positioned.fromRect(
                  rect: topRect.shift(
                    Offset(0, (downwards ? 1 : -1) * i * wide),
                  ),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 200 + i * 60),
                    curve: Curves.easeOutBack,
                    builder: (context, t, child) =>
                        Transform.scale(scale: t, child: child),
                    child: _PromotionChoice(
                      piece: Piece(color, role),
                      size: wide,
                      onTap: () => _promote(role),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromotionChoice extends StatefulWidget {
  const _PromotionChoice({
    required this.piece,
    required this.size,
    required this.onTap,
  });

  final Piece piece;
  final double size;
  final VoidCallback onTap;

  @override
  State<_PromotionChoice> createState() => _PromotionChoiceState();
}

class _PromotionChoiceState extends State<_PromotionChoice> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: EdgeInsets.all(widget.size * 0.04),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: _hover
                  ? [const Color(0xFF5A4A2C), Palette.lacquer]
                  : [Palette.smoke, Palette.ebony],
            ),
            border: Border.all(color: Palette.gold, width: _hover ? 2 : 1),
            boxShadow: [
              BoxShadow(color: Palette.goldGlow, blurRadius: _hover ? 18 : 8),
            ],
          ),
          child: _PieceImage(
            piece: widget.piece,
            size: widget.size,
          ),
        ),
      ),
    );
  }
}

/// A board to look at, with nothing on it but the pieces.
class StillBoard extends StatelessWidget {
  const StillBoard({
    super.key,
    required this.position,
    required this.orientation,
  });

  final BoardState position;
  final Side orientation;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final g = BoardGeometry(c.biggest.shortestSide, orientation);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Image.asset(
              _boardAsset,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
            ),
          ),
          for (final MapEntry(key: square, value: piece)
              in position.pieces.entries)
            Positioned.fromRect(
              rect: g.rect(square),
              child: _PieceImage(piece: piece, size: g.square),
            ),
          Positioned.fill(
            child: CustomPaint(painter: _CoordinatesPainter(g)),
          ),
        ],
      );
    },
  );
}

/// A piece; its picture brings a small shadow of its own.
class _PieceImage extends StatelessWidget {
  const _PieceImage({required this.piece, required this.size});

  final Piece piece;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    pieceAsset(piece.color, piece.role),
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
  );
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.from, this.to, this.square, this.progress, this.color);

  final Color color;
  final Offset from;
  final Offset to;
  final double square;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final way = to - from;
    if (way.distance == 0) return;
    canvas
      ..translate(from.dx, from.dy)
      ..rotate(way.direction)
      ..scale(square);
    paintArrow(canvas, way.distance / square, color, grown: progress);
  }

  @override
  bool shouldRepaint(_ArrowPainter old) =>
      old.color != color ||
      old.from != from ||
      old.to != to ||
      old.progress != progress ||
      old.square != square;
}

/// A [Mark] on its square.
class _FlatMark extends StatefulWidget {
  const _FlatMark(this.mark);
  final Mark mark;

  @override
  State<_FlatMark> createState() => _FlatMarkState();
}

class _FlatMarkState extends State<_FlatMark>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.mark == Mark.idea ? 650 : 180),
  );

  @override
  void initState() {
    super.initState();
    if (widget.mark == Mark.idea) {
      _motion.repeat(reverse: true);
    } else {
      _motion.forward();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: switch (widget.mark) {
      Mark.free ||
      Mark.capture => _motion.drive(CurveTween(curve: Curves.easeOutBack)),
      Mark.idea => _motion.drive(Tween(begin: 0.9, end: 1)),
      _ => kAlwaysCompleteAnimation,
    },
    child: CustomPaint(
      painter: _MarkPainter(widget.mark),
      size: Size.infinite,
    ),
  );
}

/// A star that lies on a square, waiting for a piece.
class _StarToCollect extends StatelessWidget {
  const _StarToCollect({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Center(
    child: PopIn(
      from: 0.2,
      child: Breathing(
        builder: (context, t, child) => Transform.scale(
          scale: 0.94 + 0.1 * t,
          child: Transform.rotate(angle: 0.1 * (t - 0.5), child: child),
        ),
        child: Star(size: size),
      ),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.mark);
  final Mark mark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width);
    paintMark(canvas, mark);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.mark != mark;
}

/// Files and ranks, inlaid in the frame.
class _CoordinatesPainter extends CustomPainter {
  _CoordinatesPainter(this.geometry);
  final BoardGeometry geometry;

  @override
  void paint(Canvas canvas, Size size) {
    final g = geometry;
    // How far the middle of the frame is from that of the outer squares.
    final out = 0.5 + 0.5 * _frame * 0.94;
    for (var i = 0; i < 8; i++) {
      _write(
        canvas,
        g,
        g.squareOfGrid(i, 7).fileName,
        i.toDouble(),
        7 + out,
      );
      _write(canvas, g, g.squareOfGrid(0, i).rankName, -out, i.toDouble());
    }
  }

  /// The frame of the board, in squares.
  static const _frame = BoardGeometry.edge * 8 / (1 - 2 * BoardGeometry.edge);

  void _write(
    Canvas canvas,
    BoardGeometry g,
    String text,
    double column,
    double row,
  ) {
    const size = 100.0;
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: text,
        style:
            Typo.body(
              size,
              weight: FontWeight.w700,
              color: const Color(0xFFF3D795),
            ).copyWith(
              height: 1,
              shadows: const [
                Shadow(
                  color: Color(0xCC1A0D06),
                  offset: Offset(0, 5),
                  blurRadius: 10,
                ),
              ],
            ),
      ),
    )..layout();
    // Letters keep a readable size on phones.
    final scale = max(0.30, 9.5 / g.square) / size;
    canvas
      ..save()
      ..transform(Float64List.fromList(g.lay(column, row).storage))
      ..scale(scale);
    final at = -painter.size.center(Offset.zero);
    painter.paint(canvas, at);
    canvas.restore();
    painter.dispose();
  }

  @override
  bool shouldRepaint(_CoordinatesPainter old) =>
      old.geometry.size != geometry.size ||
      old.geometry.orientation != geometry.orientation;
}

class _Sprite {
  _Sprite(this.id, this.piece, this.square);

  final int id;
  final Piece piece;
  final Square square;
}

class _Press {
  _Press(
    this.square,
    this.start, {
    required this.wasSelected,
    required this.byTouch,
  });

  final Square square;
  final Offset start;
  final bool wasSelected;
  final bool byTouch;
}

class _Drag {
  _Drag(
    this.from,
    this.piece,
    this.pointer, {
    required this.start,
    required this.byTouch,
  });

  final Square from;
  final Piece piece;
  final Offset pointer;
  final Offset start;
  final bool byTouch;
}

class _Trail {
  _Trail(this.id, this.from, this.to, this.color);

  final int id;
  final Square from;
  final Square to;
  final Color color;
}

/// A comet tail that follows a sliding piece and then fades.
class _TrailPainter extends CustomPainter {
  _TrailPainter(
    this.from,
    this.to,
    this.square,
    this.t,
    this.slideFraction,
    this.color,
  );

  final Offset from;
  final Offset to;
  final double square;

  /// 0..1 over the slide and the fade after it.
  final double t;

  /// The part of [t] spent sliding.
  final double slideFraction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final slide = Curves.easeOutCubic.transform(
      (t / slideFraction).clamp(0.0, 1.0),
    );
    final fade = t <= slideFraction
        ? 1.0
        : 1 - (t - slideFraction) / (1 - slideFraction);
    final head = Offset.lerp(from, to, slide)!;
    // The tail lags behind the head.
    final tailT = Curves.easeOutCubic.transform(
      ((t - 0.12) / slideFraction).clamp(0.0, 1.0),
    );
    final tail = Offset.lerp(from, to, tailT * 0.95)!;
    if ((head - tail).distance < 1) return;
    final shader = ui.Gradient.linear(tail, head, [
      color.withValues(alpha: 0),
      color.withValues(alpha: 0.85 * fade),
    ]);
    final width = square * 0.34;
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..shader = shader
        ..strokeWidth = width * 1.8
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, square * 0.18)
        ..blendMode = BlendMode.plus,
    );
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..shader = ui.Gradient.linear(tail, head, [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: 0.7 * fade),
        ])
        ..strokeWidth = width * 0.35
        ..strokeCap = StrokeCap.round
        ..blendMode = BlendMode.plus,
    );
  }

  @override
  bool shouldRepaint(_TrailPainter old) => old.t != t;
}
