import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'art.dart';
import 'motion.dart';
import '../theme.dart';

/// Draws the logo out of light: a golden and a pale blue trail race around its
/// outline from the lower left, shed sparkles, and the picture fills in behind
/// them. Where they meet, light bursts over the letters. A second pair of
/// trails can take the logo away again, blowing it off as glittering dust.
///
/// The picture is a function of time alone, so the loading screen and the
/// finale of a level can both use it. `art/logo/logo_trace.py` makes the paths.
abstract final class LogoReveal {
  /// When the trails meet.
  static const meets = 0.78;

  /// When the letters stand clear and only the shine keeps moving.
  static const settles = 1.25;

  static const _assets = ['ui/logo', 'ui/logo_trace', 'fx/glow', 'fx/spark'];

  static ui.FragmentProgram? _program;

  /// Every logo paints with one of its own. The values in a shader may be read
  /// long after the painting, so that two logos in one frame, as when pages
  /// change, would both come out in the size of the last.
  static ui.FragmentShader? shader() => _program?.fragmentShader();
  static late final List<List<Offset>> _trails;
  static late final List<_Spark> _sparks;

  /// Glitter that the wandering light sheds, born within one of its rounds.
  static late final List<_Spark> _dust;

  /// What the logo turns into when it leaves.
  static late final List<_Spark> _blown;

  /// How long the trails that take the logo away need, and until the last of
  /// the dust is gone.
  static const sweeps = 0.62, vanishes = 1.5;

  /// How long the wandering light takes for its way, and until it sets out
  /// again: only once in a while, as the logo is seen often.
  static const _walk = 2.6, _round = 20.0;

  /// How long after the logo is complete the light first sets out.
  static const _calm = 4.0;

  /// Whether nothing moves at [time], between two rounds of the light.
  static bool rests(double time) {
    final rested = time - settles - _calm;
    return rested < 0 ? rested > -_calm + 0.8 : rested % _round > _walk + 1.6;
  }

  static bool get ready => _program != null;

  static Future<void> load() async {
    if (_program != null) return;
    final (program, json, _) = await (
      ui.FragmentProgram.fromAsset('shaders/logo_reveal.frag'),
      rootBundle.loadString('assets/images/ui/logo_trace.json'),
      Art.loadFirst(_assets),
    ).wait;
    _trails = [
      for (final trail in (jsonDecode(json) as Map)['trails'] as List)
        [
          for (final point in trail as List)
            Offset(
              ((point as List)[0] as num).toDouble(),
              (point[1] as num).toDouble(),
            ),
        ],
    ];
    _sparks = _scatter();
    _dust = _shed();
    _blown = _blow();
    _program = program;
  }

  /// Height over width.
  static double get shape {
    final logo = Art.image('ui/logo')!;
    return logo.height / logo.width;
  }

  /// How far along the outline the trails are; runs on after they have met.
  static double _progress(double time, {double over = meets}) => time < over
      ? Curves.easeInOutSine.transform(math.max(0, time / over))
      : 1 + (time - over) * 3;

  static Offset _point(int trail, double t) {
    final points = _trails[trail];
    final at = t.clamp(0.0, 1.0) * (points.length - 1);
    final i = math.min(at.floor(), points.length - 2);
    return Offset.lerp(points[i], points[i + 1], at - i)!;
  }

  /// Where the trails meet, in [logo].
  static Offset meeting(Rect logo) {
    final end = _point(0, 1);
    return logo.topLeft + Offset(end.dx * logo.width, end.dy * logo.height);
  }

  static List<_Spark> _scatter() {
    final random = math.Random(4);
    double within(double low, double high) =>
        low + random.nextDouble() * (high - low);
    return [
      for (var i = 0; i < 150; i++)
        () {
          final trail = i % 2, along = random.nextDouble();
          final angle = within(0, math.pi * 2);
          return _Spark(
            // The moment the trail comes by.
            born: meets * math.acos(1 - 2 * along) / math.pi,
            from: _point(trail, along),
            drift: Offset(math.cos(angle), math.sin(angle)) * within(0.01, 0.1),
            size: within(0.02, 0.075),
            life: within(0.3, 0.95),
            spin: within(-3, 3),
            color: i % 5 == 0
                ? Palette.goldLight
                : trail == 0
                ? Palette.goldLight
                : Palette.moon,
          );
        }(),
      for (var i = 0; i < 44; i++)
        () {
          final angle = within(0, math.pi * 2);
          return _Spark(
            born: meets,
            from: _point(0, 1),
            drift:
                Offset(math.cos(angle), math.sin(angle)) * within(0.08, 0.42),
            size: within(0.03, 0.1),
            life: within(0.4, 1.1),
            spin: within(-4, 4),
            color: const [
              Palette.goldLight,
              Palette.moon,
              Palette.goldLight,
              Palette.ivory,
            ][i % 4],
          );
        }(),
    ];
  }

