import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../game/chess_model.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/chess_board.dart';
import '../widgets/coach_avatar.dart';
import '../widgets/fx.dart';
import '../widgets/lettering.dart';

/// The side the player picks; null in [PlayerColor] terms means random.
enum ColorChoice { white, random, black }

/// The settings picked in the new game sheet.
typedef NewGameChoice = ({
  int level,
  ColorChoice color,
  bool coach,
  Offset? origin,
});

/// Pick the coach's strength, your colour and whether he coaches you.
class NewGameSheet extends StatefulWidget {
  const NewGameSheet({
    super.key,
    required this.levels,
    required this.level,
    required this.color,
    required this.coach,
    this.trophies = const {},
    this.abandons = false,
  });

  final List<ChessLevel> levels;
  final int level;
  final ColorChoice color;
  final bool coach;

  /// The strengths the player has beaten without help.
  final Set<int> trophies;

  /// Starting abandons the unfinished game.
  final bool abandons;

  @override
  State<NewGameSheet> createState() => _NewGameSheetState();
}

class _NewGameSheetState extends State<NewGameSheet> {
  late int _level = widget.level.clamp(0, widget.levels.length - 1);
  late ColorChoice _color = widget.color;
  late bool _coach = widget.coach;
  PageController? _controller;

  PageController get _pages => _controller!;

