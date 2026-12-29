import 'package:flutter/material.dart';

import '../theme.dart';

/// Whether this part of the screen is ivory paper, such as a dialog, and not
/// the dark room.
class OnPaper extends InheritedWidget {
  const OnPaper({super.key, this.paper = true, required super.child});

  final bool paper;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OnPaper>()?.paper ?? false;

  @override
  bool updateShouldNotify(OnPaper old) => old.paper != paper;
}

/// The shape of every card and button: a rounded rectangle whose corners
/// begin gently.
ShapeBorder softShape(double radius, {Color? edge, double width = 1}) =>
    RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(radius),
      side: edge == null
          ? BorderSide.none
          : BorderSide(color: edge, width: width),
    );

/// A quiet card with a hairline edge and [child] in its middle. Give it a
/// size, or let the parent do so.
class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.chosen = false,
    this.pressed = false,
    this.radius = 16,
    this.margin = 0,
    this.color,
  });

  final Widget child;

  /// The one of several that is selected, in gold.
  final bool chosen;
  final bool pressed;
  final double radius;

  /// Free space left and right of [child], besides that of the card.
  final double margin;
  final Color? color;

  /// Cards in the dark room.
  static const dark = Color(0xEB26211A);

  @override
  Widget build(BuildContext context) {
    final paper = OnPaper.of(context);
    var fill =
        color ??
        (chosen
            ? (paper ? const Color(0xFFF3DFB0) : const Color(0xF04A3A1F))
            : (paper ? const Color(0xFFF1E6CD) : dark));
    if (pressed) fill = Color.lerp(fill, Colors.black, 0.18)!;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.symmetric(horizontal: 6 + margin, vertical: 4),
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: fill,
        shape: softShape(
          radius,
          edge: chosen
              ? (paper ? Palette.goldDeep : Palette.gold)
              : (paper ? const Color(0x1A2A2219) : const Color(0x14FFF3DC)),
          width: chosen ? 1.5 : 1,
        ),
      ),
      child: child,
    );
  }
}

/// Darkens everything behind a card that lies over a page, also the edges of
/// the screen that the page itself keeps clear.
class Veil extends StatelessWidget {
  const Veil({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: const _VeilPainter(), child: child);
}

class _VeilPainter extends CustomPainter {
  const _VeilPainter();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    (Offset.zero & size).inflate(200),
    Paint()..color = Palette.veil,
  );

  @override
  bool shouldRepaint(_VeilPainter old) => false;
}