  static List<_Spark> _shed() {
    final random = math.Random(11);
    double within(double low, double high) =>
        low + random.nextDouble() * (high - low);
    return [
      for (var i = 0; i < 46; i++)
        () {
          final trail = i % 2, along = random.nextDouble();
          return _Spark(
            born: _walk * math.acos(1 - 2 * along) / math.pi,
            from: _point(trail, along),
            drift: Offset(within(-0.03, 0.03), within(-0.015, 0.03)),
            size: within(0.012, 0.038),
            life: within(0.7, 1.5),
            spin: within(-2, 2),
            color: trail == 0 ? Palette.goldLight : Palette.moon,
          );
        }(),
    ];
  }

  static List<_Spark> _blow() {
    final random = math.Random(23);
    double within(double low, double high) =>
        low + random.nextDouble() * (high - low);
    return [
      for (var i = 0; i < 230; i++)
        () {
          final along = random.nextDouble();
          // Anywhere between the two trails, not only on the outline.
          final across = random.nextDouble();
          return _Spark(
            born:
                sweeps * math.acos(1 - 2 * along) / math.pi + within(0.0, 0.12),
            from: Offset.lerp(_point(0, along), _point(1, along), across)!,
            drift: Offset(within(0.05, 0.36), within(-0.30, 0.05)),
            size: i % 9 == 0 ? within(0.07, 0.12) : within(0.018, 0.062),
            life: within(0.35, 0.9),
            spin: within(-4, 4),
            color: i % 5 == 0
                ? Palette.goldLight
                : i % 7 == 0
                ? Palette.ivory
                : across < 0.5
                ? Palette.goldLight
                : Palette.moon,
          );
        }(),
    ];
  }

  /// Draws the logo into [logo], [time] seconds after it began to appear. With
  /// [wanders], a faint light keeps tracing the letters afterwards. [leaving]
  /// is how many seconds ago it began to leave.
  static void paint(
    Canvas canvas,
    Rect logo,
    double time, {
    required ui.FragmentShader shader,
    double opacity = 1,
    bool wanders = false,
    double? leaving,
  }) {
    if (opacity <= 0) return;
    final since = time - meets;
    // Light runs over the letters soon after, and then every few seconds.
    final shine = since < 0.25 || (wanders && since > 1.2)
        ? 0.0
        : (since - 0.25) % 3.4 / 0.75;
    final rested = time - settles - _calm;
    final walked = !wanders || rested < 0 ? -1.0 : rested % _round;
    final wander = walked < 0
        ? -1.0
        : walked < _walk
        ? Curves.easeInOutSine.transform(walked / _walk)
        : 1 + (walked - _walk) * 0.8;
    shader
      ..setFloat(0, logo.width)
      ..setFloat(1, logo.height)
      ..setFloat(2, _progress(time))
      ..setFloat(3, opacity)
      ..setFloat(4, math.min(1, shine))
      ..setFloat(5, since < 0 ? 0 : math.exp(-since * 6))
      ..setFloat(6, wander)
      ..setFloat(7, leaving == null ? -1 : _progress(leaving, over: sweeps))
      ..setImageSampler(0, Art.image('ui/logo')!)
      ..setImageSampler(1, Art.image('ui/logo_trace')!);
    canvas
      ..save()
      ..translate(logo.left, logo.top)
      ..drawRect(Offset.zero & logo.size, Paint()..shader = shader);
    _paintTrails(canvas, logo, time, opacity);
    if (walked >= 0) _paintWander(canvas, logo, walked, wander, opacity);
    if (leaving != null) _paintLeaving(canvas, logo, leaving, opacity);
    canvas.restore();
  }

