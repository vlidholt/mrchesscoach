import 'package:flutter/material.dart';

import '../settings.dart';
import '../theme.dart';
import '../widgets/coach_avatar.dart';
import '../widgets/fx.dart';
import 'rules_screen.dart';

/// What came of [askAboutRules].
enum FirstTime {
  /// The player knows the rules: go on.
  goOn,

  /// The player has learned them all and wants a first game.
  firstGame,

  /// The player learned something and is back, or closed the question.
  notNow,
}

/// Asks, only once, whether the player knows how to play chess, and teaches
/// the rules if not.
Future<FirstTime> askAboutRules(BuildContext context) async {
  if (Settings.instance.knowsRules != null) return FirstTime.goOn;
  final knows = await showDialog<bool>(
    context: context,
    barrierColor: Palette.veil,
    builder: (_) => const _Question(),
  );
  if (knows == null) return FirstTime.notNow;
  Settings.instance.knowsRules = knows;
  if (knows) return FirstTime.goOn;
  if (!context.mounted) return FirstTime.notNow;
  return await openRules(context) ? FirstTime.firstGame : FirstTime.notNow;
}

class _Question extends StatelessWidget {
  const _Question();

  @override
  Widget build(BuildContext context) {
    final low = MediaQuery.sizeOf(context).height < 480;
    return PaperDialog(
      title: 'Have you played chess before?',
      child: FxScope(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!low) ...[
              const CoachBust(size: 150, mood: CoachMood.happy),
              const SizedBox(height: 10),
            ],
            Text(
              'If not, I will show you the rules, one piece at a time. It is '
              'quick, and more fun than you think.',
              textAlign: TextAlign.center,
              style: Typo.body(15, color: Palette.ink),
            ),
            const SizedBox(height: 18),
            GameButton(
              label: 'I know how to play',
              width: double.infinity,
              height: 54,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 10),
            GameButton(
              label: 'Teach me the rules',
              color: ButtonColor.dark,
              width: double.infinity,
              height: 54,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
