import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';

import 'art.dart';
import '../theme.dart';
import 'lettering.dart';

/// Whether the player asked their device for less movement.
bool calm(BuildContext context) => MediaQuery.disableAnimationsOf(context);

/// Overshoots and settles like something hung on a spring.
class SpringCurve extends Curve {
  const SpringCurve({this.bounce = 1.6});

  /// The number of swings before it rests.
  final double bounce;

  @override
  double transformInternal(double t) =>
      1 - math.exp(-6.5 * t) * math.cos(bounce * math.pi * t);
}

/// Pops its child in once, after [delay].
class PopIn extends StatefulWidget {
  const PopIn({
    super.key,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 650),
    this.from = 0.3,
    this.onStart,
    required this.child,
  });

  final Duration delay;
  final Duration duration;

  /// The size it starts at. Above 1 it slams down instead of growing.
  final double from;
  final VoidCallback? onStart;
  final Widget child;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final _total = widget.delay + widget.duration;
  late final _start = widget.delay.inMicroseconds / _total.inMicroseconds;
  late final _controller = AnimationController(vsync: this, duration: _total);
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_watch)
      ..forward();
  }

  void _watch() {
    if (_started || _controller.value < _start) return;
    _started = true;
    widget.onStart?.call();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final t = ((_controller.value - _start) / (1 - _start)).clamp(0.0, 1.0);
      final spring = const SpringCurve(bounce: 2).transform(t);
      return Opacity(
        opacity: (t * 6).clamp(0, 1),
        child: Transform.scale(
          scale: calm(context) ? 1 : widget.from + (1 - widget.from) * spring,
          child: child,
        ),
      );
    },
  );
}

/// Gives its child a quick swell each time [trigger] changes.
class Bump extends StatefulWidget {
  const Bump({
    super.key,
    required this.trigger,
    this.amount = 0.28,
    required this.child,
  });

  final Object? trigger;
  final double amount;
  final Widget child;

  @override
  State<Bump> createState() => _BumpState();
}

class _BumpState extends State<Bump> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: 1,
  );

  @override
  void didUpdateWidget(Bump old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final t = _controller.value;
      final swell = math.sin(math.pi * math.sqrt(t)) * (1 - t * 0.4);
      return Transform.scale(
        scale: calm(context) ? 1 : 1 + widget.amount * swell,
        child: child,
      );
    },
  );
}

/// Repeats [builder] with a value that swings between 0 and 1.
class Breathing extends StatefulWidget {
  const Breathing({
    super.key,
    this.period = const Duration(milliseconds: 1600),
    this.active = true,
    required this.builder,
    this.child,
  });

  final Duration period;
  final bool active;
  final ValueWidgetBuilder<double> builder;
  final Widget? child;

  @override
  State<Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<Breathing>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  void _sync() {
    if (widget.active && !calm(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Breathing old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) => widget.builder(
      context,
      0.5 - 0.5 * math.cos(_controller.value * 2 * math.pi),
      child,
    ),
  );
}

/// A number that runs to its new value instead of jumping there.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    this.from,
    this.duration = const Duration(milliseconds: 700),
    required this.builder,
  });

  final int value;

  /// Where to start the first time; by default it starts at [value].
  final int? from;
  final Duration duration;
  final Widget Function(BuildContext context, String text) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: from?.toDouble(), end: value.toDouble()),
    duration: calm(context) ? Duration.zero : duration,
    curve: Curves.easeOutCubic,
    builder: (context, shown, _) => builder(context, '${shown.round()}'),
  );
}

/// Slowly turning golden light behind a prize.
class Rays extends StatefulWidget {
  const Rays({
    super.key,
    required this.size,
    this.color = Palette.gold,
    this.clock,
  });

  /// The diameter in design points.
  final double size;
  final Color color;

  /// The time in seconds, if someone else decides how it passes.
  final ValueListenable<double>? clock;

  @override
  State<Rays> createState() => _RaysState();
}

