import 'dart:ui';

/// What can lie on a square, beneath the piece.
enum Mark {
  /// Where the last move came from, and where it went.
  from,
  to,

  /// The square of the piece in hand, and the one it would drop on.
  focus,
  aim,

  /// Where the piece in hand may go: a free square, or one to capture on.
  free,
  capture,

  /// The king is in check.
  check,

  /// "Look at this one."
  idea;

  /// How many squares wide the picture is. The square is in its middle, and
  /// light may spill over it.
  static const spread = 1.5;
}

/// Paints [mark] around the origin; a square is one wide. Both boards use
/// these pictures.
void paintMark(Canvas canvas, Mark mark) {
  const square = Rect.fromLTRB(-0.5, -0.5, 0.5, 0.5);
  switch (mark) {
    case Mark.from:
      canvas.drawRect(square, Paint()..color = const Color(0x94DDAE4A));
    case Mark.to:
      canvas
        ..drawRect(square, Paint()..color = const Color(0xC4E9B94E))
        ..drawRect(
          square.deflate(0.022),
          _line(const Color(0xE6FFF0C4), 0.03),
        );
    case Mark.focus:
      canvas
        ..drawRect(
          square,
          Paint()
            ..color = const Color(0x8CFFC24A)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.08),
        )
        ..drawRect(square, Paint()..color = const Color(0xA6F6B93A))
        ..drawRect(square.deflate(0.03), _line(const Color(0xFFFFEBB8), 0.045));
    case Mark.aim:
      canvas
        ..drawRect(square, Paint()..color = const Color(0x40FFF3D0))
        ..drawRect(square.deflate(0.035), _line(const Color(0xFFFFF6DE), 0.06));
    case Mark.free:
      const dot = 0.145;
      canvas
        ..drawCircle(
          const Offset(0, 0.02),
          dot,
          Paint()
            ..color = const Color(0x73000000)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.03),
        )
        ..drawCircle(
          Offset.zero,
          dot,
          Paint()
            ..shader = Gradient.radial(
              Offset.zero,
              dot,
              const [Color(0xFFFFE7A8), Color(0xFFE9B94E), Color(0xFFA8741F)],
              const [0, 0.6, 1],
            ),
        );
    case Mark.capture:
      canvas
        ..drawCircle(
          Offset.zero,
          0.42,
          _line(const Color(0x66000000), 0.09)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.025),
        )
        ..drawCircle(Offset.zero, 0.42, _line(const Color(0xFFE9B94E), 0.07));
    case Mark.check:
      canvas.drawCircle(
        Offset.zero,
        0.74,
        Paint()
          ..shader = Gradient.radial(
            Offset.zero,
            0.74,
            const [
              Color(0xFFFF4A2C),
              Color(0xD9F0371C),
              Color(0x80D92510),
              Color(0x00D92510),
            ],
            const [0, 0.45, 0.66, 1],
          ),
      );
    case Mark.idea:
      canvas
        ..drawCircle(
          Offset.zero,
          0.43,
          _line(const Color(0xCC6FB1FF), 0.14)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.07),
        )
        ..drawCircle(Offset.zero, 0.42, _line(const Color(0xFFD8EAFF), 0.07));
  }
}

Paint _line(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeJoin = StrokeJoin.miter
  ..color = color;

/// Paints an arrow of [length] squares, from the origin to the right. [grown]
/// goes from 0 to 1 as it appears.
void paintArrow(Canvas canvas, double length, Color color, {double grown = 1}) {
  const start = 0.26, width = 0.095, head = 0.36, wing = 0.24;
  final end = lerpDouble(start + head, length - 0.06, grown)!;
  final neck = end - head;
  final path = Path()
    ..addPolygon([
      const Offset(start, -width),
      Offset(neck, -width),
      Offset(neck - 0.05, -wing),
      Offset(end, 0),
      Offset(neck - 0.05, wing),
      Offset(neck, width),
      const Offset(start, width),
      const Offset(start - 0.07, 0),
    ], true);
  canvas
    ..drawPath(
      path.shift(const Offset(0, 0.03)),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, 0.45 * grown)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.05),
    )
    ..drawPath(path, Paint()..color = color.withValues(alpha: 0.92 * grown))
    ..drawPath(
      path,
      _line(
        Color.lerp(
          color,
          const Color(0xFFFFFFFF),
          0.45,
        )!.withValues(alpha: 0.9 * grown),
        0.022,
      ),
    );
}
