import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../play/match_controller.dart';
import '../theme.dart';
import '../widgets/surface.dart';
import '../widgets/art.dart';
import '../widgets/lettering.dart';
import '../widgets/motion.dart';

/// The eight trophies, those still to be won in the dark.
class TrophyShelf extends StatelessWidget {
  const TrophyShelf({super.key, required this.levels, required this.won});

  final List<ChessLevel> levels;

  /// The indices of the levels that were beaten.
  final Set<int> won;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final columns = c.maxWidth >= 640 ? 8 : 4;
      final cell = (c.maxWidth - 44) / columns;
      final height = min(cell * 1.25, 150.0);
      return Panel(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
        child: Column(
          children: [
            Text('Trophies', style: Typo.title(26, color: Palette.gold)),
            Text(
              'Beat me without help or undo',
              style: Typo.body(14, color: Palette.parchment),
            ),
            const SizedBox(height: 8),
            for (var row = 0; row < levels.length; row += columns)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        for (final level in levels.skip(row).take(columns))
                          Expanded(
                            child: _Trophy(
                              level: level,
                              won: won.contains(level.index),
                              height: height,
                              delay: level.index * 60,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        for (final level in levels.skip(row).take(columns))
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  level.name,
                                  style: Typo.plain(
                                    15,
                                    color: won.contains(level.index)
                                        ? Palette.goldLight
                                        : Palette.muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _Trophy extends StatelessWidget {
  const _Trophy({
    required this.level,
    required this.won,
    required this.height,
    required this.delay,
  });

  final ChessLevel level;
  final bool won;
  final double height;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final picture = ArtImage('ui/trophy_${level.index + 1}', height: height);
    return Semantics(
      label: '${level.name}, ${won ? 'won' : 'not won yet'}',
      child: SizedBox(
        height: height,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            if (won) ArtImage('ui/glow_soft', height: height * 1.15),
            PopIn(
              from: 0.5,
              delay: Duration(milliseconds: delay),
              child: won
                  ? picture
                  : ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                        Color(0xB8171310),
                        BlendMode.srcATop,
                      ),
                      child: picture,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The numbers that count, as stones.
class NumberStones extends StatelessWidget {
  const NumberStones({
    super.key,
    required this.progress,
    required this.dayStreak,
    this.ratings,
  });

  final PlayerProgress progress;

  /// Days in a row with a game or a puzzle.
  final int dayStreak;

  /// Against other players; null for guests.
  final List<TempoRating>? ratings;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final played = [
      for (final r in ratings ?? const <TempoRating>[])
        if (r.wins + r.draws + r.losses > 0) r,
    ];
    final stones = [
      _Stone(
        picture: 'ui/checkmate',
        value: p.puzzlesSolved,
        name: 'Puzzles solved',
      ),
      _Stone(picture: 'ui/flame', value: dayStreak, name: 'Days in a row'),
      _Stone(
        picture: 'ui/play_coach',
        value: p.wins,
        name: p.gamesPlayed == 0 ? 'Wins' : 'Wins of ${p.gamesPlayed}',
      ),
      _Stone(
        picture: 'ui/progress',
        value: p.averageAccuracy?.round(),
        unit: '%',
        name: 'Accuracy',
      ),
      for (final r in played)
        _Stone(
          picture: 'ui/play_friend',
          value: r.rating,
          name: '${r.tempo.label} rating',
        ),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 8.0;
        final columns = c.maxWidth >= 640 ? min(stones.length, 8) : 2;
        final width = ((c.maxWidth - gap * (columns - 1)) / columns)
            .floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final stone in stones) SizedBox(width: width, child: stone),
          ],
        );
      },
    );
  }
}

class _Stone extends StatelessWidget {
  const _Stone({
    required this.picture,
    required this.value,
    required this.name,
    this.unit = '',
  });

  final String picture;
  final int? value;
  final String unit;
  final String name;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 78,
    child: Surface(
      margin: 2,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ArtImage(picture, height: 38),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CountUp(
                    from: 0,
                    value: value ?? 0,
                    builder: (context, text) => Label(
                      value == null ? '–' : '$text$unit',
                      size: 27,
                      weight: FontWeight.w700,
                      color: Palette.goldLight,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Label(name, size: 14, color: Palette.parchment),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
