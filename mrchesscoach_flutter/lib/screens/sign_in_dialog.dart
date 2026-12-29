import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../account.dart';
import '../client.dart';
import '../theme.dart';

/// Makes sure that the player can meet others: signs in a guest, and asks for
/// a name if there is none yet. Returns false if they changed their mind.
Future<bool> readyToMeet(BuildContext context) async {
  final account = Account.instance;
  if (account.isGuest) {
    if (!await signIn(context, 'Sign in to play others') || !context.mounted) {
      return false;
    }
  }
  if (account.info.name == null) {
    final named = await showDialog<bool>(
      context: context,
      barrierColor: Palette.veil,
      builder: (_) => const NameDialog(),
    );
    return named ?? false;
  }
  return true;
}

/// Signs in with a code sent by email. The guest's progress comes along.
Future<bool> signIn(BuildContext context, String title) async {
  try {
    await Account.instance.prepareSignIn();
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('I cannot reach the club right now.')),
      );
    }
    return false;
  }
  if (!context.mounted) return false;
  final done = await showDialog<bool>(
    context: context,
    barrierColor: Palette.veil,
    builder: (_) => _SignInDialog(title: title),
  );
  return done ?? false;
}

class _SignInDialog extends StatefulWidget {
  const _SignInDialog({required this.title});

  final String title;

  @override
  State<_SignInDialog> createState() => _SignInDialogState();
}

class _SignInDialogState extends State<_SignInDialog> {
  bool _moving = false;

  Future<void> _done() async {
    setState(() => _moving = true);
    final navigator = Navigator.of(context);
    await Account.instance.completeSignIn();
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) => PaperDialog(
    title: widget.title,
    child: _moving
        ? const Padding(
            padding: EdgeInsets.all(40),
            child: CircularProgressIndicator(color: Palette.goldDeep),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Your progress is saved and comes along.',
                textAlign: TextAlign.center,
                style: Typo.body(14, color: Palette.inkMuted),
              ),
              const SizedBox(height: 8),
              Theme(
                data: paperTheme(context),
                child: SignInWidget(
                  client: client,
                  disableAnonymousSignInWidget: true,
                  onAuthenticated: _done,
                  onError: (error) =>
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('That did not work. Try again.'),
                        ),
                      ),
                ),
              ),
            ],
          ),
  );
}

/// Asks for the name that other players see.
class NameDialog extends StatefulWidget {
  const NameDialog({super.key});

  @override
  State<NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<NameDialog> {
  late final _name = TextEditingController(text: Account.instance.info.name);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    try {
      await Account.instance.rename(_name.text);
      navigator.pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = messageOf(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) => PaperDialog(
    title: 'Your name',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Other players see it.',
          style: Typo.body(14, color: Palette.inkMuted),
        ),
        const SizedBox(height: 14),
        Theme(
          data: paperTheme(context),
          child: TextField(
            controller: _name,
            autofocus: true,
            maxLength: 18,
            textAlign: TextAlign.center,
            style: Typo.plain(22, color: Palette.ink),
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(counterText: '', errorText: _error),
          ),
        ),
        const SizedBox(height: 18),
        GoldButton(label: 'Continue', busy: _busy, onPressed: _save),
      ],
    ),
  );
}
