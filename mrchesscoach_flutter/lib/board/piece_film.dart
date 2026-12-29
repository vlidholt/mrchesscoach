import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../game/chess_model.dart';

/// The 3D pieces in motion, rendered ahead of time by `art/pieces/tumble.py`.
class PieceFilm {
  const PieceFilm._(this.columns, this.rows, this.name);

  /// A piece turning head over heels.
  PieceFilm.tumble(Piece piece)
    : this._(
        4,
        4,
        '${piece.color == Side.white ? 'w' : 'b'}${piece.role.letter}',
      );

  /// A large ivory knight turning round its own axis.
  static const knight = PieceFilm._(6, 4, 'turn_wn');

  final int columns;
  final int rows;
  final String name;

  static final _sheets = <String, ui.Image>{};
  static final _coming = <String, Future<void>>{};

  /// Loads every film. Until one is there, nothing is drawn in its place.
  static Future<void> loadAll() async {
    for (final film in [
      for (final side in Side.values)
        for (final role in Role.values) PieceFilm.tumble(Piece(side, role)),
      knight,
    ]) {
      await (_coming[film.name] ??= _load(film.name));
    }
  }

  static Future<void> _load(String name) async {
    try {
      final codec = await ui.instantiateImageCodecFromBuffer(
        await rootBundle.loadBuffer('assets/images/pieces/film/$name.webp'),
      );
      _sheets[name] = (await codec.getNextFrame()).image;
      codec.dispose();
    } catch (error) {
      debugPrint('Could not read the film $name: $error');
    }
  }

  /// Draws the piece after [turns] turns in a square of [size] around
  /// [center].
  void paint(
    Canvas canvas,
    Offset center,
    double size,
    double turns, {
    double opacity = 1,
  }) {
    final sheet = _sheets[name];
    if (sheet == null || opacity <= 0) return;
    final count = columns * rows;
    final i = (turns * count).floor() % count;
    final w = sheet.width / columns, h = sheet.height / rows;
    canvas.drawImageRect(
      sheet,
      Rect.fromLTWH(i % columns * w, i ~/ columns * h, w, h),
      Rect.fromCenter(center: center, width: size, height: size),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(0, 0, 0, min(1, opacity)),
    );
  }
}

/// A captured piece on its way off the board: it is hit from the side, turns
/// over in the air and is gone.
class KnockedPiece extends StatelessWidget {
  const KnockedPiece({
    super.key,
    required this.piece,
    required this.from,
    required this.square,
    required this.push,
  });

  final Piece piece;

  /// The middle of the square it stood on.
  final Offset from;

  /// The width of a square.
  final double square;

  /// The way the capturing piece came, one long.
  final Offset push;

  static const duration = Duration(milliseconds: 780);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: duration,
    builder: (context, t, _) => CustomPaint(
      painter: _KnockedPainter(this, t),
      size: Size.infinite,
    ),
  );
}

class _KnockedPainter extends CustomPainter {
  _KnockedPainter(this.knocked, this.t);

  final KnockedPiece knocked;
  final double t;

  /// How wide a frame is, in squares, to match the picture on the board.
  static const _widths = {
    Role.king: 2.0,
    Role.queen: 1.14,
    Role.rook: 1.24,
    Role.bishop: 1.22,
    Role.knight: 1.33,
    Role.pawn: 1.45,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final k = knocked;
    final side = k.push.dx < -0.05 ? -1.0 : 1.0;
    // Thrown the way it was hit, up first, then down past the edge of view.
    final at =
        k.from +
        Offset(
              (k.push.dx * 1.5 + side * 0.5) * t,
              k.push.dy * 1.1 * t - 2.6 * t + 3.4 * t * t,
            ) *
            k.square;
    final near = 1 + 0.45 * sin(pi * min(1, t * 1.15));
    final gone = ((t - 0.62) / 0.38).clamp(0.0, 1.0);
    PieceFilm.tumble(k.piece).paint(
      canvas,
      at,
      _widths[k.piece.role]! * k.square * near,
      side * t * 1.15,
      opacity: 1 - gone * gone,
    );
  }

  @override
  bool shouldRepaint(_KnockedPainter old) => old.t != t;
}
