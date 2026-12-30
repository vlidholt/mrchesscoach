import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../client.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/buttons.dart';
import '../widgets/coach_avatar.dart';
import '../widgets/connection.dart';
import '../widgets/fx.dart';
import '../widgets/lettering.dart';
import '../widgets/motion.dart';
import '../widgets/opposite.dart';
import '../widgets/puzzle_hero.dart';
import 'first_time.dart';
import 'puzzle_screen.dart';

/// The names of the difficulties, by their number on the server.
const puzzleDifficulties = ['Easy', 'Medium', 'Hard', 'Expert'];

/// The checkmate puzzles: a difficulty, and its levels one after the other.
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
        _chosen ??= home.difficulty;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = _home == null);
    }
  }

  bool get _isNew => _home!.sagas.every((s) => s.stars.isEmpty);

  PuzzleSaga get _saga => _home!.sagas[_chosen ?? _home!.difficulty];

  bool get _finished => _saga.nextLevel > _saga.levels;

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

  Future<void> _play() => _open(PuzzleLevel(_saga.difficulty));

  Future<void> _playSkipped(int level) {
    final others = _saga.skipped.where((l) => l != level);
    return _open(
      PuzzleLevel(
        _saga.difficulty,
        level: level,
        // The ones after it first, then those before.
        then: [
          ...others.where((l) => l > level),
          ...others.where((l) => l < level),
        ],
      ),
    );
  }

  Future<void> _pickSkipped() async {
    final skipped = _saga.skipped;
    final level = skipped.length == 1
        ? skipped.first
        : await showDialog<int>(
            context: context,
            barrierColor: Palette.veil,
            builder: (_) => _SkippedDialog(levels: skipped),
          );
    if (level != null && mounted) await _playSkipped(level);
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
            Text('I cannot find my puzzles right now.', style: Typo.body(16)),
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

  static const _controlsHeight = 44.0 + 8 + SagaPath.height + 2 + 54 + 6 + 64;

  /// Phones and upright tablets: he sits above the controls. On phones the
  /// logo is at the top left, and the lobby puts its numbers at the right.
  Widget _tall(Size size) {
    final big = size.width >= Breakpoints.tablet;
    final scale = big
        ? 1.35
        : (size.height / 620).clamp(0.78, 1.0) *
              (size.width / 375).clamp(0.85, 1.0);
    final controls = (_controlsHeight + 14 + 8) * scale;
    const seen = PuzzleHero.bottom - PuzzleHero.top;
    final widest = (size.width - 8) / PuzzleHero.width;
    final air = 14 * scale;
    final shape = PuzzleLogo.shape;
    final double table, logo;
    if (big) {
      logo = min(size.width * 0.40, size.height * 0.23 / shape);
      table = min(widest, (size.height - controls - logo * shape - air) / seen);
    } else {
      table = min(widest, (size.height - controls - 14) / seen);
      // At the left, above his hair or beside it, whichever is larger.
      final above = size.height - controls - seen * table - air - 6;
      final beside = size.width / 2 - PuzzleHero.head * table / 2 - 14 - 8;
      logo = max(min(size.width * 0.46, above / shape), beside);
    }
    final free = size.height - controls - seen * table - logo * shape;
    final top = size.height - controls - PuzzleHero.bottom * table;
    final face = PuzzleHero.face * table;
    final left = size.width / 2 - face.dx;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Library.tall(
          behind: Offset(left, top) + face,
          width: size.width * 1.5,
        ),
        Positioned(left: left, top: top, child: _seat(table)),
        Positioned(
          left: big ? null : 14,
          top: big ? max(0, (free - air) * 0.5) : 6,
          child: PopIn(from: 0.8, child: PuzzleLogo(width: logo)),
        ),
        Positioned(
          bottom: 14 * scale,
          width: min(size.width - 32, 360 * scale),
          child: _controls(scale),
        ),
      ],
    );
  }

  /// Everything else: he fills the height, the logo and controls beside him.
  Widget _wide(Size size) {
    final scale = (size.height / 600).clamp(0.6, 1.3);
    final column = min(size.width * 0.38, 370 * scale);
    final shape = PuzzleLogo.shape;
    final left = size.height - (_controlsHeight + 50) * scale;
    final logo = min(column * 0.86, left / shape).clamp(60.0, 420.0);
    final gap = size.width * 0.05;
    final table = min(
      size.height / (0.96 - PuzzleHero.top),
      size.width - column - gap * 1.6,
    );
    final whole = table + gap * 0.6 + column;
    final start = max(0.0, (size.width - whole) / 2);
    final x = start;
    final room = size.height - table * 0.95;
    final top = max(room * 0.6 - PuzzleHero.top * table * 0.4, room);
    final face = Offset(x, top) + PuzzleHero.face * table;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Library.wide(
          behind: face,
          width: max((size.width - face.dx) * 2, size.height * 1.9),
        ),
        Positioned(left: x, top: top, child: _seat(table)),
        Positioned(
          left: start + whole - column,
          top: 0,
          bottom: 0,
          width: column,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PopIn(from: 0.8, child: PuzzleLogo(width: logo)),
              SizedBox(height: 22 * scale),
              _controls(scale),
            ],
          ),
        ),
      ],
    );
  }

  Widget _seat(double size) => Entrance(
    duration: const Duration(milliseconds: 900),
    offset: const Offset(0, 24),
    scale: 0.95,
    child: PuzzleHero(size: size),
  );

  Widget _controls(double scale) {
    final saga = _saga;
    final skipped = saga.skipped.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Segments(
          labels: puzzleDifficulties,
          index: saga.difficulty,
          height: 44 * scale,
          onChanged: (i) => setState(() => _chosen = i),
        ),
        SizedBox(height: 8 * scale),
        SagaPath(
          key: ValueKey(saga.difficulty),
          next: saga.nextLevel,
          levels: saga.levels,
          stars: saga.stars,
          skipped: saga.skipped.toSet(),
          scale: scale,
          onNext: _play,
          onSkipped: _playSkipped,
        ),
        SizedBox(height: 2 * scale),
        SizedBox(
          height: 54 * scale,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ArtImage('ui/checkmate', height: 54 * scale),
                SizedBox(width: 10 * scale),
                TitleText(
                  _finished
                      ? 'All levels played'
                      : 'Checkmate in ${saga.nextMateIn}',
                  size: 27 * scale,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 6 * scale),
        Row(
          children: [
            Expanded(
              child: _finished && skipped == 0
                  ? GameButton.play(
                      label: 'Well done!',
                      width: double.infinity,
                      height: 64 * scale,
                      onPressed: null,
                    )
                  : GameButton.play(
                      label: _finished
                          ? 'Play the skipped'
                          : 'Play level ${saga.nextLevel}',
                      width: double.infinity,
                      height: 64 * scale,
                      onPressed: _finished ? _pickSkipped : _play,
                    ),
            ),
            if (skipped > 0 && !_finished) ...[
              SizedBox(width: 10 * scale),
              GameButton(
                label: '$skipped skipped',
                color: ButtonColor.dark,
                width: 116 * scale,
                height: 64 * scale,
                onPressed: _pickSkipped,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// The levels that wait for another try.
class _SkippedDialog extends StatelessWidget {
  const _SkippedDialog({required this.levels});

  final List<int> levels;

  @override
  Widget build(BuildContext context) => PaperDialog(
    title: 'Skipped levels',
    width: 380,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.5,
      ),
      child: SingleChildScrollView(
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final level in levels)
              LevelStone(
                level: level,
                skipped: true,
                scale: 1.15,
                onPressed: () => Navigator.of(context).pop(level),
              ),
          ],
        ),
      ),
    ),
  );
}
