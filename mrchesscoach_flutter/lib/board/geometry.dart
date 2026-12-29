import 'dart:math';
import 'dart:ui';

import 'package:vector_math/vector_math.dart' show Matrix4, Vector3;

import '../game/chess_model.dart';

/// Where the squares of a board are on the screen.
abstract class BoardGeometry {
  BoardGeometry(this.size, this.orientation);

  /// The width and height of the board, frame and all.
  final double size;

  /// The side shown at the bottom.
  final Side orientation;

  /// The middle of [square].
  Offset center(Square square);

  /// How wide [square] looks.
  double widthOf(Square square);

  /// The box around [square], for what lies on top of the board.
  Rect rect(Square square) => Rect.fromCenter(
    center: center(square),
    width: widthOf(square),
    height: widthOf(square),
  );

  /// The square under [point], if any.
  Square? squareAt(Offset point);

  /// Column and row of [square], counted from the top left as the player sees
  /// it.
  (int, int) gridOf(Square square) => orientation == Side.white
      ? (square.file, 7 - square.rank)
      : (7 - square.file, square.rank);

  Square squareOfGrid(int column, int row) => orientation == Side.white
      ? Square.fromCoords(column, 7 - row)
      : Square.fromCoords(7 - column, row);

  /// Puts something of one square, drawn around the origin, on the board at
  /// [column] and [row]. They may lie between squares, or on the frame.
  Matrix4 lay(double column, double row);
}

/// The board seen from straight above, as in `assets/images/board.webp`.
class FlatGeometry extends BoardGeometry {
  FlatGeometry(super.size, super.orientation)
    : grid = Rect.fromLTRB(
        size * edge,
        size * edge,
        size * (1 - edge),
        size * (1 - edge),
      );

  /// How wide the frame is, for a board one wide.
  static const edge = 0.055;

  final Rect grid;

  double get square => grid.width / 8;

  @override
  Offset center(Square square) {
    final (column, row) = gridOf(square);
    return grid.topLeft + Offset(column + 0.5, row + 0.5) * this.square;
  }

  @override
  double widthOf(Square square) => this.square;

  @override
  Square? squareAt(Offset point) {
    if (!grid.contains(point)) return null;
    final p = (point - grid.topLeft) / square;
    return squareOfGrid(p.dx.floor().clamp(0, 7), p.dy.floor().clamp(0, 7));
  }

  @override
  Matrix4 lay(double column, double row) {
    final at = grid.topLeft + Offset(column + 0.5, row + 0.5) * square;
    return Matrix4.translationValues(at.dx, at.dy, 0)
      ..scaleByDouble(square, square, 1, 1);
  }
}

/// The board in perspective.
///
/// In its world a square is one wide, the board lies at height 0 around the
/// origin, and the player sits towards +Z. The board turns, not the player:
/// seen from Black, h8 is where a1 was.
class SpatialGeometry extends BoardGeometry {
  SpatialGeometry(super.size, super.orientation) {
    // The window that just holds the board, and the kings at its far end.
    var left = 0.0, bottom = double.infinity, top = -double.infinity;
    for (final p in [
      for (final z in [-_reach, _reach])
        for (final y in [-0.30, 0.03]) Vector3(-_reach, y, z),
      Vector3(-3.5, 1.30, -3.5),
    ]) {
      final (x, y) = _tangents(p);
      left = min(left, x);
      bottom = min(bottom, y);
      top = max(top, y);
    }
    final half = max(-left, (top - bottom) / 2) * 1.004;
    aspect = (top - bottom) / (2 * half);
    final middle = (top + bottom) / 2;
    tanLeft = -half;
    tanRight = half;
    tanDown = middle - half;
    tanUp = middle + half;
  }

  /// Half the width of the board with its frame.
  static const _reach = 4.494;

  /// How steeply the player looks down, and from how far.
  static const _pitch = 65 * pi / 180;
  static const _distance = 21.0;

  static final eye = Vector3(
    0,
    _distance * sin(_pitch),
    _distance * cos(_pitch),
  );
  static final forward = Vector3(0, -sin(_pitch), -cos(_pitch));
  static final up = Vector3(0, cos(_pitch), -sin(_pitch));

  late final double tanLeft, tanRight, tanDown, tanUp;

  /// How much of the height the board fills, around the middle. It is less
  /// deep than wide, as it is seen at an angle.
  late final double aspect;

  static (double, double) _tangents(Vector3 point) {
    final p = point - eye;
    final depth = p.dot(forward);
    return (p.x / depth, p.dot(up) / depth);
  }

  /// Where a point of the world is on the screen.
  Offset project(Vector3 point) {
    final (x, y) = _tangents(point);
    return Offset(
      (x - tanLeft) / (tanRight - tanLeft) * size,
      (tanUp - y) / (tanUp - tanDown) * size,
    );
  }

  /// The way from [eye] to what is under [point].
  Vector3 ray(Offset point) =>
      forward +
      Vector3(tanLeft + point.dx / size * (tanRight - tanLeft), 0, 0) +
      up * (tanUp - point.dy / size * (tanUp - tanDown));

  /// The point at [height] above the board that is under [point].
  Vector3 at(Offset point, {double height = 0}) {
    final r = ray(point);
    return eye + r * ((height - eye.y) / r.y);
  }

  /// Where [square] is in the world.
  Vector3 worldOf(Square square) {
    final (column, row) = gridOf(square);
    return Vector3(column - 3.5, 0, row - 3.5);
  }

  @override
  Offset center(Square square) => project(worldOf(square));

  @override
  double widthOf(Square square) {
    final w = worldOf(square);
    return project(w + Vector3(0.5, 0, 0)).dx -
        project(w - Vector3(0.5, 0, 0)).dx;
  }

  @override
  Square? squareAt(Offset point) {
    final p = at(point);
    if (p.x.abs() >= 4 || p.z.abs() >= 4) return null;
    return squareOfGrid((p.x + 4).floor(), (p.z + 4).floor());
  }

  /// How high the pieces are.
  static const heights = {
    Role.pawn: 0.775,
    Role.knight: 0.98,
    Role.bishop: 1.08,
    Role.rook: 0.914,
    Role.queen: 1.17,
    Role.king: 1.41,
  };

  /// The nearest of [pieces] whose body is under [point].
  Square? pieceAt(Offset point, Map<Square, Piece> pieces) {
    final r = ray(point);
    Square? found;
    var nearest = double.infinity;
    for (final MapEntry(key: square, value: piece) in pieces.entries) {
      final foot = worldOf(square);
      // Where the look passes the upright axis of the piece.
      final t =
          ((foot.x - eye.x) * r.x + (foot.z - eye.z) * r.z) /
          (r.x * r.x + r.z * r.z);
      final p = eye + r * t;
      final aside = p.x - foot.x;
      if (aside.abs() > 0.30 || p.y < 0 || p.y > heights[piece.role]!) continue;
      if (t < nearest) {
        nearest = t;
        found = square;
      }
    }
    return found;
  }

  @override
  Matrix4 lay(double column, double row) {
    final w = Vector3(column - 3.5, 0.034, row - 3.5);
    final o = project(w);
    final x = project(w + Vector3(0.5, 0, 0)) - project(w - Vector3(0.5, 0, 0));
    final z = project(w + Vector3(0, 0, 0.5)) - project(w - Vector3(0, 0, 0.5));
    return Matrix4(
      x.dx,
      x.dy,
      0,
      0, //
      z.dx,
      z.dy,
      0,
      0, //
      0,
      0,
      1,
      0, //
      o.dx,
      o.dy,
      0,
      1,
    );
  }
}
