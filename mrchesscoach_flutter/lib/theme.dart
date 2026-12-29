import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'widgets/fx.dart';

export 'widgets/buttons.dart';
export 'widgets/panel.dart';
export 'widgets/paper_dialog.dart';

/// The palette: onyx lacquer, ivory and brushed gold, taken from the board.
abstract final class Palette {
  static const onyx = Color(0xFF0B0A09);
  static const ebony = Color(0xFF15130F);
  static const lacquer = Color(0xFF1E1B16);
  static const smoke = Color(0xFF2A261F);
  static const ivory = Color(0xFFF3EAD7);
  static const parchment = Color(0xFFCFC3AA);
  static const muted = Color(0xFF8C8270);
  static const gold = Color(0xFFD4AF6A);
  static const goldDeep = Color(0xFF9C7A3C);
  static const goldGlow = Color(0x66D4AF6A);
  static const goldBright = Color(0xFFF2CF7E);
  static const goldLight = Color(0xFFFFF0C4);

  /// The Play button, and nothing else.
  static const emeraldDeep = Color(0xFF0B4A2E);
  static const moon = Color(0xFF9CC4FF);
  static const win = Color(0xFF8FBF7A);
  static const loss = Color(0xFFD9745F);
  static const draw = Color(0xFFB9AE98);

  /// Speech bubbles: ivory paper with dark ink.
  static const paper = Color(0xFFFBF4E4);
  static const paperShade = Color(0xFFEFE2C6);
  static const ink = Color(0xFF2A2219);
  static const inkMuted = Color(0xFF7A6C58);

  static const shadow = Color(0x99120C06);
  static const veil = Color(0xB3080604);
  static const clear = Color(0x002A2219);
}

/// Text styles, all in Alegreya. Only the logo has letters of its own.
///
/// The fonts are bundled (see `fonts:` in pubspec.yaml) as static weights: 500,
/// 700, 800, 900 and 500 italic. A weight that is not bundled renders with the
/// nearest one. Alegreya looks smaller than its size says, so [body] and
/// [label] enlarge it to what a sans serif of that size would look like.
abstract final class Typo {
  static const family = 'Alegreya';
  static const _figures = [
    FontFeature.liningFigures(),
    FontFeature.tabularFigures(),
  ];

  static TextStyle plain(
    double size, {
    Color color = Palette.ivory,
    FontWeight weight = FontWeight.w700,
    double height = 1.2,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    decoration: TextDecoration.none,
    fontFeatures: _figures,
  );

  /// The one large headline of a screen.
  static TextStyle display(double size, {Color color = Palette.ivory}) =>
      plain(size, color: color, weight: FontWeight.w900, height: 1);

  static TextStyle title(double size, {Color color = Palette.ivory}) =>
      plain(size, color: color, weight: FontWeight.w800, height: 1.08);

  static TextStyle body(
    double size, {
    Color color = Palette.parchment,
    FontWeight weight = FontWeight.w500,
  }) => plain(
    size * 1.12,
    color: color,
    // Semibold is not bundled; bold is closer to it on dark than medium.
    weight: weight == FontWeight.w600 ? FontWeight.w700 : weight,
    height: 1.25,
  );

  /// Names of groups and settings.
  static TextStyle label({Color color = Palette.gold, double size = 11}) =>
      plain(
        size * 1.18,
        color: color,
        weight: FontWeight.w800,
      ).copyWith(letterSpacing: 1.1);

  /// Moves and numbers, whose figures line up.
  static TextStyle mono(double size, {Color color = Palette.parchment}) =>
      plain(size * 1.12, color: color);
}

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    fontFamily: Typo.family,
    useMaterial3: true,
    colorScheme: const ColorScheme.dark(
      primary: Palette.gold,
      onPrimary: Palette.onyx,
      secondary: Palette.ivory,
      surface: Palette.lacquer,
      onSurface: Palette.ivory,
      error: Palette.loss,
    ),
    scaffoldBackgroundColor: Palette.onyx,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: Typo.family,
      bodyColor: Palette.ivory,
      displayColor: Palette.ivory,
    ),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: Typo.family),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Palette.smoke,
      contentTextStyle: Typo.body(14, color: Palette.ivory),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Palette.goldDeep, width: 0.6),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: Palette.smoke,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Palette.goldDeep, width: 0.6),
      ),
      textStyle: Typo.body(12, color: Palette.ivory),
    ),
  );
}

/// Layout breakpoints shared by every screen.
abstract final class Breakpoints {
  /// Below this width the phone layouts are used.
  static const tablet = 700.0;

  /// From this width the board and the side panel sit side by side.
  static const desktop = 1000.0;
}

