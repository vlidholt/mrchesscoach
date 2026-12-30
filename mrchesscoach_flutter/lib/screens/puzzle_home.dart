import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../client.dart';
import '../theme.dart';
import '../widgets/surface.dart';
import '../widgets/art.dart';
import '../widgets/buttons.dart';
import '../widgets/coach_avatar.dart';
import '../widgets/lettering.dart';
import '../widgets/motion.dart';
import '../widgets/stars.dart';
import 'first_time.dart';
import '../widgets/connection.dart';
import 'puzzle_screen.dart';

/// The puzzles: "Checkmate in 1, 2, 3, 4+" with their levels and one big Play
/// button, and below the daily puzzle, tactics and the player's mistakes.
class PuzzleHomeTab extends StatefulWidget {
  const PuzzleHomeTab({
    super.key,
    required this.onChanged,
    required this.onFirstGame,
  });

  /// The player learned the rules here and wants to play.
  final VoidCallback onFirstGame;

  /// Called after the player has been solving.
  final VoidCallback onChanged;

  @override
  State<PuzzleHomeTab> createState() => _PuzzleHomeTabState();
}

class _PuzzleHomeTabState extends State<PuzzleHomeTab> with BackOnline {
  /// Kept while the app runs, so that the page is there at once.
  static PuzzleHome? _last;
  static int? _chosen;

  PuzzleHome? _home = _last;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void backOnline() {
    if (_failed) _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final home = _last = await client.learn.puzzleHome();
      if (!mounted) return;
      setState(() {
        _home = home;
        _chosen ??= home.currentMateIn;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = _home == null);
    }
  }

  bool get _isNew =>
      _home!.dailyStreak == 0 && _home!.ladders.every((l) => l.totalStars == 0);

  MateLadder get _ladder => _home!.ladders.firstWhere(
    (ladder) => ladder.mateIn == _chosen,
    orElse: () => _home!.ladders.first,
  );

  Future<void> _open(PuzzleSource source) async {
    if (_isNew) {
      final first = await askAboutRules(context);
      if (!mounted) return;
      if (first == FirstTime.firstGame) return widget.onFirstGame();
      if (first == FirstTime.notNow) return;
    }
    await openPuzzle(context, source);
    if (!mounted) return;
    widget.onChanged();
    await _load();
  }

