import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart';

import '../game/chess_model.dart';
import '../theme.dart';
import '../widgets/surface.dart';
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
  PageController _pagesFor(double width, double card) {
    final fraction = ((card * _LevelCard.shape + 10) / width).clamp(0.2, 1.0);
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
    final size = MediaQuery.sizeOf(context);
    final low = size.height < 480;
    final card = low
        ? 170.0
        : ((size.height - 420) * 0.9).clamp(176.0, 236.0).toDouble();
    return Panel(
      padding: const EdgeInsets.fromLTRB(6, 18, 6, 18),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 48),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: TitleText('How strong should I be?', size: 26),
              ),
            ),
            const SizedBox(height: 12),
            if (low)
              Row(
                children: [
                  Expanded(child: _strengths(card)),
                  Expanded(child: _choices(tile: 78)),
                ],
              )
            else ...[
              _strengths(card),
              const SizedBox(height: 14),
              _choices(tile: 88),
            ],
          ],
        ),
      ),
    );
  }

  Widget _strengths(double card) {
    final levels = widget.levels;
    final level = levels[_level];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: card + 12,
          child: Row(
            children: [
              StepArrow(
                icon: FluentIcons.chevron_left_24_filled,
                onTap: _level > 0 ? () => _go(_level - 1) : null,
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final pages = _pagesFor(box.maxWidth, card);
                    return ShaderMask(
                      // The neighbours fade out at the edges.
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (rect) => const LinearGradient(
                        colors: [
                          Color(0x00000000),
                          Color(0xFF000000),
                          Color(0xFF000000),
                          Color(0x00000000),
                        ],
                        stops: [0, 0.14, 0.86, 1],
                      ).createShader(rect),
                      child: PageView.builder(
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
                              opacity: 1 - d * 0.4,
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
                                height: card,
                                selected: i == _level,
                                beaten: widget.trophies.contains(
                                  levels[i].index,
                                ),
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
                icon: FluentIcons.chevron_right_24_filled,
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
          child: Text(
            level.description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Typo.body(15, color: Palette.parchment),
          ),
        ),
      ],
    );
  }

  Widget _choices({required double tile}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (final choice in ColorChoice.values) ...[
              if (choice != ColorChoice.values.first) const SizedBox(width: 8),
              Expanded(
                child: _ColorTile(
                  choice: choice,
                  selected: _color == choice,
                  height: tile,
                  onTap: () => setState(() => _color = choice),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        _CoachToggle(
          value: _coach,
          onChanged: (v) => setState(() => _coach = v),
        ),
        const SizedBox(height: 14),
        Builder(
          builder: (context) => GameButton.play(
            onPressed: () {
              Navigator.of(context).pop<NewGameChoice>((
                level: widget.levels[_level].index,
                color: _color,
                coach: _coach,
                origin: middleOf(context),
              ));
            },
          ),
        ),
        if (widget.abandons) ...[
          const SizedBox(height: 6),
          Text(
            'This ends your unfinished game.',
            style: Typo.body(14, color: Palette.parchment),
          ),
        ],
      ],
    ),
  );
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

/// A strength of the coach and the trophy for beating it.
class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.selected,
    required this.beaten,
    required this.height,
  });

  /// Width over height.
  static const shape = 0.7;

  final ChessLevel level;
  final bool selected;
  final bool beaten;
  final double height;

  /// Every strength has a colour of its own, from a friendly green to gold.
  static const _colors = [
    Color(0xFF7FD08A),
    Color(0xFF4FC7B5),
    Color(0xFF5AA9E6),
    Color(0xFF8C8CF0),
    Color(0xFFC07CE8),
    Color(0xFFF08A5D),
    Color(0xFFE5524B),
    Color(0xFFFFC94A),
  ];

  static String _thousands(int n) => n.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );

  @override
  Widget build(BuildContext context) {
    final color = _colors[level.index.clamp(0, _colors.length - 1)];
    Color shade(double strength) =>
        Color.lerp(const Color(0xFF17130F), color, strength)!;
    return SizedBox(
      width: height * shape,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: selected
                    ? [shade(0.56), shade(0.20)]
                    : [shade(0.42), shade(0.14)],
              ),
              shape: softShape(
                16,
                edge: color.withValues(alpha: selected ? 1 : 0.4),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // Light behind the trophy, or gold drowns in warm colours.
                      SizedBox.square(
                        dimension: height * 0.66,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              colors: [
                                Color.lerp(
                                  color,
                                  Colors.white,
                                  0.45,
                                )!.withValues(alpha: selected ? 0.6 : 0.28),
                                color.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      ArtImage(
                        'ui/trophy_${level.index + 1}',
                        height: height * 0.54,
                      ),
                    ],
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Label(level.name, size: height * 0.115),
                ),
                SizedBox(height: height * 0.04),
                Label(
                  _thousands(level.rating),
                  size: height * 0.092,
                  color: Color.lerp(color, Palette.ivory, 0.45)!,
                ),
                SizedBox(height: height * 0.035),
              ],
            ),
          ),
          if (beaten)
            Positioned(
              top: -4,
              right: -4,
              child: ArtImage('ui/check', width: height * 0.2),
            ),
        ],
      ),
    );
  }
}

