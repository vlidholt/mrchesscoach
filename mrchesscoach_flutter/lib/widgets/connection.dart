import 'dart:async';

import 'package:flutter/material.dart';

import '../client.dart';
import '../theme.dart';
import 'coach_avatar.dart';

/// Tells the player that the game only works online when the connection is
/// gone, and puts the message away when it is back.
class ConnectionWatch extends StatefulWidget {
  const ConnectionWatch({super.key, required this.child});

  final Widget child;

  @override
  State<ConnectionWatch> createState() => _ConnectionWatchState();
}

class _ConnectionWatchState extends State<ConnectionWatch> {
  late final AppLifecycleListener _lifecycle;
  DialogRoute<void>? _card;

  @override
  void initState() {
    super.initState();
    client
      ..onMissed = _show
      ..offline.addListener(_changed);
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (client.offline.value) unawaited(client.isReachable());
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    client
      ..onMissed = null
      ..offline.removeListener(_changed);
    super.dispose();
  }

  void _changed() => client.offline.value ? _show() : _hide();

  void _show() {
    if (_card != null || !mounted) return;
    final card = _card = DialogRoute<void>(
      context: context,
      barrierColor: Palette.veil,
      builder: (_) => const OfflineCard(),
    );
    unawaited(
      Navigator.of(context).push(card).whenComplete(() {
        if (_card == card) _card = null;
      }),
    );
  }

  void _hide() {
    final card = _card;
    _card = null;
    if (card == null || !card.isActive || !mounted) return;
    final navigator = Navigator.of(context);
    card.isCurrent ? navigator.pop() : navigator.removeRoute(card);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('We are online again.')),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// What the player sees without a connection.
class OfflineCard extends StatefulWidget {
  const OfflineCard({super.key});

  @override
  State<OfflineCard> createState() => _OfflineCardState();
}

class _OfflineCardState extends State<OfflineCard> {
  bool _busy = false;

  Future<void> _again() async {
    setState(() => _busy = true);
    // An answer without any delay would look as if nothing had happened.
    await (
      client.isReachable(),
      Future<void>.delayed(const Duration(milliseconds: 600)),
    ).wait;
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => PaperDialog(
    title: 'You are offline',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (MediaQuery.sizeOf(context).height >= 480) ...[
          const CoachBust(size: 150, mood: CoachMood.surprised),
          const SizedBox(height: 10),
        ],
        Text(
          'I only play online. Check your connection, and we go on right '
          'where we were.',
          textAlign: TextAlign.center,
          style: Typo.body(15, color: Palette.ink),
        ),
        const SizedBox(height: 18),
        GameButton(
          label: 'Try again',
          width: double.infinity,
          height: 54,
          busy: _busy,
          onPressed: _again,
        ),
      ],
    ),
  );
}

/// For what has to be fetched again once the connection is back.
mixin BackOnline<T extends StatefulWidget> on State<T> {
  void backOnline();

  void _changed() {
    if (mounted && !client.offline.value) backOnline();
  }

  @override
  void initState() {
    super.initState();
    client.offline.addListener(_changed);
  }

  @override
  void dispose() {
    client.offline.removeListener(_changed);
    super.dispose();
  }
}
