import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/chess_model.dart';
import '../theme.dart';
import 'chess_board.dart';
import 'coach_presence.dart';

const _folder = 'assets/images/opposite/';

/// The coach across the table, with the board between you: pictures from one
/// camera on top of each other (`art/coach/opposite.py`). The board is a
/// [Hero] that rises to become the one of the game, see [TableRoute].
class Opposite extends StatelessWidget {
  const Opposite({super.key, required this.size});

  /// The width and height of the whole picture. He starts at [top] and the
  /// board ends at [boardBottom] of it; the board is [boardWidth] wide.
  final double size;

  static const top = 0.10;
  static const boardBottom = 0.865;
  static const boardWidth = 0.73;

  /// How wide his head is.
  static const head = 0.23;

  /// The height of his eyes.
  static const face = 0.19;

  /// Where he is in the picture.
  static const _him = Rect.fromLTRB(0.22, 0.08, 0.80, 0.62);

  /// The stills it is made of, to be there with the first picture.
  static const pictures = [
    '${_folder}chair.webp',
    '${_folder}table.webp',
    '${_folder}pieces.webp',
    '${_folder}him.webp',
  ];

  static Widget _layer(String name) => Image.asset(
    '$_folder$name.webp',
    fit: BoxFit.fill,
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
  );

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        // The light of the lamps behind him.
        Positioned(
          left: size * 0.05,
          top: -size * 0.12,
          width: size * 0.9,
          height: size * 0.9,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  Palette.goldBright.withValues(alpha: 0.26),
                  Palette.gold.withValues(alpha: 0.08),
                  Palette.gold.withValues(alpha: 0),
                ],
                stops: const [0, 0.5, 1],
              ),
            ),
          ),
        ),
        Positioned.fill(child: _layer('chair')),
        Positioned.fill(child: _layer('table')),
        Positioned.fill(
          child: Hero(
            tag: BoardFlight.tag,
            createRectTween: BoardFlight.straight,
            child: _layer('pieces'),
          ),
        ),
        Positioned.fromRect(
          rect: Rect.fromLTRB(
            _him.left * size,
            _him.top * size,
            _him.right * size,
            _him.bottom * size,
          ),
          child: OneCoach(
            child: MediaQuery.disableAnimationsOf(context)
                ? _layer('him')
                // The film begins in the pose of the still.
                : Image.asset(
                    '${_folder}him_idle.webp',
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.medium,
                    gaplessPlayback: true,
                    frameBuilder: (context, film, frame, _) =>
                        frame == null ? _layer('him') : film,
                  ),
          ),
        ),
      ],
    ),
  );
}

/// The library he sits in, for a [Stack]: the window with its two lamps is
/// right behind him, and the picture fades out at its edges.
class Library extends StatelessWidget {
  const Library.tall({super.key, required this.behind, required this.width})
    : _name = 'library_tall',
      _shape = 2122 / 1200,
      _eye = 0.485;

  const Library.wide({super.key, required this.behind, required this.width})
    : _name = 'library_wide',
      _shape = 1158 / 2048,
      _eye = 0.36;

  static const pictures = [
    '${_folder}library_tall.webp',
    '${_folder}library_wide.webp',
  ];

  /// Where his face is.
  final Offset behind;

  /// At least.
  final double width;
  final String _name;
  final double _shape;

  /// How far down the lamps are in the picture.
  final double _eye;

  @override
  Widget build(BuildContext context) {
    // High enough that the ceiling does not fade out below the top.
    final width = max(this.width, behind.dy * 1.15 / (_shape * _eye));
    return Positioned(
      left: behind.dx - width / 2,
      top: behind.dy - width * _shape * _eye,
      width: width,
      height: width * _shape,
      child: IgnorePointer(child: Opposite._layer(_name)),
    );
  }
}

/// The camera's way from the table up over the board, as a film.
abstract final class BoardFlight {
  static const tag = 'board';
  static const _columns = 5;
  static const _frames = 20;

  static ui.Image? _sheet;
  static Future<void>? _loading;

  static bool get ready => _sheet != null;

  static Tween<Rect?> straight(Rect? from, Rect? to) =>
      RectTween(begin: from, end: to);

  static Future<void> load() => _loading ??= () async {
    try {
      final buffer = await rootBundle.loadBuffer('${_folder}flight.webp');
      final codec = await ui.instantiateImageCodecFromBuffer(buffer);
      _sheet = (await codec.getNextFrame()).image;
      codec.dispose();
    } catch (error) {
      // Without it the game opens like any other page.
      debugPrint('No flight over the board: $error');
      _loading = null;
    }
  }();
}

/// Around the board of a game that was opened from the table.
class FlightTarget extends StatelessWidget {
  const FlightTarget({
    super.key,
    required this.position,
    required this.orientation,
    required this.child,
  });

  /// What the board shows when the camera arrives.
  final BoardState position;
  final Side orientation;
  final Widget child;

  @override
  Widget build(BuildContext context) => Hero(
    tag: BoardFlight.tag,
    createRectTween: BoardFlight.straight,
    flightShuttleBuilder: (_, animation, _, _, _) => _Flight(
      animation: animation,
      end: StillBoard(position: position, orientation: orientation),
    ),
    child: child,
  );
}

class _Flight extends StatelessWidget {
  const _Flight({required this.animation, required this.end});

  final Animation<double> animation;
  final Widget end;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: end,
    builder: (context, child) {
      final t = animation.value.clamp(0.0, 1.0);
      final arrived = Curves.easeInOut.transform(
        ((t - 0.74) / 0.24).clamp(0.0, 1.0),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          if (arrived < 1)
            CustomPaint(painter: _FlightPainter(min(1, t / 0.9))),
          if (arrived > 0) Opacity(opacity: arrived, child: child),
        ],
      );
    },
  );
}

/// One moment of the film; between two frames they blend.
class _FlightPainter extends CustomPainter {
  const _FlightPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final sheet = BoardFlight._sheet;
    if (sheet == null) return;
    final cell = sheet.width / BoardFlight._columns;
    final at = t * (BoardFlight._frames - 1);
    void frame(int i, double opacity) => canvas.drawImageRect(
      sheet,
      Rect.fromLTWH(
        i % BoardFlight._columns * cell,
        (i ~/ BoardFlight._columns) * cell,
        cell,
        cell,
      ).deflate(0.5),
      Offset.zero & size,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(0, 0, 0, opacity),
    );
    final i = at.floor();
    frame(i, 1);
    if (i + 1 < BoardFlight._frames && at > i) frame(i + 1, at - i);
  }

  @override
  bool shouldRepaint(_FlightPainter old) => old.t != t;
}

/// Opens a game from the table: the room goes dark while the camera rises over
/// the board, and the game appears around it.
class TableRoute<T> extends PageRouteBuilder<T> {
  TableRoute({required WidgetBuilder builder})
    : super(
        transitionDuration: const Duration(milliseconds: 1300),
        reverseTransitionDuration: const Duration(milliseconds: 900),
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: (context, animation, _, child) => Stack(
          fit: StackFit.expand,
          children: [
            FadeTransition(
              opacity: _part(animation, 0.04, 0.40),
              child: const ColoredBox(color: Palette.onyx),
            ),
            FadeTransition(
              opacity: _part(animation, 0.44, 0.80),
              child: child,
            ),
          ],
        ),
      );

  static Animation<double> _part(Animation<double> all, double a, double b) =>
      all.drive(
        CurveTween(curve: Interval(a, b, curve: Curves.easeInOut)),
      );
}
