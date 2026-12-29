import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The size of the lettering, plates and pictures in a subtree. Screens lay
/// themselves out in logical pixels; this makes a part of one larger.
class UiScale extends InheritedWidget {
  const UiScale({super.key, required this.scale, required super.child});

  final double scale;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UiScale>()?.scale ?? 1;

  @override
  bool updateShouldNotify(UiScale oldWidget) => scale != oldWidget.scale;
}

/// The proportions of Alegreya, from the font files, relative to the size.
///
/// Its line box leaves room for tails and accents, which puts most texts off
/// centre. [Label] and [TitleText] use this to put what the eye takes for the
/// text in the middle.
abstract final class Lettering {
  static const ascent = 1.016;
  static const descent = 0.345;
  static const capital = 0.637;
  static const figure = 0.598;
  static const small = 0.472;

  /// The sign for endless, which the font has in the same weight, but small.
  static const endless = '∞';

  /// The upper and lower end of [endless] above the baseline.
  static const endlessTop = 0.42;
  static const endlessBottom = 0.084;

  /// How much larger than figures [endless] has to be, so that it is about as
  /// tall and its strokes are as thick.
  static const endlessGrowth = 1.6;

  static final _letters = RegExp('[A-Za-z]');
  static final _small = RegExp('[aceg-jm-su-z]');

  /// How far the middle of [text] is above the baseline.
  ///
  /// Capitals and figures are centred exactly. A word with small letters sits
  /// a little higher, the more of them the higher, since its weight is lower.
  /// Tails do not count.
  static double middle(String text) {
    if (text == endless) return (endlessTop + endlessBottom) / 2;
    final letters = _letters.allMatches(text).length;
    if (letters == 0) return figure / 2;
    final low = _small.allMatches(text).length / letters;
    return (capital - (capital - small) * low / 2) / 2;
  }
}

/// The line along which letters on a curved ribbon stand: level for [flat] in
/// the middle and falling off to both sides like a circle of [radius].
@immutable
class Bend {
  const Bend({required this.radius, this.flat = 0});

  final double radius;
  final double flat;

  Bend operator *(double scale) =>
      Bend(radius: radius * scale, flat: flat * scale);

  double _out(double x) => math.max(0, x.abs() - flat / 2);

  /// How far the line has dropped at [x] from the middle.
  double drop(double x) => _out(x) * _out(x) / (2 * radius);

  /// How much a letter at [x] leans.
  double lean(double x) => _out(x) / radius * x.sign;

  @override
  bool operator ==(Object other) =>
      other is Bend && other.radius == radius && other.flat == flat;

  @override
  int get hashCode => Object.hash(radius, flat);
}

/// The letters of a line one by one, so that they can follow a [Bend].
class _Letters {
  _Letters(TextPainter line, TextPainter Function(String letter) layout)
    : baseline = line.computeDistanceToActualBaseline(TextBaseline.alphabetic) {
    final text = line.text!.toPlainText();
    var at = 0;
    for (final letter in text.characters) {
      final box = line
          .getBoxesForSelection(
            TextSelection(baseOffset: at, extentOffset: at + letter.length),
          )
          .firstOrNull;
      at += letter.length;
      if (box == null || letter.trim().isEmpty) continue;
      glyphs.add(((box.left + box.right) / 2, layout(letter)));
    }
  }

  /// The middle of each letter and the letter itself.
  final glyphs = <(double, TextPainter)>[];
  final double baseline;

  /// Paints the line, whose middle is at [middle].
  void paint(Canvas canvas, Offset offset, double middle, Bend bend) {
    for (final (x, letter) in glyphs) {
      canvas
        ..save()
        ..translate(
          offset.dx + x,
          offset.dy + baseline + bend.drop(x - middle),
        )
        ..rotate(bend.lean(x - middle));
      letter.paint(canvas, Offset(-letter.width / 2, -baseline));
      canvas.restore();
    }
  }
}

/// A short plain text whose capitals or figures are centred in its box, for
/// pills, badges and tags. Sizes are in design points.
class Label extends StatelessWidget {
  const Label(
    this.text, {
    super.key,
    required this.size,
    this.color = Palette.paper,
    this.weight = FontWeight.w700,
    this.bend,
  });

