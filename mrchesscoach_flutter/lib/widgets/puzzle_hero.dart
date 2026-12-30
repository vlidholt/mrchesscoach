import 'dart:async';
import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import '../theme.dart';
import 'art.dart';
import 'buttons.dart';
import 'coach_presence.dart';
import 'lettering.dart';
import 'logo_reveal.dart';
import 'motion.dart';
import 'stars.dart';
import 'surface.dart';

const _folder = 'assets/images/opposite/';

/// The colour of the puzzles, from their logo.
const puzzleTeal = Color(0xFF46C9C4);

/// The coach over a puzzle, his chin in his hand and a beaten king in front
/// of him: the pictures of `art/coach/puzzle_hero.py` on top of each other.
class PuzzleHero extends StatelessWidget {
  const PuzzleHero({super.key, required this.size});

  /// The width and height of the whole picture. His hair starts at [top] and
  /// the pieces end at [bottom] of it; between them they are [width] wide.
  final double size;

  static const top = 0.125;
  static const bottom = 0.84;
  static const width = 0.76;

  /// The middle of his face, and how wide his head is.
  static const face = Offset(0.52, 0.27);
  static const head = 0.2;

  static const _him = Rect.fromLTRB(0.29, 0.12, 0.80, 0.66);

  /// What it is made of, to be loaded ahead of time.
  static const pictures = [
    '${_folder}puzzle_desk.webp',
    '${_folder}puzzle_him.webp',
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
        Positioned(
          left: size * 0.07,
          top: -size * 0.1,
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
        Positioned.fill(child: _layer('puzzle_desk')),
        Positioned.fromRect(
          rect: Rect.fromLTRB(
            _him.left * size,
            _him.top * size,
            _him.right * size,
            _him.bottom * size,
          ),
          child: OneCoach(
            child: MediaQuery.disableAnimationsOf(context)
                ? _layer('puzzle_him')
                // The film begins in the pose of the still.
                : Image.asset(
                    '${_folder}puzzle_him_idle.webp',
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.medium,
                    gaplessPlayback: true,
                    frameBuilder: (context, film, frame, _) =>
                        frame == null ? _layer('puzzle_him') : film,
                  ),
          ),
        ),
      ],
    ),
  );
}

/// The logo of the game with PUZZLES under it, laid from pieces of a jigsaw.
/// The last piece drops into its place.
class PuzzleLogo extends StatefulWidget {
  const PuzzleLogo({super.key, required this.width});

  final double width;

  // Both pictures of `art/logo/puzzles.py` have the same size and lie on top
  // of each other, a little under the logo.
  static const _tag = 1370 / 1448, _tagShape = 302 / 1370, _under = 70 / 1448;

  /// Height over width.
  static double get shape =>
      (LogoReveal.ready ? LogoReveal.shape : 0.75) - _under + _tag * _tagShape;

  @override
  State<PuzzleLogo> createState() => _PuzzleLogoState();
}

