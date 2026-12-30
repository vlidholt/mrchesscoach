import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'art.dart';
import 'logo_reveal.dart';
import 'motion.dart';

/// Leaves room for the logo of the game, which the [LogoStage] around it draws
/// there. With [puzzles], it has PUZZLES under it, laid from pieces of a jigsaw.
class LogoSlot extends StatefulWidget {
  const LogoSlot({super.key, required this.width, this.puzzles = false});

  final double width;
  final bool puzzles;

  // The picture of `art/logo/puzzles.py`, a little under the logo.
  static const _tag = 1370 / 1448, _tagShape = 302 / 1370, _under = 70 / 1448;

  static double get _logo => LogoReveal.ready ? LogoReveal.shape : 0.75;

  /// Height over width with PUZZLES.
  static double get puzzlesShape => _logo - _under + _tag * _tagShape;

  @override
  State<LogoSlot> createState() => _LogoSlotState();
}

class _LogoSlotState extends State<LogoSlot> {
  late final _LogoStageState _stage;

  @override
  void initState() {
    super.initState();
    _stage = context.findAncestorStateOfType<_LogoStageState>()!;
    _stage._enter(this);
  }

  // Not in dispose, which comes after the painting of the frame.
  @override
  void deactivate() {
    _stage._leave(this);
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _stage._look.slot ??= this;
  }

  @override
  Widget build(BuildContext context) {
    // The page was laid out anew, so it may be elsewhere.
    _stage._look.moved();
    final w = widget.width;
    return Semantics(
      label: 'Mr. Chess Coach${widget.puzzles ? ' Puzzles' : ''}',
      image: true,
      child: SizedBox(
        width: w,
        height: w * (widget.puzzles ? LogoSlot.puzzlesShape : LogoSlot._logo),
      ),
    );
  }
}

/// Draws the one logo that all pages in [child] share, on top of them. When
/// another page with a [LogoSlot] comes, it glides over to its new place.
class LogoStage extends StatefulWidget {
  const LogoStage({super.key, required this.shows, required this.child});

  /// Whether the page that is there, or coming, has a logo.
  final bool shows;
  final Widget child;

  @override
  State<LogoStage> createState() => _LogoStageState();
}

class _LogoStageState extends State<LogoStage> with TickerProviderStateMixin {
  late final _clock = LogoClock(this);
  final _shader = LogoReveal.shader();
  final _look = _Look();

  /// From the last place to the one of the slot.
  late final _glide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  );

  /// Comes with the first page, and goes for pages without a logo.
  late final _there = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
    reverseDuration: const Duration(milliseconds: 180),
  );

  void _enter(_LogoSlotState slot) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_there.value > 0 && _look.at != null && !still) {
      _look
        ..from = _look.at
        ..tagFrom = _look.tag;
      _glide.forward(from: 0);
    } else {
      _look.from = null;
      _glide.value = 1;
    }
    _look.slot = slot;
    if (still) {
      _there.value = 1;
    } else {
      _there.forward();
    }
  }

  /// The logo stays where it is until another one enters.
  void _leave(_LogoSlotState slot) {
    if (_look.slot == slot) _look.slot = null;
  }

  @override
  void didUpdateWidget(LogoStage old) {
    super.didUpdateWidget(old);
    if (!widget.shows && old.shows) _there.reverse();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _clock.calm = calm(context);
  }

  @override
  void dispose() {
    _clock.dispose();
    _glide.dispose();
    _there.dispose();
    _look.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    clipBehavior: Clip.none,
    children: [
      widget.child,
      IgnorePointer(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _StagePainter(
                stage: () => context.findRenderObject() as RenderBox?,
                shader: _shader,
                clock: _clock,
                look: _look,
                glide: _glide,
                there: _there,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Where the logo is, and where it comes from.
class _Look extends ChangeNotifier {
  _LogoSlotState? slot;

  /// Where it was drawn last, and how much of PUZZLES was there.
  Rect? at;
  double tag = 0;

  /// Where the stage was on the screen then.
  Offset origin = Offset.zero;

  Rect? from;
  double tagFrom = 0;

  void moved() => notifyListeners();
}

class _StagePainter extends CustomPainter {
  _StagePainter({
    required this.stage,
    required this.shader,
    required this.clock,
    required this.look,
    required this.glide,
    required this.there,
  }) : super(
         repaint: Listenable.merge([clock, look, glide, there, Art.arrivals]),
       );

  final RenderBox? Function() stage;
  final ui.FragmentShader? shader;
  final LogoClock clock;
  final _Look look;
  final Animation<double> glide, there;

  @override
  void paint(Canvas canvas, Size size) {
    final shader = this.shader;
    if (shader == null) return;
    final leaving = there.status == AnimationStatus.reverse;
    final stage = this.stage();
    final origin = stage?.localToGlobal(Offset.zero) ?? Offset.zero;
    if (leaving) {
      // The next page may have a bar above it. The logo does not move for that.
      look.at = look.at?.shift(look.origin - origin);
    } else if (look.slot case final slot? when slot.mounted) {
      // The page is laid out by now, so this is where the slot is in this frame.
      final box = slot.context.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final width = slot.widget.width;
        final target =
            box.localToGlobal(Offset.zero, ancestor: stage) &
            Size(width, width * LogoSlot._logo);
        final t = Curves.easeInOutCubic.transform(glide.value);
        final tag = slot.widget.puzzles ? 1.0 : 0.0;
        look
          ..at = Rect.lerp(look.from ?? target, target, t)
          ..tag = look.from == null
              ? tag
              : look.tagFrom + (tag - look.tagFrom) * t;
      }
    }
    look.origin = origin;
    final at = look.at;
    if (at == null || there.value == 0) return;
    final opacity = leaving ? there.value : min(1.0, there.value * 6);
    // It springs up when it comes, and just fades when it goes.
    final scale = leaving
        ? 1.0
        : 0.8 + 0.2 * const SpringCurve(bounce: 2).transform(there.value);
    canvas
      ..save()
      ..translate(at.center.dx, at.center.dy)
      ..scale(scale)
      ..translate(-at.center.dx, -at.center.dy);
    LogoReveal.paint(
      canvas,
      at,
      clock.value,
      shader: shader,
      opacity: opacity,
      wanders: true,
    );
    final picture = look.tag > 0 ? Art.image('ui/puzzles_tag') : null;
    if (picture != null) {
      final w = at.width * LogoSlot._tag;
      canvas.drawImageRect(
        picture,
        Offset.zero & Size(picture.width.toDouble(), picture.height.toDouble()),
        Rect.fromLTWH(
          at.center.dx - w / 2,
          at.bottom - at.width * LogoSlot._under,
          w,
          w * LogoSlot._tagShape,
        ),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, opacity * look.tag),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StagePainter old) => true;
}
