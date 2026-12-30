import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    show
        EmailAccountRequestException,
        EmailAccountRequestExceptionReason,
        UuidValue;

import '../account.dart';
import '../theme.dart';
import '../client.dart';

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
    if (context.mounted && !client.offline.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('That did not work. Try again.')),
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
  final _email = TextEditingController();
  final _code = TextEditingController();

  /// The code that is on its way, once the email address is known.
  UuidValue? _request;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() step) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await step();
    } catch (error) {
      if (!mounted) return;
      _error = switch (error) {
        EmailAccountRequestException(:final reason) => switch (reason) {
          EmailAccountRequestExceptionReason.expired =>
            'This code is too old. Ask for a new one.',
          EmailAccountRequestExceptionReason.tooManyAttempts =>
            'Too many tries. Wait a little.',
          EmailAccountRequestExceptionReason.policyViolation =>
            'That is not an email address.',
          _ => 'That is not the code I sent.',
        },
        _ => messageOf(error),
      };
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _send() => _run(() async {
    final email = _email.text.trim();
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
      _error = 'That is not an email address.';
      return;
    }
    _request = await Account.instance.sendCode(email);
    _code.clear();
  });

  Future<void> _verify() => _run(() async {
    final navigator = Navigator.of(context);
    await Account.instance.signIn(_request!, _code.text.trim());
    navigator.pop(true);
  });

  @override
  Widget build(BuildContext context) {
    final code = _request != null;
    return PaperDialog(
      title: code ? 'Check your email' : widget.title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            code
                ? 'I sent a code to ${_email.text.trim()}.'
                : 'I send you a code, so there is no password. '
                      'Your progress comes along.',
            textAlign: TextAlign.center,
            style: Typo.body(15, color: Palette.inkMuted),
          ),
          const SizedBox(height: 16),
          Theme(
            data: paperTheme(context),
            child: code
                ? TextField(
                    key: const ValueKey('code'),
                    controller: _code,
                    autofocus: true,
                    maxLength: 6,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    textAlign: TextAlign.center,
                    style: Typo.plain(
                      34,
                      color: Palette.ink,
                    ).copyWith(letterSpacing: 10),
                    onChanged: (text) {
                      if (text.trim().length == 6) _verify();
                    },
                    onSubmitted: (_) => _verify(),
                    decoration: InputDecoration(
                      counterText: '',
                      errorText: _error,
                    ),
                  )
                : TextField(
                    key: const ValueKey('email'),
                    controller: _email,
                    autofocus: true,
                    autocorrect: false,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.go,
                    textAlign: TextAlign.center,
                    style: Typo.plain(20, color: Palette.ink),
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Your email',
                      errorText: _error,
                    ),
                  ),
          ),
          const SizedBox(height: 18),
          GameButton.play(
            label: code ? 'Sign in' : 'Send code',
            width: 230,
            height: 66,
            busy: _busy,
            onPressed: code ? _verify : _send,
          ),
          if (code)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: TextButton(
                onPressed: () => setState(() {
                  _error = null;
                  _request = null;
                }),
                child: Text(
                  'Another email or a new code',
                  style: Typo.body(
                    14,
                    color: Palette.inkMuted,
                  ).copyWith(decoration: TextDecoration.underline),
                ),
              ),
            ),
        ],
      ),
    );
  }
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
        GameButton.play(
          label: 'Continue',
          width: 230,
          height: 66,
          busy: _busy,
          onPressed: _save,
        ),
      ],
    ),
  );
}