/// The room the game is played in: a dark lacquered surface lit by a single
/// warm lamp, with slow light shafts (a fragment shader) and rising embers.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({
    super.key,
    required this.child,
    this.spotlight = const Alignment(0, -0.35),
    this.tint = Palette.gold,
    this.intensity = 0.3,
    this.embers = true,
  });

  final Widget child;

  /// Where the lamp hangs.
  final Alignment spotlight;

  /// The colour of the light; it eases to a new tint, e.g. red after a
  /// blunder.
  final Color tint;

  /// 0..1, how strongly the light shafts glow.
  final double intensity;

  final bool embers;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  static Future<ui.FragmentProgram?>? _program;

  static Future<ui.FragmentProgram?> _load() async {
    try {
      return await ui.FragmentProgram.fromAsset('shaders/ambient.frag');
    } catch (e) {
      debugPrint('Ambient shader unavailable: $e');
      return null;
    }
  }

  ui.FragmentShader? _shader;
  late final Ticker _ticker = createTicker((elapsed) {
    _time.value = elapsed.inMicroseconds / 1e6;
  });
  final _time = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    (_program ??= _load()).then((program) {
      if (!mounted || program == null) return;
      setState(() => _shader = program.fragmentShader());
      _ticker.start();
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    _ticker.muted = still;
    final light = Offset(
      (widget.spotlight.x + 1) / 2,
      (widget.spotlight.y + 1) / 2,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Palette.onyx),
        if (_shader case final shader?)
          TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: widget.tint),
            duration: const Duration(milliseconds: 900),
            builder: (context, tint, _) => TweenAnimationBuilder<double>(
              tween: Tween(end: widget.intensity),
              duration: const Duration(milliseconds: 900),
              builder: (context, intensity, _) => RepaintBoundary(
                child: CustomPaint(
                  painter: _AmbientShaderPainter(
                    shader,
                    _time,
                    light,
                    tint ?? Palette.gold,
                    intensity,
                  ),
                ),
              ),
            ),
          )
        else ...[
          AnimatedContainer(
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeInOutCubic,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: widget.spotlight,
                radius: 1.15,
                colors: const [
                  Color(0xFF2B251B),
                  Color(0xFF16130F),
                  Palette.onyx,
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
          const RepaintBoundary(child: CustomPaint(painter: _InlayPainter())),
        ],
        if (widget.embers && !still)
          IgnorePointer(child: EmberField(color: widget.tint)),
        widget.child,
      ],
    );
  }
}

class _AmbientShaderPainter extends CustomPainter {
  _AmbientShaderPainter(
    this.shader,
    this.time,
    this.light,
    this.tint,
    this.intensity,
  ) : super(repaint: time);

  final ui.FragmentShader shader;
  final ValueListenable<double> time;
  final Offset light;
  final Color tint;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time.value)
      ..setFloat(3, light.dx)
      ..setFloat(4, light.dy)
      ..setFloat(5, intensity)
      ..setFloat(6, tint.r)
      ..setFloat(7, tint.g)
      ..setFloat(8, tint.b);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_AmbientShaderPainter old) =>
      old.light != light || old.tint != tint || old.intensity != intensity;
}

/// Diagonal pinstripes and film grain, used when shaders are unavailable.
class _InlayPainter extends CustomPainter {
  const _InlayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Diagonal pinstripes, fading out towards the bottom.
    final stripe = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Palette.gold.withValues(alpha: 0.035),
          Palette.gold.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size)
      ..strokeWidth = 1;
    const gap = 46.0;
    for (var x = -size.height; x < size.width; x += gap) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        stripe,
      );
    }
    // Film grain.
    final rnd = Random(7);
    final grain = Paint();
    final count = (size.width * size.height / 900).clamp(0, 4000).toInt();
    for (var i = 0; i < count; i++) {
      grain.color = (rnd.nextBool() ? Colors.white : Colors.black).withValues(
        alpha: 0.025 + rnd.nextDouble() * 0.03,
      );
      canvas.drawCircle(
        Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
        rnd.nextDouble() * 0.9 + 0.3,
        grain,
      );
    }
  }

  @override
  bool shouldRepaint(_InlayPainter oldDelegate) => false;
}

/// The app icon (the walnut-board knight tile from `app_icon/`), with a gold
/// outline and a soft warm glow so it stands out on the brown backgrounds.
class AppIcon extends StatelessWidget {
  const AppIcon({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.225);
    return Container(
      width: size,
      height: size,
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: Palette.gold,
          width: max(1.2, size * 0.04),
          strokeAlign: BorderSide.strokeAlignCenter,
        ),
      ),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
          BoxShadow(color: Palette.goldGlow, blurRadius: size * 0.4),
        ],
      ),
      child: Image.asset(
        'assets/images/app_icon.png',
        width: size,
        height: size,
        filterQuality: FilterQuality.medium,
        semanticLabel: 'Mr. Chess Coach',
      ),
    );
  }
}
