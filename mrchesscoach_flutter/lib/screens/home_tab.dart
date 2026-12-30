import 'dart:math';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../theme.dart';
import '../widgets/surface.dart';
import '../widgets/buttons.dart';
import '../widgets/fx.dart';
import '../widgets/logo_reveal.dart';
import '../widgets/motion.dart';
import '../widgets/opposite.dart';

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

  final VoidCallback onContinue;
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

  /// Phones and upright tablets: he sits above the buttons, which stand on the
  /// near edge of the table. On phones the logo is at the top left, and the
  /// lobby puts its numbers at the right.
  Widget _tall(BuildContext context, Size size) {
    final big = size.width >= Breakpoints.tablet;
    final scale = big
        ? 1.35
        : (size.height / 620).clamp(0.78, 1.0) *
              (size.width / 375).clamp(0.85, 1.0);
    final ways = _waysHeight(scale) + 14 * scale;
    const seen = Opposite.boardBottom - Opposite.top;
    // The table may be cut off at the sides, the board may not.
    final widest = (size.width - 12) / Opposite.boardWidth;
    // Room between the logo and his hair.
    final air = 20 * scale;
    final double table, logo;
    if (big) {
      logo = min(size.width * 0.42, size.height * 0.185 / LogoReveal.shape);
      table = min(
        widest,
        (size.height - ways - logo * LogoReveal.shape - air) / seen,
      );
    } else {
      table = min(widest, (size.height - ways - 14) / seen);
      // At the left, above his hair or beside it, whichever is larger.
      final above = size.height - ways - seen * table - air - 6;
      final beside = size.width / 2 - Opposite.head * table / 2 - 14 - 12;
      logo = max(min(size.width * 0.52, above / LogoReveal.shape), beside);
    }
    final left = size.height - ways - seen * table - logo * LogoReveal.shape;
    final top = size.height - ways - Opposite.boardBottom * table - 4 * scale;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Library.tall(
          behind: Offset(size.width / 2, top + Opposite.face * table),
          width: size.width * 1.5,
        ),
        Positioned(
          left: (size.width - table) / 2,
          top: top,
          child: _Seat(size: table),
        ),
        Positioned(
          left: big ? null : 14,
          top: big ? max(0, (left - air) * 0.5) : 6,
          child: PopIn(from: 0.8, child: GameLogo(width: logo)),
        ),
        Positioned(
          bottom: 14 * scale,
          width: min(size.width - 32, 340 * scale),
          child: _ways(context, scale),
        ),
      ],
    );
  }

  /// Everything else: he fills the height, the logo and buttons beside him.
  Widget _wide(BuildContext context, Size size) {
    final scale = (size.height / 560).clamp(0.62, 1.3);
    final buttons = min(size.width * 0.36, 350 * scale);
    final logo = min(buttons * 1.05, size.height * 0.36 / LogoReveal.shape);
    final column = max(buttons, logo);
    final gap = size.width * 0.05;
    final table = min(
      size.height / (0.98 - Opposite.top),
      (size.width - column - gap * 1.6) / (Opposite.boardWidth + 0.14),
    );
    // Both together in the middle.
    final whole = table * (Opposite.boardWidth + 0.12) + gap + column;
    final left = max(0.0, (size.width - whole) / 2);
    final room = size.height - table * 0.97;
    final top = max(room * 0.6 - Opposite.top * table * 0.4, room);
    final x = left - table * (0.96 - Opposite.boardWidth) / 2;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Library.wide(
          behind: Offset(x + table / 2, top + Opposite.face * table),
          width: max((size.width - x - table / 2) * 2, size.height * 1.9),
        ),
        Positioned(
          left: x,
          top: top,
          child: _Seat(size: table),
        ),
        Positioned(
          left: left + whole - column,
          top: 0,
          bottom: 0,
          width: column,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PopIn(from: 0.8, child: GameLogo(width: logo)),
              SizedBox(height: size.height * 0.05),
              SizedBox(width: buttons, child: _ways(context, scale)),
            ],
          ),
        ),
      ],
    );
  }

  double _waysHeight(double scale) =>
      (64 + 10 + 50 + (active == null ? 0 : 60) + (matches.isEmpty ? 0 : 56)) *
      scale;

  Widget _ways(BuildContext context, double scale) {
    final game = active;
    final gap = 10 * scale;
    final row = 50 * scale;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (matches.isNotEmpty) ...[
          _MatchBar(matches: matches, scale: scale, onOpen: onMatch),
          SizedBox(height: gap),
        ],
        PopIn(
          delay: const Duration(milliseconds: 120),
          child: GameButton.play(
            label: game == null ? 'Play the coach' : 'Continue',
            width: double.infinity,
            height: 64 * scale,
            busy: starting,
            onPressed: game == null ? onNewGame : onContinue,
          ),
        ),
        SizedBox(height: gap),
        if (game != null) ...[
          PopIn(
            delay: const Duration(milliseconds: 190),
            child: GameButton(
              label: 'New game',
              color: ButtonColor.dark,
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
                  icon: FluentIcons.people_24_filled,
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
                  icon: FluentIcons.flash_24_filled,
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
        child: Surface(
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

/// He and the table, coming closer as the page appears.
class _Seat extends StatelessWidget {
  const _Seat({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Entrance(
    duration: const Duration(milliseconds: 900),
    offset: const Offset(0, 24),
    scale: 0.95,
    child: Opposite(size: size),
  );
}