  final String text;
  final double size;
  final Color color;
  final FontWeight weight;

  /// For a curved ribbon, in design points.
  final Bend? bend;

  @override
  Widget build(BuildContext context) {
    final size = this.size * UiScale.of(context);
    const middle = (Lettering.ascent - Lettering.descent) / 2;
    if (bend case final bend?) {
      TextPainter layout(String text) => TextPainter(
        textDirection: TextDirection.ltr,
        maxLines: 1,
        text: TextSpan(
          text: text,
          style: Typo.plain(size, color: color, weight: weight).copyWith(
            leadingDistribution: TextLeadingDistribution.even,
          ),
        ),
      )..layout();
      final line = layout(text);
      return Semantics(
        label: text,
        child: CustomPaint(
          size: line.size,
          painter: _BentPainter(
            key: (text, size, color, weight, bend),
            letters: _Letters(line, layout),
            offset: Offset(0, (Lettering.middle(text) - middle) * size),
            bend: bend * UiScale.of(context),
          ),
        ),
      );
    }
    return Transform.translate(
      offset: Offset(0, (Lettering.middle(text) - middle) * size),
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        style: Typo.plain(size, color: color, weight: weight).copyWith(
          leadingDistribution: TextLeadingDistribution.even,
        ),
      ),
    );
  }
}

class _BentPainter extends CustomPainter {
  _BentPainter({
    required this.key,
    required this.letters,
    required this.offset,
    required this.bend,
  });

  final Object key;
  final _Letters letters;
  final Offset offset;
  final Bend bend;

  @override
  void paint(Canvas canvas, Size size) =>
      letters.paint(canvas, offset, size.width / 2, bend);

  @override
  bool shouldRepaint(_BentPainter old) => old.key != key;
}

/// How a [TitleText] is filled, outlined and shaded.
enum TitleLook {
  /// Warm white on dark panels and buttons.
  cream(
    [Palette.paper, Palette.paper, Palette.paperShade],
    outline: Palette.ink,
    shadow: Palette.shadow,
  ),

  /// Warm white on the green button.
  onGreen(
    [Palette.paper, Palette.paper, Palette.paperShade],
    outline: Palette.emeraldDeep,
    shadow: Palette.shadow,
  ),

  /// Shining gold, for praise and headlines.
  gold(
    [Palette.paper, Palette.goldLight, Palette.gold],
    outline: Palette.ink,
    shadow: Palette.shadow,
  ),

  /// Dark on parchment and ribbons.
  ink(
    [Palette.inkMuted, Palette.ink],
    outline: Palette.clear,
    shadow: Palette.paper,
  );

  const TitleLook(this.fill, {required this.outline, required this.shadow});
  final List<Color> fill;
  final Color outline;
  final Color shadow;
}

/// One line of lettering with a gradient, an outline and a soft drop, which
/// shrinks to fit narrow places. The letters are centred in the box as
/// [Lettering.middle] says; tails and the drop may stick out. Also writes
/// [Lettering.endless] to match figures of the same size.
class TitleText extends StatelessWidget {
  const TitleText(
    this.text, {
    super.key,
    required this.size,
    this.look = TitleLook.cream,
    this.outline = 0.15,
    this.weight = FontWeight.w800,
    this.spacing = 0,
    this.floating = false,
    this.bend,
  });

  final String text;

  /// The font size in design points.
  final double size;
  final TitleLook look;
  final FontWeight weight;

  /// The width of the outline, relative to [size].
  final double outline;

  /// Extra space between letters, relative to [size].
  final double spacing;

  /// Whether it stands on a picture, and so needs a wide soft shadow.
  final bool floating;

  /// For a curved ribbon, in design points.
  final Bend? bend;

  /// The height of the box, relative to [size].
  static const _height = 0.96;