class _RaysState extends State<Rays> with SingleTickerProviderStateMixin {
  static const _round = 24;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: _round),
  );

  void _follow() => _controller.value = widget.clock!.value / _round % 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.clock case final clock?) {
      clock
        ..removeListener(_follow)
        ..addListener(_follow);
      return;
    }
    calm(context) ? _controller.stop() : _controller.repeat();
  }

  @override
  void dispose() {
    widget.clock?.removeListener(_follow);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RotationTransition(
      turns: _controller,
      child: ArtImage(
        'ui/beam_rays',
        width: widget.size,
        color: widget.color,
        blend: BlendMode.modulate,
      ),
    ),
  );
}

/// Runs an animation from 0 to 1 every few seconds, to send light across
/// something shiny.
class Sweeping extends StatefulWidget {
  const Sweeping({
    super.key,
    this.every = const Duration(milliseconds: 4000),
    this.duration = const Duration(milliseconds: 950),
    required this.builder,
  });

  final Duration every;
  final Duration duration;
  final Widget Function(BuildContext context, Animation<double> sweep) builder;

  @override
  State<Sweeping> createState() => _SweepingState();
}

class _SweepingState extends State<Sweeping>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (calm(context)) return;
    _timer = Timer.periodic(
      widget.every,
      (_) => _controller.forward(from: 0),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}

/// Little stars that twinkle around their child, inside its bounds and a bit
/// beyond.
class Sparkles extends StatefulWidget {
  const Sparkles({
    super.key,
    this.count = 5,
    this.size = 11,
    this.color = Palette.goldLight,
    this.child,
  });

  final int count;

  /// The reach of the biggest one from tip to tip, in design points.
  final double size;
  final Color color;
  final Widget? child;

  @override
  State<Sparkles> createState() => _SparklesState();
}

class _SparklesState extends State<Sparkles>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    calm(context) ? _controller.stop() : _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: SparklePainter(
      time: _controller,
      count: widget.count,
      size: widget.size * UiScale.of(context),
      color: widget.color,
    ),
    child: widget.child,
  );
}

/// Draws the stars of [Sparkles]. [time] runs from 0 to 1 in twelve seconds.
class SparklePainter extends CustomPainter {
  SparklePainter({
    required this.time,
    required this.count,
    required this.size,
    required this.color,
    this.drift = 0,
  }) : super(repaint: time);

  final Animation<double> time;
  final int count;
  final double size;
  final Color color;

  /// How far a star rises during its life, relative to the height of the area.
  final double drift;

  /// The outline of a star with a reach of 1.
  static final _star = () {
    final path = Path()..moveTo(0, -1);
    for (final tip in const [Offset(1, 0), Offset(0, 1), Offset(-1, 0)]) {
      path.quadraticBezierTo(0, 0, tip.dx, tip.dy);
    }
    return path
      ..quadraticBezierTo(0, 0, 0, -1)
      ..close();
  }();

  /// One star with [reach] and a soft glow, turned by [angle].
  static void star(
    Canvas canvas,
    Offset center,
    double reach,
    Color color, [
    double angle = 0,
  ]) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..drawCircle(
        Offset.zero,
        reach * 1.1,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  color.withValues(alpha: 0.5 * color.a),
                  color.withValues(alpha: 0),
                ],
              ).createShader(
                Rect.fromCircle(center: Offset.zero, radius: reach * 1.1),
              ),
      )
      ..rotate(angle)
      ..scale(reach)
      ..drawPath(_star, Paint()..color = color)
      ..restore();
  }

  /// The same pseudo-random number between 0 and 1 for the same [seed].
  static double _noise(int seed) {
    final x = math.sin(seed * 127.1 + 11.7) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size area) {
    for (var i = 0; i < count; i++) {
      // Every star lives about two seconds, then appears somewhere else.
      final lives = 5 + (i % 3);
      final age = time.value * lives + _noise(i);
      final life = age.floor() % lives;
      final t = age - age.floorToDouble();
      final light = math.sin(t * math.pi);
      final seed = i * 31 + life * 7;
      final reach = size / 2 * (0.45 + 0.55 * _noise(seed + 2)) * light;
      star(
        canvas,
        Offset(
          area.width * (_noise(seed) * 1.1 - 0.05),
          area.height * (_noise(seed + 1) * 1.1 - 0.05 - drift * t),
        ),
        reach,
        color.withValues(alpha: light.clamp(0, 1)),
        0.5 * t,
      );
    }
  }

  @override
  bool shouldRepaint(SparklePainter old) =>
      old.count != count || old.size != size || old.color != color;
}