class _ColorTile extends StatelessWidget {
  const _ColorTile({
    required this.choice,
    required this.selected,
    required this.height,
    required this.onTap,
  });

  final ColorChoice choice;
  final bool selected;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = switch (choice) {
      ColorChoice.white => 'White',
      ColorChoice.random => 'Random',
      ColorChoice.black => 'Black',
    };
    Widget king(Side side, {double turn = 0, Offset shift = Offset.zero}) =>
        Transform.translate(
          offset: shift,
          child: Transform.rotate(
            angle: turn,
            child: Image.asset(
              pieceAsset(side, Role.king),
              height: height * 0.52,
            ),
          ),
        );
    return PressButton(
      label: label,
      selected: selected,
      onPressed: onTap,
      builder: (context, pressed) => SizedBox(
        height: height,
        child: Surface(
          chosen: selected,
          margin: 2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  // Black has light behind him, or he would be lost.
                  if (choice != ColorChoice.white)
                    Transform.translate(
                      offset: choice == ColorChoice.random
                          ? Offset(height * 0.13, 0)
                          : Offset.zero,
                      child: ArtImage('ui/glow_soft', height: height * 0.55),
                    ),
                  ...switch (choice) {
                    ColorChoice.white => [king(Side.white)],
                    ColorChoice.black => [king(Side.black)],
                    ColorChoice.random => [
                      king(
                        Side.white,
                        turn: -0.14,
                        shift: Offset(-height * 0.13, 0),
                      ),
                      king(
                        Side.black,
                        turn: 0.14,
                        shift: Offset(height * 0.13, height * 0.03),
                      ),
                    ],
                  },
                ],
              ),
              SizedBox(height: height * 0.05),
              Label(
                label,
                size: 15,
                color: selected ? Palette.goldLight : Palette.parchment,
              ),
            ],
          ),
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
  Widget build(BuildContext context) => PressButton(
    label: 'Coach me while we play',
    selected: value,
    onPressed: () => onChanged(!value),
    builder: (context, pressed) => SizedBox(
      height: 74,
      child: Surface(
        margin: 2,
        child: Row(
          children: [
            const SizedBox(width: 4),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: value ? 1 : 0.55,
              child: CoachAvatar(
                size: 50,
                lively: true,
                mood: value ? CoachMood.happy : CoachMood.neutral,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value ? 'Coach me' : 'No coaching',
                    style: Typo.plain(17, color: Palette.paper),
                  ),
                  Text(
                    value ? 'I stop you at mistakes.' : 'Just you and me.',
                    style: Typo.body(13.5, color: Palette.parchment),
                  ),
                ],
              ),
            ),
            IgnorePointer(
              child: OnOff(
                label: 'Coach me',
                value: value,
                onChanged: onChanged,
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    ),
  );
}
