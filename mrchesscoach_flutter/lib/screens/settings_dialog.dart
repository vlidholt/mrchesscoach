import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../account.dart';
import '../board/stage.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/buttons.dart';
import '../widgets/lettering.dart';
import '../widgets/paper_dialog.dart';
import 'game_screen.dart';
import 'sign_in_dialog.dart';

Future<void> showSettings(BuildContext context) => showDialog<void>(
  context: context,
  barrierColor: Palette.veil,
  builder: (_) => const SettingsDialog(),
);

/// Sound, music, the look of the board and the account.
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
              label: 'Board',
              child: BoardSwitch(
                width: 132,
                onChanged: (on) => settings.board3d = on,
              ),
            ),
            _Row(
              label: 'Sound',
              child: _OnOff(
                label: 'Sound',
                value: settings.sound,
                onChanged: (on) => settings.sound = on,
              ),
            ),
            _Row(
              label: 'Music',
              child: _OnOff(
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

class _OnOff extends StatelessWidget {
  const _OnOff({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => PressButton(
    label: label,
    selected: value,
    onPressed: () => onChanged(!value),
    builder: (context, pressed) => SizedBox(
      width: 84,
      height: 46,
      child: Plate(
        'ui/${value ? 'button_gold' : 'button_dark'}${pressed ? '_down' : ''}',
        scale: 46 / 60,
        child: Label(
          value ? 'On' : 'Off',
          size: 18,
          color: value ? Palette.ink : Palette.parchment,
          weight: FontWeight.w800,
        ),
      ),
    ),
  );
}

/// Two halves, one for each look of the board. The chosen one is golden.
class BoardSwitch extends StatelessWidget {
  const BoardSwitch({super.key, required this.onChanged, this.width = 120});

  final ValueChanged<bool> onChanged;
  final double width;

  Future<void> _choose(bool on) async {
    if (on && BoardModels.ready == null) {
      try {
        await BoardModels.load();
      } catch (error) {
        debugPrint('No 3D board: $error');
        return;
      }
    }
    onChanged(on);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Settings.instance,
    builder: (context, _) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (name, on) in const [('2D', false), ('3D', true)])
          PressButton(
            label: '$name board',
            selected: Settings.instance.board3d == on,
            onPressed: () => _choose(on),
            builder: (context, pressed) {
              final chosen = Settings.instance.board3d == on;
              return SizedBox(
                width: width / 2,
                height: 46,
                child: Plate(
                  'ui/${chosen ? 'button_gold' : 'button_dark'}'
                  '${pressed || chosen ? '_down' : ''}',
                  scale: 46 / 60,
                  child: Label(
                    name,
                    size: 17,
                    color: chosen ? Palette.ink : Palette.parchment,
                    weight: FontWeight.w800,
                  ),
                ),
              );
            },
          ),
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
    return NineSlice(
      'ui/panel_recess',
      scale: 0.7,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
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