  static void _paintWander(
    Canvas canvas,
    Rect logo,
    double walked,
    double wander,
    double opacity,
  ) {
    final glow = _Sprites(Art.image('fx/glow')!);
    final stars = _Sprites(Art.image('fx/spark')!);
    Offset place(Offset p) => Offset(p.dx * logo.width, p.dy * logo.height);
    final fade =
        (walked / 0.3).clamp(0.0, 1.0) *
        ((_walk + 0.15 - walked) / 0.3).clamp(0.0, 1.0) *
        opacity;
    if (fade > 0) {
      for (final (trail, color) in const [
        (0, Palette.goldLight),
        (1, Palette.moon),
      ]) {
        final at = place(_point(trail, wander));
        glow
          ..add(at, logo.width * 0.10, color.withValues(alpha: 0.55 * fade))
          ..add(
            at,
            logo.width * 0.035,
            Palette.ivory.withValues(alpha: 0.9 * fade),
          );
        stars.add(
          at,
          logo.width * 0.085,
          Palette.ivory.withValues(alpha: 0.6 * fade),
          turn: walked * 1.5,
        );
      }
    }
    for (final spark in _dust) {
      // The last of them fall while the next round begins.
      final t = (walked - spark.born) % _round / spark.life;
      if (t >= 1 || (walked < spark.born && walked + _round < spark.born)) {
        continue;
      }
      final fall = 0.10 * t * t * spark.life;
      stars.add(
        place(spark.from + spark.drift * t + Offset(0, fall)),
        logo.width * spark.size * math.min(1, t * 6) * (1 - t * 0.5),
        spark.color.withValues(alpha: 0.9 * (1 - t) * opacity),
        turn: spark.spin * t,
      );
    }
    glow.draw(canvas);
    stars.draw(canvas);
  }

  static void _paintTrails(
    Canvas canvas,
    Rect logo,
    double time,
    double opacity,
  ) {
    final since = time - meets;
    final glow = _Sprites(Art.image('fx/glow')!);
    final stars = _Sprites(Art.image('fx/spark')!);
    Offset place(Offset p) => Offset(p.dx * logo.width, p.dy * logo.height);

    _addHeads(glow, stars, logo, time, meets, opacity);
    if (since > 0 && since < 0.5) {
      final t = since / 0.5;
      final at = place(_point(0, 1));
      final light = (1 - t) * (1 - t) * opacity;
      glow.add(
        at,
        logo.width * (0.4 + 0.9 * t),
        Palette.goldLight.withValues(alpha: 0.8 * light),
      );
      stars.add(
        at,
        logo.width * (0.35 + 0.6 * math.sqrt(t)),
        Palette.ivory.withValues(alpha: light),
        turn: 0.3 + t * 0.5,
      );
    }
    _addSparks(stars, _sparks, logo, time, opacity, falls: 0.07);
    glow.draw(canvas);
    stars.draw(canvas);
  }

  static void _paintLeaving(
    Canvas canvas,
    Rect logo,
    double leaving,
    double opacity,
  ) {
    final glow = _Sprites(Art.image('fx/glow')!);
    final stars = _Sprites(Art.image('fx/spark')!);
    _addHeads(glow, stars, logo, leaving, sweeps, opacity);
    _addSparks(stars, _blown, logo, leaving, opacity, falls: 0);
    glow.draw(canvas);
    stars.draw(canvas);
  }

  /// The two lights that race along the outline, and their tails.
  static void _addHeads(
    _Sprites glow,
    _Sprites stars,
    Rect logo,
    double time,
    double over,
    double opacity,
  ) {
    final since = time - over;
    if (since >= 0.12) return;
    Offset place(Offset p) => Offset(p.dx * logo.width, p.dy * logo.height);
    final head = _progress(math.min(time, over), over: over);
    final fade = since < 0 ? 1.0 : 1 - since / 0.12;
    for (final (trail, color) in const [
      (0, Palette.goldLight),
      (1, Palette.moon),
    ]) {
      const tail = 22;
      for (var i = tail; i >= 0; i--) {
        final t = head - i * 0.0075;
        if (t < 0) continue;
        final near = 1 - i / tail;
        glow.add(
          place(_point(trail, t)),
          logo.width * (0.02 + 0.10 * near * near),
          color.withValues(alpha: (0.15 + 0.6 * near) * fade * opacity),
        );
      }
      final at = place(_point(trail, head));
      glow.add(
        at,
        logo.width * 0.085,
        Palette.ivory.withValues(alpha: fade * opacity),
      );
      stars.add(
        at,
        logo.width * 0.24,
        Palette.ivory.withValues(alpha: 0.9 * fade * opacity),
        turn: time * 5,
      );
    }
  }

