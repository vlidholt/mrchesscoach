import 'dart:math';
import 'dart:ui';

import '../theme.dart';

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
      canvas.drawRect(square, Paint()..color = const Color(0x99E39A14));
    case Mark.to:
      canvas
        ..drawRect(square, Paint()..color = const Color(0xC7F0A41C))
        ..drawRect(
          square.deflate(0.022),
          _line(const Color(0xD9FFE9B0), 0.03),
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
      canvas.drawPath(
        _octagon(0.19),
        Paint()
          ..color = const Color(0x80000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.04),
      );
      _stone(canvas, 0.165);
    case Mark.capture:
      canvas
        ..drawPath(
          _octagon(0.445),
          _line(const Color(0x73000000), 0.12)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.03),
        )
        ..drawPath(_octagon(0.44), _line(const Color(0xFF8A5A12), 0.095))
        ..drawPath(_octagon(0.44), _line(Palette.goldBright, 0.065))
        ..drawPath(_octagon(0.452), _line(const Color(0xCCFFF1C9), 0.016));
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
        ..drawPath(
          _octagon(0.45),
          _line(const Color(0xCC6FB1FF), 0.14)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.07),
        )
        ..drawPath(_octagon(0.44), _line(const Color(0xFFD8EAFF), 0.07));
  }
}

Paint _line(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeJoin = StrokeJoin.miter
  ..color = color;

/// Eight sides, like every stone of the interface.
Path _octagon(double radius) =>
    Path()..addPolygon([for (var i = 0; i < 8; i++) _corner(i, radius)], true);

Offset _corner(int i, double radius) =>
    Offset.fromDirection((i + 0.5) * pi / 4, radius);

/// A cut stone of gold, lit from the top left.
void _stone(Canvas canvas, double radius) {
  const light = Color(0xFFFFEDB9), dark = Color(0xFF9A6718);
  for (var i = 0; i < 8; i++) {
    final facing = Offset.fromDirection((i + 1) * pi / 4);
    final lit = (0.5 - (facing.dx * 0.5 + facing.dy * 0.8) * 0.55).clamp(
      0.0,
      1.0,
    );
    canvas.drawPath(
      Path()..addPolygon([
        _corner(i, radius),
        _corner(i + 1, radius),
        _corner(i + 1, radius * 0.56),
        _corner(i, radius * 0.56),
      ], true),
      Paint()..color = Color.lerp(dark, light, lit)!,
    );
  }
  canvas.drawPath(_octagon(radius * 0.58), Paint()..color = Palette.goldBright);
}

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