  Future<void> _pickLevel() async {
    final ladder = _ladder;
    final level = await showDialog<int>(
      context: context,
      barrierColor: Palette.veil,
      builder: (_) => LevelsDialog(ladder: ladder),
    );
    if (level != null) await _open(MateLevel(ladder.mateIn, level));
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CoachAvatar(size: 90, mood: CoachMood.surprised),
            const SizedBox(height: 16),
            Text('I cannot reach the club right now.', style: Typo.body(16)),
            const SizedBox(height: 16),
            GoldButton(label: 'Try again', onPressed: _load),
          ],
        ),
      );
    }
    if (_home == null) {
      return const Center(child: CoachThinking(label: 'Setting up the board'));
    }
    return LayoutBuilder(
      builder: (context, c) =>
          c.maxWidth > c.maxHeight * 1.1 ? _wide(c.biggest) : _tall(c.biggest),
    );
  }

  Widget _tall(Size size) {
    final scale = min(
      size.width / 375,
      size.height / 545,
    ).clamp(0.8, 1.75).toDouble();
    return Center(
      child: SizedBox(
        width: min(size.width - 28, 360 * scale),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TitleText('Checkmate in …', size: 34 * scale),
            _ladders(scale, 2),
            _play(scale),
            _others(scale),
          ],
        ),
      ),
    );
  }

  Widget _wide(Size size) {
    final scale = min(
      size.width / 860,
      size.height / 470,
    ).clamp(0.62, 1.4).toDouble();
    return Center(
      child: SizedBox(
        width: 800 * scale,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TitleText('Checkmate in …', size: 38 * scale),
            _ladders(scale * 1.12, 4),
            SizedBox(width: 360 * scale, child: _play(scale)),
            SizedBox(width: 560 * scale, child: _others(scale)),
          ],
        ),
      ),
    );
  }

  Widget _ladders(double scale, int columns) {
    final ladders = _home!.ladders;
    final gap = 10 * scale;
    Widget card(int i) => Expanded(
      child: PopIn(
        delay: Duration(milliseconds: 60 * i),
        from: 0.7,
        child: _LadderCard(
          ladder: ladders[i],
          chosen: ladders[i].mateIn == _ladder.mateIn,
          scale: scale,
          onPressed: () => setState(() => _chosen = ladders[i].mateIn),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < ladders.length; row += columns) ...[
          if (row > 0) SizedBox(height: gap),
          Row(
            children: [
              for (
                var i = row;
                i < min(row + columns, ladders.length);
                i++
              ) ...[if (i > row) SizedBox(width: gap), card(i)],
            ],
          ),
        ],
      ],
    );
  }

  Widget _play(double scale) {
    final ladder = _ladder;
    final level = min(ladder.nextLevel, ladder.levels);
    return Row(
      children: [
        Expanded(
          child: GameButton.play(
            label: 'Play level $level',
            width: double.infinity,
            height: 64 * scale,
            onPressed: () => _open(MateLevel(ladder.mateIn, level)),
          ),
        ),
        SizedBox(width: 8 * scale),
        RoundButton(
          label: 'All levels',
          icon: FluentIcons.grid_24_filled,
          size: 58 * scale,
          onPressed: _pickLevel,
        ),
      ],
    );
  }

  Widget _others(double scale) {
    final home = _home!;
    return Row(
      children: [
        Expanded(
          child: _Tile(
            name: 'Daily puzzle',
            art: 'ui/daily',
            icon: FluentIcons.calendar_star_24_filled,
            scale: scale,
            detail: home.dailyStars == null
                ? (home.dailyStreak > 0
                      ? '${home.dailyStreak} days in a row'
                      : 'New today')
                : null,
            stars: home.dailyStars,
            glows: home.dailyStars == null,
            onPressed: () => _open(const DailyPuzzle()),
          ),
        ),
        SizedBox(width: 8 * scale),
        Expanded(
          child: _Tile(
            name: 'Tactics',
            art: 'ui/tactics',
            icon: FluentIcons.flash_24_filled,
            scale: scale,
            detail: 'Rating ${home.puzzleRating}',
            onPressed: () => _open(const PuzzleSet('mixed', 'Tactics')),
          ),
        ),
        SizedBox(width: 8 * scale),
        Expanded(
          child: _Tile(
            name: 'Your mistakes',
            art: 'ui/mistakes',
            icon: FluentIcons.wrench_24_filled,
            scale: scale,
            detail: home.mistakesToReview == 0
                ? 'None to fix'
                : '${home.mistakesToReview} to fix',
            onPressed: () =>
                _open(const PuzzleSet(mistakesSetKey, 'Your mistakes')),
          ),
        ),
      ],
    );
  }
}

class _LadderCard extends StatelessWidget {
  const _LadderCard({
    required this.ladder,
    required this.chosen,
    required this.scale,
    required this.onPressed,
  });

  final MateLadder ladder;
  final bool chosen;
  final double scale;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final moves = ladder.mateIn >= 4 ? '4+' : '${ladder.mateIn}';
    return PressButton(
      label: 'Checkmate in $moves',
      selected: chosen,
      onPressed: onPressed,
      builder: (context, pressed) => SizedBox(
        height: 104 * scale,
        child: Surface(
          chosen: chosen,

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ArtImage(
                    'ui/mate_${min(ladder.mateIn, 4)}',
                    height: 54 * scale,
                  ),
                  SizedBox(width: 10 * scale),
                  TitleText(
                    moves,
                    size: 46 * scale,
                    color: chosen ? Palette.goldBright : Palette.ivory,
                  ),
                ],
              ),
              SizedBox(height: 5 * scale),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Star(size: 15 * scale),
                  SizedBox(width: 5 * scale),
                  Label(
                    '${ladder.totalStars}',
                    size: 14.5 * scale,
                    color: Palette.parchment,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.name,
    required this.art,
    required this.icon,
    required this.scale,
    required this.onPressed,
    this.detail,
    this.stars,
    this.glows = false,
  });

  final String name;
  final String art;

  /// Shown until [art] exists.
  final IconData icon;
  final double scale;
  final VoidCallback onPressed;
  final String? detail;
  final int? stars;
  final bool glows;