  TextPainter _layout(
    double size,
    Paint paint, {
    List<Shadow>? shadows,
    String? letter,
  }) => TextPainter(
    textDirection: TextDirection.ltr,
    maxLines: 1,
    text: TextSpan(
      text: letter ?? text,
      style: TextStyle(
        fontFamily: 'Alegreya',
        fontSize: size,
        fontWeight: weight,
        height: 1.15,
        letterSpacing: spacing * size,
        foreground: paint,
        shadows: shadows,
        fontFeatures: const [
          FontFeature.liningFigures(),
          FontFeature.tabularFigures(),
        ],
      ),
    ),
  )..layout();

  @override
  Widget build(BuildContext context) {
    final size = this.size * UiScale.of(context);
    final endless = text == Lettering.endless;
    final letters = endless ? size * Lettering.endlessGrowth : size;
    final stroke = look.outline.a == 0 ? 0.0 : size * outline;
    TextPainter outlined(
      Color color, {
      List<Shadow>? shadows,
      double blur = 0,
      String? letter,
    }) => _layout(
      letter: letter,
      letters,
      Paint()
        ..color = color
        ..style = stroke == 0 ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = blur == 0
            ? null
            : MaskFilter.blur(BlurStyle.normal, blur),
      shadows: shadows,
    );
    TextPainter shaded([String? letter]) => outlined(
      look.shadow,
      letter: letter,
      // On ribbons it is no shadow but the light on the edge of an engraving.
      blur: stroke == 0 ? 0 : size * 0.05,
      shadows: floating
          ? [
              Shadow(
                color: Palette.ink,
                offset: Offset(size * 0.06, size * 0.12),
                blurRadius: size * 0.3,
              ),
            ]
          : null,
    );
    final shadow = shaded();
    final baseline = shadow.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    final drop = size * (stroke == 0 ? 0.05 : 0.1);
    final middle = Lettering.middle(text) * letters;
    // Without the space that follows the last letter.
    final width = shadow.width - spacing * letters;
    TextPainter filled([String? letter]) => _layout(
      letter: letter,
      letters,
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: look.fill,
            ).createShader(
              Rect.fromLTRB(
                0,
                baseline - letters * (endless ? Lettering.endlessTop : 0.68),
                width,
                baseline - letters * (endless ? Lettering.endlessBottom : 0),
              ),
            ),
    );
    final edge = stroke == 0 ? null : outlined(look.outline);
    final fill = filled();
    return Semantics(
      label: text,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: CustomPaint(
          size: Size(width + stroke, size * _height),
          painter: _TitlePainter(
            key: (text, size, look, weight, floating, bend),
            origin: Offset(
              stroke / 2,
              size * _height / 2 + middle - baseline,
            ),
            drop: drop,
            shadow: shadow,
            outline: edge,
            fill: fill,
            bend: bend == null ? null : bend! * UiScale.of(context),
            bent: bend == null
                ? const []
                : [
                    _Letters(shadow, shaded),
                    if (edge != null)
                      _Letters(
                        edge,
                        (letter) => outlined(look.outline, letter: letter),
                      ),
                    _Letters(fill, filled),
                  ],
          ),
        ),
      ),
    );
  }
}

class _TitlePainter extends CustomPainter {
  _TitlePainter({
    required this.key,
    required this.origin,
    required this.drop,
    required this.shadow,
    required this.outline,
    required this.fill,
    this.bend,
    this.bent = const [],
  });

  final Object key;
  final Offset origin;
  final double drop;
  final TextPainter shadow;
  final TextPainter? outline;
  final TextPainter fill;
  final Bend? bend;

  /// The shadow, the outline and the fill letter by letter.
  final List<_Letters> bent;

  @override
  void paint(Canvas canvas, Size size) {
    // The gradient follows the canvas, not the text, so move the canvas.
    canvas.translate(origin.dx, origin.dy);
    if (bend case final bend?) {
      for (final layer in bent) {
        final fall = layer == bent.first ? drop : 0.0;
        layer.paint(canvas, Offset(0, fall), fill.width / 2, bend);
      }
      return;
    }
    shadow.paint(canvas, Offset(0, drop));
    outline?.paint(canvas, Offset.zero);
    fill.paint(canvas, Offset.zero);
  }

  @override
  bool shouldRepaint(_TitlePainter old) => old.key != key;
}
