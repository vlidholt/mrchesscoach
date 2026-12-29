import 'dart:ui';

import 'package:flutter/widgets.dart' show Matrix4;

import '../game/chess_model.dart';

/// Where the squares of a board are on the screen, as in
/// `assets/images/board.webp`.
class BoardGeometry {
  BoardGeometry(this.size, this.orientation)
    : grid = Rect.fromLTRB(
        size * edge,
        size * edge,
        size * (1 - edge),
        size * (1 - edge),
      );

  /// How wide the frame is, for a board one wide.
  static const edge = 0.055;

  /// The width and height of the board, frame and all.
  final double size;

  /// The side shown at the bottom.
  final Side orientation;

  final Rect grid;

  /// The width of a square.
  double get square => grid.width / 8;

  /// The middle of [square].
  Offset center(Square square) {
    final (column, row) = gridOf(square);
    return grid.topLeft + Offset(column + 0.5, row + 0.5) * this.square;
  }

  /// The box around [square].
  Rect rect(Square square) => Rect.fromCenter(
    center: center(square),
    width: this.square,
    height: this.square,
  );

  /// The square under [point], if any.
  Square? squareAt(Offset point) {
    if (!grid.contains(point)) return null;
    final p = (point - grid.topLeft) / square;
    return squareOfGrid(p.dx.floor().clamp(0, 7), p.dy.floor().clamp(0, 7));
  }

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
  Matrix4 lay(double column, double row) {
    final at = grid.topLeft + Offset(column + 0.5, row + 0.5) * square;
    return Matrix4.translationValues(at.dx, at.dy, 0)
      ..scaleByDouble(square, square, 1, 1);
  }
}