  @override
  Widget build(BuildContext context) => PressButton(
    label: name,
    onPressed: onPressed,
    builder: (context, pressed) => SizedBox(
      height: 112 * scale,
      child: Surface(
        margin: 4 * scale,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ArtImage.orElse(
              art,
              height: 40 * scale,
              child: Icon(icon, size: 32 * scale, color: Palette.goldBright),
            ),
            SizedBox(height: 7 * scale),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Label(name, size: 15.5 * scale),
            ),
            SizedBox(height: 6 * scale),
            SizedBox(
              height: 15 * scale,
              child: stars == null
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Label(
                        detail ?? '',
                        size: 13 * scale,
                        color: glows ? Palette.goldBright : Palette.parchment,
                      ),
                    )
                  : StarRow(stars: stars!, size: 14 * scale),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The levels of one ladder, as numbered stones with their stars, a chapter at
/// a time.
class LevelsDialog extends StatefulWidget {
  const LevelsDialog({super.key, required this.ladder});

  final MateLadder ladder;

  @override
  State<LevelsDialog> createState() => _LevelsDialogState();
}

class _LevelsDialogState extends State<LevelsDialog> {
  static const _cell = 66.0, _row = 74.0, _height = 380.0;
  static const _chapters = ['Easy', 'Medium', 'Hard', 'Expert'];

  late int _chapter =
      (min(widget.ladder.nextLevel, widget.ladder.levels) - 1) ~/
      widget.ladder.chapterLevels;

  final _scrolls = <int, ScrollController>{};

  @override
  void dispose() {
    for (final scroll in _scrolls.values) {
      scroll.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ladder = widget.ladder;
    final moves = ladder.mateIn >= 4 ? '4+' : '${ladder.mateIn}';
    final height = min(_height, MediaQuery.sizeOf(context).height * 0.5);
    return PaperDialog(
      title: 'Checkmate in $moves',
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Segments(
            labels: _chapters,
            index: _chapter,
            onChanged: (i) => setState(() => _chapter = i),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: height,
            child: LayoutBuilder(
              builder: (context, c) => _grid(ladder, c.maxWidth, height),
            ),
          ),
        ],
      ),
    );
  }

  Widget _grid(MateLadder ladder, double width, double height) {
    final before = _chapter * ladder.chapterLevels;
    final columns = (width / _cell).floor().clamp(3, 8);
    final rows = (ladder.chapterLevels / columns).ceil();
    int stars(int level) => level >= 1 && level <= ladder.stars.length
        ? ladder.stars[level - 1]
        : 0;
    // Where to go on in this chapter.
    var next = ladder.nextLevel;
    if (next <= before || next > before + ladder.chapterLevels) {
      next = before + 1;
      while (stars(next) > 0) {
        next++;
      }
    }
    return GridView.builder(
      key: ValueKey(_chapter),
      controller: _scrolls[_chapter] ??= ScrollController(
        initialScrollOffset:
            (((next - before - 1) ~/ columns) * _row - height / 3)
                .clamp(0, max(0, rows * _row - height))
                .toDouble(),
      ),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisExtent: _row,
      ),
      itemCount: ladder.chapterLevels,
      itemBuilder: (context, i) {
        final level = before + i + 1;
        return _LevelStone(
          level: level,
          stars: stars(level),
          next: level == next,
          // The first of a chapter, solved ones, and what follows them.
          open: i == 0 || stars(level) > 0 || stars(level - 1) > 0,
        );
      },
    );
  }
}

class _LevelStone extends StatelessWidget {
  const _LevelStone({
    required this.level,
    required this.stars,
    required this.next,
    required this.open,
  });

  final int level;
  final int stars;
  final bool next;

  /// Solved, or the next one. The others open one after the other.
  final bool open;

  @override
  Widget build(BuildContext context) => PressButton(
    label: open ? 'Level $level, $stars stars' : 'Level $level, still closed',
    onPressed: open ? () => Navigator.of(context).pop(level) : null,
    builder: (context, pressed) => Center(
      child: SizedBox(
        width: 58,
        height: 62,
        child: Opacity(
          opacity: open ? 1 : 0.45,
          child: Surface(
            chosen: next,

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Label(
                  '$level',
                  size: level > 999 ? 17 : 20,
                  weight: FontWeight.w700,
                ),
                const SizedBox(height: 5),
                SizedBox(
                  height: 11,
                  child: stars > 0 ? StarRow(stars: stars, size: 11) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