  static void _addSparks(
    _Sprites stars,
    List<_Spark> sparks,
    Rect logo,
    double time,
    double opacity, {
    required double falls,
  }) {
    for (final spark in sparks) {
      final t = (time - spark.born) / spark.life;
      if (t <= 0 || t >= 1) continue;
      final out = 1 - math.pow(1 - t, 3).toDouble();
      final fall = falls * t * t * spark.life;
      final at = spark.from + spark.drift * out + Offset(0, fall);
      stars.add(
        Offset(at.dx * logo.width, at.dy * logo.height),
        logo.width * spark.size * (1 - t * 0.7) * math.min(1, t * 8),
        spark.color.withValues(alpha: (1 - t * t) * opacity),
        turn: spark.spin * t,
      );
    }
  }
}

class _Spark {
  const _Spark({
    required this.born,
    required this.from,
    required this.drift,
    required this.size,
    required this.life,
    required this.spin,
    required this.color,
  });

  final double born;

  /// Lengths are fractions of the logo.
  final Offset from, drift;
  final double size, life, spin;
  final Color color;
}

/// Many copies of one light sprite, drawn in a single call.
class _Sprites {
  _Sprites(this.image);

  final ui.Image image;
  final _places = <double>[];
  final _colors = <int>[];

  void add(Offset at, double size, Color color, {double turn = 0}) {
    final scale = size / image.width;
    final c = math.cos(turn) * scale, s = math.sin(turn) * scale;
    final x = image.width / 2, y = image.height / 2;
    _places.addAll([c, s, at.dx - c * x + s * y, at.dy - s * x - c * y]);
    _colors.add(color.toARGB32());
  }

  void draw(Canvas canvas) {
    if (_colors.isEmpty) return;
    final sources = Float32List(_colors.length * 4);
    for (var i = 0; i < _colors.length; i++) {
      sources[i * 4 + 2] = image.width.toDouble();
      sources[i * 4 + 3] = image.height.toDouble();
    }
    canvas.drawRawAtlas(
      image,
      Float32List.fromList(_places),
      sources,
      Int32List.fromList(_colors),
      BlendMode.modulate,
      null,
      Paint()
        ..blendMode = BlendMode.plus
        ..filterQuality = FilterQuality.medium,
    );
  }
}

/// The logo, drawn by its two lights when it first appears, with a faint light
/// that wanders around the letters once in a while.
class GameLogo extends StatefulWidget {
  const GameLogo({super.key, required this.width, this.reveals = false});

  final double width;

  /// Whether it is drawn anew. Otherwise it stands there from the start.
  final bool reveals;

  @override
  State<GameLogo> createState() => _GameLogoState();
}

class _GameLogoState extends State<GameLogo>
    with SingleTickerProviderStateMixin {
  late final _clock = LogoClock(this, reveals: widget.reveals);
  final _shader = LogoReveal.shader();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _clock.calm = calm(context);
  }

  @override
  void dispose() {
    _clock.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    if (shader == null) return SizedBox(width: widget.width);
    return Semantics(
      label: 'Mr. Chess Coach',
      image: true,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size(widget.width, widget.width * LogoReveal.shape),
          painter: _LogoPainter(_clock, shader),
        ),
      ),
    );
  }
}

/// The time of one logo. It only tells of it while something moves.
class LogoClock extends ValueNotifier<double> {
  LogoClock(TickerProvider vsync, {bool reveals = false})
    : _from = reveals ? 0 : _rest,
      super(reveals ? 0 : _rest) {
    _ticker = vsync.createTicker((elapsed) {
      final time = _from + elapsed.inMicroseconds / 1e6;
      if (LogoReveal.rests(time) && LogoReveal.rests(value)) return;
      value = time;
    });
  }

  static const _rest = LogoReveal.settles + 0.9;

  final double _from;
  late final Ticker _ticker;

  /// Whether nothing is to move.
  set calm(bool calm) {
    if (calm) {
      _ticker.stop();
      value = _rest;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.clock, this.shader) : super(repaint: clock);

  final LogoClock clock;
  final ui.FragmentShader shader;

  @override
  void paint(Canvas canvas, Size size) => LogoReveal.paint(
    canvas,
    Offset.zero & size,
    clock.value,
    shader: shader,
    wanders: true,
  );

  @override
  bool shouldRepaint(_LogoPainter old) =>
      old.clock != clock || old.shader != shader;
}
