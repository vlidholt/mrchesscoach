import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/buttons.dart';
import '../widgets/fx.dart';
import '../widgets/logo_reveal.dart';
import '../widgets/motion.dart';

/// The first page: the logo, the coach, and the ways to play.
class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.active,
    required this.activeLevel,
    required this.starting,
    required this.matches,
    required this.onContinue,
    required this.onNewGame,
    required this.onFriend,
    required this.onQuickMatch,
    required this.onMatch,
  });

  /// The unfinished game against the coach.
  final ChessGame? active;
  final ChessLevel? activeLevel;
  final bool starting;

  /// Running games against other players, the most urgent first.
  final List<MatchView> matches;

  final void Function(Offset? origin) onContinue;
  final VoidCallback onNewGame;
  final VoidCallback onFriend;
  final VoidCallback onQuickMatch;
  final void Function(MatchView match) onMatch;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final wide = c.maxWidth > c.maxHeight * 1.1;
      return wide ? _wide(context, c.biggest) : _tall(context, c.biggest);
    },
  );

  Widget _tall(BuildContext context, Size size) {
    final big = size.width >= Breakpoints.tablet;
    final scale = big
        ? 1.3
        : (size.height / 600).clamp(0.78, 1.0) *
              (size.width / 375).clamp(0.85, 1.0);
    final logo = min(size.width * 0.56, size.height * 0.27);
    return Column(
      children: [
        SizedBox(height: size.height * 0.01),
        PopIn(from: 0.8, child: GameLogo(width: logo)),
        Expanded(
          child: Transform.translate(
            offset: Offset(0, -size.height * 0.02),
            child: const CoachHero(),
          ),
        ),
        SizedBox(
          width: min(size.width - 32, 340 * scale),
          child: _ways(context, scale),
        ),
        SizedBox(height: 14 * scale),
      ],
    );
  }

  Widget _wide(BuildContext context, Size size) {
    final scale = (size.height / 560).clamp(0.62, 1.3);
    final buttons = min(size.width * 0.42, 350 * scale);
    final logo = min(buttons * 1.05, size.height * 0.36 / LogoReveal.shape);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1280),
        child: Row(
          children: [
            SizedBox(width: size.width * 0.03),
            const Expanded(child: CoachHero()),
            SizedBox(
              width: max(buttons, logo),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PopIn(from: 0.8, child: GameLogo(width: logo)),
                  SizedBox(height: size.height * 0.05),
                  SizedBox(width: buttons, child: _ways(context, scale)),
                ],
              ),
            ),
            SizedBox(width: size.width * 0.07),
          ],
        ),
      ),
    );
  }

  Widget _ways(BuildContext context, double scale) {
    final game = active;
    final gap = 10 * scale;
    final row = 54 * scale;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (matches.isNotEmpty) ...[
          _MatchBar(matches: matches, scale: scale, onOpen: onMatch),
          SizedBox(height: gap),
        ],
        PopIn(
          delay: const Duration(milliseconds: 120),
          child: Builder(
            builder: (context) => GameButton.play(
              label: game == null ? 'Play the coach' : 'Continue',
              width: double.infinity,
              height: 76 * scale,
              busy: starting,
              onPressed: game == null
                  ? onNewGame
                  : () {
                      final box = context.findRenderObject() as RenderBox?;
                      onContinue(box?.localToGlobal(box.size.center(.zero)));
                    },
            ),
          ),
        ),
        SizedBox(height: gap),
        if (game != null) ...[
          PopIn(
            delay: const Duration(milliseconds: 190),
            child: GameButton(
              label: 'New game',
              width: double.infinity,
              height: row,
              onPressed: starting ? null : onNewGame,
            ),
          ),
          SizedBox(height: gap),
        ],
        Row(
          children: [
            Expanded(
              child: PopIn(
                delay: const Duration(milliseconds: 260),
                child: GameButton(
                  label: 'Play a friend',
                  picture: 'ui/play_friend',
                  color: ButtonColor.dark,
                  width: double.infinity,
                  height: row,
                  onPressed: onFriend,
                ),
              ),
            ),
            SizedBox(width: gap),
            Expanded(
              child: PopIn(
                delay: const Duration(milliseconds: 330),
                child: GameButton(
                  label: 'Quick match',
                  picture: 'ui/quick_match',
                  color: ButtonColor.dark,
                  width: double.infinity,
                  height: row,
                  onPressed: onQuickMatch,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The running game that waits for the player, or how many there are.
class _MatchBar extends StatelessWidget {
  const _MatchBar({
    required this.matches,
    required this.scale,
    required this.onOpen,
  });

  final List<MatchView> matches;
  final double scale;
  final void Function(MatchView match) onOpen;

  @override
  Widget build(BuildContext context) {
    final match = matches.first;
    final mine = match.legalMoves.isNotEmpty;
    final name = match.opponent?.name;
    final text = name == null
        ? 'Waiting for your friend'
        : mine
        ? 'Your move against $name'
        : '$name is thinking';
    return PressButton(
      label: text,
      onPressed: () => onOpen(match),
      builder: (context, pressed) => SizedBox(
        height: 46 * scale,
        child: Plate(
          'ui/title_plate',
          scale: 46 * scale / 50,
          margin: 12 * scale,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (mine) ...[
                Breathing(
                  builder: (context, t, child) =>
                      Opacity(opacity: 0.55 + 0.45 * t, child: child),
                  child: Icon(
                    FluentIcons.circle_24_filled,
                    size: 11 * scale,
                    color: Palette.goldBright,
                  ),
                ),
                SizedBox(width: 8 * scale),
              ],
              Flexible(
                child: Text(
                  matches.length > 1 ? '$text  +${matches.length - 1}' : text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Typo.plain(16.5 * scale),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The coach in his armchair, in a pool of light.
class CoachHero extends StatelessWidget {
  const CoachHero({super.key});

  static const _still = Image(
    image: AssetImage('assets/images/coach/armchair.webp'),
    fit: BoxFit.contain,
    filterQuality: FilterQuality.medium,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final side = min(c.maxWidth * 0.94, c.maxHeight);
      return Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: c.maxHeight / 2 - side * 0.62,
            width: side * 1.24,
            height: side * 1.24,
            child: const LightRays(opacity: 0.16, rays: 14, speed: 0.02),
          ),
          Positioned(
            bottom: c.maxHeight / 2 - side * 0.5,
            child: Container(
              width: side * 0.86,
              height: side * 0.14,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(
                  Radius.elliptical(side, side * 0.14),
                ),
                gradient: RadialGradient(
                  colors: [
                    Palette.gold.withValues(alpha: 0.24),
                    Palette.gold.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Entrance(
            duration: const Duration(milliseconds: 900),
            offset: const Offset(0, 30),
            scale: 0.94,
            child: SizedBox.square(
              dimension: side,
              child: MediaQuery.disableAnimationsOf(context)
                  ? _still
                  // The film begins in the pose of the still.
                  : Image.asset(
                      'assets/images/coach/armchair_idle.webp',
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                      gaplessPlayback: true,
                      frameBuilder: (context, film, frame, _) =>
                          frame == null ? _still : film,
                    ),
            ),
          ),
        ],
      );
    },
  );
}