  /// One card per page, sized so the neighbours peek in at any width.
  PageController _pagesFor(double width) {
    final fraction = ((_LevelCard.height / _LevelCard.aspect + 16) / width)
        .clamp(0.2, 1.0);
    final old = _controller;
    if (old != null && (old.viewportFraction - fraction).abs() < 0.01) {
      return old;
    }
    final page = old != null && old.hasClients
        ? (old.page ?? _level.toDouble()).round()
        : _level;
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    return _controller = PageController(
      viewportFraction: fraction,
      initialPage: page,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _go(int index) {
    _pages.animateToPage(
      index,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final levels = widget.levels;
    return Panel(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 20),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 44),
              child: TitleText('How strong should I play?', size: 27),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: _LevelCard.height + 8,
              child: Row(
                children: [
                  StepArrow(
                    icon: FluentIcons.chevron_left_24_regular,
                    onTap: _level > 0 ? () => _go(_level - 1) : null,
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final pages = _pagesFor(box.maxWidth);
                        return PageView.builder(
                          controller: pages,
                          itemCount: levels.length,
                          onPageChanged: (i) => setState(() => _level = i),
                          itemBuilder: (context, i) => AnimatedBuilder(
                            animation: pages,
                            builder: (context, child) {
                              final page =
                                  pages.hasClients &&
                                      pages.position.haveDimensions
                                  ? pages.page ?? _level.toDouble()
                                  : _level.toDouble();
                              final d = (page - i).abs().clamp(0.0, 1.0);
                              return Opacity(
                                opacity: 1 - d * 0.45,
                                child: Transform.scale(
                                  scale: 1 - d * 0.12,
                                  child: child,
                                ),
                              );
                            },
                            child: GestureDetector(
                              onTap: () => _go(i),
                              child: Center(
                                child: _LevelCard(
                                  level: levels[i],
                                  count: levels.length,
                                  selected: i == _level,
                                  beaten: widget.trophies.contains(
                                    levels[i].index,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  StepArrow(
                    icon: FluentIcons.chevron_right_24_regular,
                    onTap: _level < levels.length - 1
                        ? () => _go(_level + 1)
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  levels[_level].description,
                  key: ValueKey(_level),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Typo.body(13, color: Palette.parchment),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      for (final choice in ColorChoice.values) ...[
                        Expanded(
                          child: _ColorTile(
                            choice: choice,
                            selected: _color == choice,
                            onTap: () => setState(() => _color = choice),
                          ),
                        ),
                        if (choice != ColorChoice.values.last)
                          const SizedBox(width: 10),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  _CoachToggle(
                    value: _coach,
                    onChanged: (v) => setState(() => _coach = v),
                  ),
                  const SizedBox(height: 16),
                  Builder(
                    builder: (context) => SizedBox(
                      width: double.infinity,
                      child: Center(
                        child: GameButton.play(
                          onPressed: () {
                            final box =
                                context.findRenderObject() as RenderBox?;
                            Navigator.of(context).pop<NewGameChoice>((
                              level: levels[_level].index,
                              color: _color,
                              coach: _coach,
                              origin: box?.localToGlobal(
                                box.size.center(Offset.zero),
                              ),
                            ));
                          },
                        ),
                      ),
                    ),
                  ),
                  if (widget.abandons) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Your unfinished game will be abandoned.',
                      style: Typo.body(12, color: Palette.muted),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A ‹ or › arrow beside a carousel.
class StepArrow extends StatelessWidget {
  const StepArrow({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.8,
      child: SizedBox(
        width: 36,
        height: 64,
        child: Icon(
          icon,
          size: 34,
          color: onTap == null
              ? Palette.muted.withValues(alpha: 0.3)
              : Palette.gold,
        ),
      ),
    );
  }
}

/// A level as a playing card: tinted in the level's colour, with a piece
/// from a pawn (Novice) up to the black king (Grandmaster).
class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.count,
    required this.selected,
    required this.beaten,
  });

  static const height = 190.0;

  /// Height over width.
  static const aspect = 1.42;

  final ChessLevel level;
  final int count;
  final bool selected;
  final bool beaten;

  static const _accents = [
    Color(0xFF7FD08A), // Novice: green
    Color(0xFF4FC7B5), // Beginner: teal
    Color(0xFF5AA9E6), // Casual: blue
    Color(0xFF8C8CF0), // Club player: indigo
    Color(0xFFC07CE8), // Advanced: violet
    Color(0xFFF08A5D), // Expert: orange
    Color(0xFFE5524B), // Master: red
    Color(0xFFFFC94A), // Grandmaster: gold
  ];

  static const _pieces = [
    (Side.white, Role.pawn),
    (Side.white, Role.knight),
    (Side.white, Role.bishop),
    (Side.white, Role.rook),
    (Side.white, Role.queen),
    (Side.white, Role.king),
    (Side.black, Role.queen),
    (Side.black, Role.king),
  ];

  static const _base = Color(0xFF14110D);

  static String _thousands(int n) => n.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );

  @override
  Widget build(BuildContext context) {
    final i = level.index.clamp(0, _accents.length - 1);
    final accent = _accents[i];
    final light = Color.lerp(accent, Palette.ivory, 0.35)!;
    final (side, role) = _pieces[i];
    const w = height / aspect;
    final radius = BorderRadius.circular(w * 0.08);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: w,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(_base, accent, 0.42)!,
            Color.lerp(_base, accent, 0.12)!,
            const Color(0xFF100D0A),
          ],
          stops: const [0, 0.5, 1],
        ),
        border: Border.all(
          color: selected ? accent : accent.withValues(alpha: 0.6),
          width: selected ? 2.2 : 1.4,
        ),
        boxShadow: [
          const BoxShadow(
            color: Color(0x88000000),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
          if (selected)
            BoxShadow(
              color: accent.withValues(alpha: 0.45),
              blurRadius: 24,
              spreadRadius: -2,
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            // Light pooling behind the piece.
            Align(
              alignment: const Alignment(0, -0.32),
              child: Container(
                width: w * 1.24,
                height: w * 1.24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accent.withValues(alpha: selected ? 0.6 : 0.4),
                      accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, -0.38),
              child: Image.asset(
                pieceAsset(side, role),
                width: w * 0.6,
                height: w * 0.6,
              ),
            ),
            if (beaten)
              Positioned(
                right: w * 0.05,
                top: w * 0.05,
                child: ArtImage(
                  'ui/trophy_${level.index + 1}',
                  height: w * 0.3,
                ),
              ),
            // Corner index, like a playing card.
            Positioned(
              left: w * 0.09,
              top: w * 0.05,
              child: Text(
                '${level.index + 1}',
                style: Typo.title(w * 0.24, color: light).copyWith(
                  height: 1,
                  shadows: const [
                    Shadow(color: Color(0xAA000000), blurRadius: 8),
                  ],
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.4),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: w * 0.07),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: GoldText(
                    level.name,
                    style: Typo.title(w * 0.19).copyWith(height: 1),
                  ),
                ),
              ),
            ),
            // Strength pips: one lit per level.
            Align(
              alignment: const Alignment(0, 0.64),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var k = 0; k < count; k++)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: w * 0.017),
                      child: Transform.rotate(
                        angle: pi / 4,
                        child: Container(
                          width: w * 0.058,
                          height: w * 0.058,
                          color: k <= level.index
                              ? light
                              : Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.86),
              child: Text(
                _thousands(level.rating),
                style: Typo.mono(
                  w * 0.1,
                  color: Palette.ivory,
                ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorTile extends StatelessWidget {
  const _ColorTile({
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  final ColorChoice choice;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = switch (choice) {
      ColorChoice.white => 'White',
      ColorChoice.random => 'Random',
      ColorChoice.black => 'Black',
    };
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected
              ? const Color(0xFF2E2617)
              : Colors.white.withValues(alpha: 0.025),
          border: Border.all(
            color: selected
                ? Palette.gold
                : Palette.goldDeep.withValues(alpha: 0.3),
            width: selected ? 1.3 : 0.8,
          ),
          boxShadow: [
            if (selected)
              BoxShadow(
                color: Palette.goldGlow,
                blurRadius: 18,
                spreadRadius: -4,
              ),
          ],
        ),
        child: Column(
          children: [
            SizedBox(
              height: 46,
              child: switch (choice) {
                ColorChoice.white => Image.asset(
                  pieceAsset(Side.white, Role.king),
                ),
                ColorChoice.black => Image.asset(
                  pieceAsset(Side.black, Role.king),
                ),
                ColorChoice.random => Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.translate(
                      offset: const Offset(-10, 0),
                      child: Transform.rotate(
                        angle: -0.15,
                        child: Image.asset(
                          pieceAsset(Side.white, Role.king),
                          height: 42,
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: const Offset(10, 3),
                      child: Transform.rotate(
                        angle: 0.15,
                        child: Image.asset(
                          pieceAsset(Side.black, Role.king),
                          height: 42,
                        ),
                      ),
                    ),
                  ],
                ),
              },
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Typo.body(
                13,
                color: selected ? Palette.ivory : Palette.muted,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoachToggle extends StatelessWidget {
  const _CoachToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => onChanged(!value),
      scale: 0.98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: value
              ? Palette.gold.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.02),
          border: Border.all(
            color: value
                ? Palette.gold.withValues(alpha: 0.6)
                : Palette.goldDeep.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Opacity(
              opacity: value ? 1 : 0.5,
              child: CoachAvatar(
                size: 38,
                mood: value ? CoachMood.happy : CoachMood.neutral,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value ? 'Coach me while we play' : 'No help this time',
                    style: Typo.body(
                      14,
                      color: Palette.ivory,
                      weight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    value
                        ? 'I grade your moves and stop you before a blunder.'
                        : 'A real game. We review it together afterwards.',
                    style: Typo.body(12, color: Palette.muted),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: Palette.onyx,
              activeTrackColor: Palette.gold,
            ),
          ],
        ),
      ),
    );
  }
}
