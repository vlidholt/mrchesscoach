import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../account.dart';
import '../client.dart';
import '../screens/sign_in_dialog.dart';
import '../settings.dart';
import '../theme.dart';
import 'coach_avatar.dart';
import 'surface.dart';

/// Lets a guest sign in, so that the progress is theirs on every device.
/// Returns whether they did.
Future<bool> saveProgress(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  if (!await signIn(context, 'Save your progress')) return false;
  messenger.showSnackBar(
    const SnackBar(content: Text('Saved. It is yours on every device now.')),
  );
  return true;
}

/// Invites a guest to save what they have just won or built up. Players who
/// have signed in never see it.
class SaveInvitation extends StatelessWidget {
  const SaveInvitation({
    super.key,
    required this.text,
    this.padding = EdgeInsets.zero,
  });

  final String text;

  /// Around it, and gone together with it.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Account.instance,
    builder: (context, _) {
      if (!Account.instance.isGuest) return const SizedBox.shrink();
      final paper = OnPaper.of(context);
      return Padding(
        padding: padding,
        child: Surface(
          margin: 6,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(
                  FluentIcons.cloud_arrow_up_24_filled,
                  size: 26,
                  color: paper ? Palette.goldDeep : Palette.gold,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: Typo.body(
                      14,
                      color: paper ? Palette.ink : Palette.parchment,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GameButton(
                  label: 'Sign in',
                  width: 92,
                  height: 42,
                  onPressed: () => saveProgress(context),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Asks a guest at a good moment, between two things, to save their progress.
/// It asks at most once in three days, and no more after three times.
Future<void> offerToSave(BuildContext context, String reason) async {
  final settings = Settings.instance;
  if (!Account.instance.isGuest || client.offline.value) return;
  final last = settings.askedToSave;
  if (settings.timesAskedToSave >= 3 ||
      last != null &&
          DateTime.now().difference(last) < const Duration(days: 3)) {
    return;
  }
  settings.noteAskedToSave();
  final yes = await showDialog<bool>(
    context: context,
    barrierColor: Palette.veil,
    builder: (_) => _Offer(reason: reason),
  );
  if (yes == true && context.mounted) await saveProgress(context);
}

class _Offer extends StatelessWidget {
  const _Offer({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) => PaperDialog(
    title: 'Shall we keep this?',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (MediaQuery.sizeOf(context).height >= 480) ...[
          const CoachBust(size: 150, mood: CoachMood.proud),
          const SizedBox(height: 10),
        ],
        Text(
          reason,
          textAlign: TextAlign.center,
          style: Typo.body(15, color: Palette.ink),
        ),
        const SizedBox(height: 18),
        GameButton(
          label: 'Sign in',
          width: double.infinity,
          height: 54,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 10),
        GameButton(
          label: 'Not now',
          color: ButtonColor.dark,
          width: double.infinity,
          height: 54,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    ),
  );
}