class _PuzzleLogoState extends State<PuzzleLogo>
    with SingleTickerProviderStateMixin {
  late final _drop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );
  Timer? _wait;

  /// It drops the first time the page is opened, then it is in its place.
  static bool _laid = false;

  @override
  void initState() {
    super.initState();
    if (_laid) {
      _drop.value = 1;
      return;
    }
    _wait = Timer(const Duration(milliseconds: 900), () {
      _laid = true;
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _drop.value = 1;
        return;
      }
      _drop.forward().then((_) {
        if (mounted) Sfx.instance.play('gem');
      });
    });
  }

  @override
  void dispose() {
    _wait?.cancel();
    _drop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.width;
    final tag = w * PuzzleLogo._tag;
    final top = w * (PuzzleLogo.shape - PuzzleLogo._tag * PuzzleLogo._tagShape);
    return Semantics(
      label: 'Mr. Chess Coach Puzzles',
      image: true,
      child: ExcludeSemantics(
        child: SizedBox(
          width: w,
          height: w * PuzzleLogo.shape,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              GameLogo(width: w),
              Positioned(
                left: (w - tag) / 2,
                top: top,
                child: ArtImage('ui/puzzles_tag', width: tag),
              ),
              Positioned(
                left: (w - tag) / 2,
                top: top,
                child: AnimatedBuilder(
                  animation: _drop,
                  builder: (context, child) {
                    final t = Curves.easeInCubic.transform(_drop.value);
                    final away = 1 - t;
                    return Opacity(
                      opacity: min(1, _drop.value * 5),
                      child: Transform.translate(
                        offset: Offset(tag * 0.05, -tag * 0.16) * away,
                        child: Transform.rotate(
                          // Around the last piece, not the whole word.
                          alignment: const Alignment(0.86, 0),
                          angle: 0.5 * away,
                          child: Transform.scale(
                            alignment: const Alignment(0.86, 0),
                            scale: 1 + 0.5 * away,
                            child: child,
                          ),
                        ),
                      ),
                    );
                  },
                  child: ArtImage('ui/puzzles_last', width: tag),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The levels around the one that is next, on a line that moves along as they
/// are solved.
class SagaPath extends StatelessWidget {
  const SagaPath({
    super.key,
    required this.next,
    required this.levels,
    required this.stars,
    required this.skipped,
    required this.scale,
    required this.onNext,
    required this.onSkipped,
  });

  final int next;
  final int levels;

  /// By level, from 1.
  final List<int> stars;
  final Set<int> skipped;
  final double scale;
  final VoidCallback onNext;
  final void Function(int level) onSkipped;

  static const height = 66.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height * scale,
    child: LayoutBuilder(
      builder: (context, c) => ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => LinearGradient(
          colors: [
            // Nothing comes before the first ones.
            next > _middle(c.maxWidth) ? const Color(0x00FFFFFF) : Colors.white,
            Colors.white,
            Colors.white,
            const Color(0x00FFFFFF),
          ],
          stops: const [0, 0.2, 0.8, 1],
        ).createShader(rect),
        child: ClipRect(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: next.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeInOutCubic,
            builder: (context, at, _) => _line(c.maxWidth, at),
          ),
        ),
      ),
    ),
  );

  /// The level in the middle as long as the first one is at the left.
  double _middle(double width) => width / 2 / (70 * scale) + 0.35;

  Widget _line(double width, double at) {
    final gap = 70 * scale;
    final h = height * scale;
    final around = (width / gap / 2).ceil() + 1;
    // The first levels start at the left, then the next one is in the middle.
    final middle = max(at, _middle(width));
    double x(num level) => width / 2 + (level - middle) * gap;
    final done = min(x(next), width);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final (from, to, color) in [
          (max(0.0, x(1)), done, Palette.goldDeep),
          (max(0.0, done), min(width, x(levels)), const Color(0x33FFF3DC)),
        ])
          if (to > from)
            Positioned(
              left: from,
              width: to - from,
              top: h / 2 - 2 * scale,
              height: 4 * scale,
              child: ColoredBox(color: color),
            ),
        for (
          var level = max(1, middle.round() - around);
          level <= min(levels, middle.round() + around);
          level++
        )
          Positioned(
            left: x(level) - gap / 2,
            top: 0,
            width: gap,
            height: h,
            child: Center(child: _stone(level)),
          ),
      ],
    );
  }

  Widget _stone(int level) {
    final won = level <= stars.length ? stars[level - 1] : 0;
    final now = level == next;
    return LevelStone(
      level: level,
      stars: won,
      skipped: skipped.contains(level),
      now: now,
      scale: scale,
      onPressed: now
          ? onNext
          : skipped.contains(level)
          ? () => onSkipped(level)
          : null,
    );
  }
}

/// One level: solved with its stars, skipped, the next one, or still to come.
class LevelStone extends StatelessWidget {
  const LevelStone({
    super.key,
    required this.level,
    this.stars = 0,
    this.skipped = false,
    this.now = false,
    this.scale = 1,
    this.onPressed,
  });

  final int level;
  final int stars;
  final bool skipped;
  final bool now;
  final double scale;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final paper = OnPaper.of(context);
    final size = (now ? 58.0 : 48.0) * scale;
    final open = now || skipped || stars > 0;
    final stone = PressButton(
      label: skipped
          ? 'Level $level, skipped'
          : now
          ? 'Level $level, the next one'
          : 'Level $level, $stars stars',
      onPressed: onPressed,
      builder: (context, pressed) => SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: paper
                ? const Color(0xFFF1E6CD)
                : now
                ? const Color(0xFF5A4622)
                : const Color(0xFF26211A),
            shape: softShape(
              16 * scale,
              edge: now
                  ? Palette.goldBright
                  : skipped
                  ? puzzleTeal
                  : stars > 0
                  ? Palette.goldDeep
                  : const Color(0x22FFF3DC),
              width: now ? 2 : 1.3,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Label(
                '$level',
                size: (level > 999 ? 15 : 18) * scale * (now ? 1.2 : 1),
                weight: FontWeight.w700,
                color: open ? null : Palette.muted,
              ),
              if (stars > 0) ...[
                SizedBox(height: 4 * scale),
                StarRow(stars: stars, size: 10 * scale),
              ] else if (skipped) ...[
                SizedBox(height: 2 * scale),
                Icon(
                  FluentIcons.next_24_filled,
                  size: 13 * scale,
                  color: puzzleTeal,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (!now || paper) return stone;
    return Breathing(
      builder: (context, t, child) =>
          Transform.scale(scale: 1 + 0.035 * t, child: child),
      child: stone,
    );
  }
}
