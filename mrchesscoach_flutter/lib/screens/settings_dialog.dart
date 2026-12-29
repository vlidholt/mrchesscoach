import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../account.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets/surface.dart';
import '../widgets/buttons.dart';
import '../widgets/paper_dialog.dart';
import 'game_screen.dart';
import 'sign_in_dialog.dart';

Future<void> showSettings(BuildContext context) => showDialog<void>(
  context: context,
  barrierColor: Palette.veil,
  builder: (_) => const SettingsDialog(),
);

/// Sound, music and the account.
class SettingsDialog extends StatelessWidget {
  const SettingsDialog({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([Settings.instance, Account.instance]),
    builder: (context, _) {
      final settings = Settings.instance;
      return PaperDialog(
        title: 'Settings',
        width: 380,
        child: Column(
          children: [
            const SizedBox(height: 6),
            _Row(
              label: 'Sound',
              child: OnOff(
                label: 'Sound',
                value: settings.sound,
                onChanged: (on) => settings.sound = on,
              ),
            ),
            _Row(
              label: 'Music',
              child: OnOff(
                label: 'Music',
                value: settings.music,
                onChanged: (on) => settings.music = on,
              ),
            ),
            const SizedBox(height: 8),
            const _Account(),
          ],
        ),
      );
    },
  );
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: Typo.plain(20, color: Palette.ink)),
        ),
        child,
      ],
    ),
  );
}

class _Account extends StatefulWidget {
  const _Account();

  @override
  State<_Account> createState() => _AccountState();
}

class _AccountState extends State<_Account> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() work) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await work();
      if (navigator.canPop()) navigator.pop();
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('That did not work. Try again.')),
      );
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final sure = await showDialog<bool>(
      context: context,
      barrierColor: Palette.veil,
      builder: (_) => const ConfirmDialog(
        title: 'Delete your account?',
        body: 'Your games, ratings and trophies are gone for good.',
        confirm: 'Delete',
        keep: 'Keep it',
      ),
    );
    if (sure == true) await _run(Account.instance.delete);
  }

  @override
  Widget build(BuildContext context) {
    final account = Account.instance;
    final link = Typo.plain(
      16,
      color: Palette.inkMuted,
    ).copyWith(decoration: TextDecoration.underline);
    if (_busy) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: CircularProgressIndicator(color: Palette.goldDeep),
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: ShapeDecoration(
        color: const Color(0xFFF1E6CD),
        shape: softShape(16),
      ),
      child: SizedBox(
        width: double.infinity,
        child: account.isGuest
            ? Column(
                children: [
                  Text(
                    'Sign in to save your progress and play others.',
                    textAlign: TextAlign.center,
                    style: Typo.body(14, color: Palette.ink),
                  ),
                  const SizedBox(height: 12),
                  GameButton(
                    label: 'Sign in',
                    width: 170,
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      if (await signIn(context, 'Sign in')) navigator.pop();
                    },
                  ),
                ],
              )
            : Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              account.info.name ?? 'No name yet',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Typo.plain(20, color: Palette.ink),
                            ),
                            if (account.info.email case final email?)
                              Text(
                                email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Typo.body(13, color: Palette.inkMuted),
                              ),
                          ],
                        ),
                      ),
                      RoundButton(
                        label: 'Change name',
                        icon: FluentIcons.edit_24_filled,
                        size: 42,
                        onPressed: () => showDialog<bool>(
                          context: context,
                          barrierColor: Palette.veil,
                          builder: (_) => const NameDialog(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => _run(account.signOut),
                        child: Text('Sign out', style: link),
                      ),
                      TextButton(
                        onPressed: _delete,
                        child: Text('Delete account', style: link),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
