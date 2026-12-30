import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../account.dart';
import '../audio/sfx.dart';
import '../client.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/coach_clips.dart';
import '../widgets/logo_reveal.dart';
import '../widgets/pictures.dart';

/// Gets the game ready behind the loading picture, then shows [child].
class StartScreen extends StatefulWidget {
  const StartScreen({super.key, required this.child});

  final Widget child;

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> with WidgetsBindingObserver {
  double _progress = 0;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    client.offline.addListener(_connection);
    unawaited(_start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    client.offline.removeListener(_connection);
    super.dispose();
  }

  /// Starts by itself as soon as the connection is back.
  void _connection() {
    if (_failed && !client.offline.value) unawaited(_start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => Sfx.instance.away(
    state == AppLifecycleState.hidden || state == AppLifecycleState.paused,
  );

  Future<void> _start() async {
    setState(() => _failed = false);
    void step(double progress) {
      if (mounted) setState(() => _progress = progress);
    }

    try {
      await Settings.instance.load();
      step(0.1);
      // Browsers stay silent until the first touch, so there the logo has no
      // sound and nobody waits for it.
      await [
        LogoReveal.load(),
        if (!kIsWeb) Sfx.instance.loadLogo(),
      ].wait;
      final shown = Stopwatch()..start();
      Sfx.instance.play('logo');
      step(0.2);
      // The account comes at the same time as the pictures.
      await [
        Account.instance.start().timeout(const Duration(seconds: 20)),
        () async {
          await Pictures.fetch((part) => step(0.2 + 0.7 * part));
          await [Art.load(), CoachClips.load()].wait;
          if (mounted) await Pictures.prepareHome(context);
        }(),
      ].wait;
      step(1);
      // Sound comes after the picture: nobody should wait for it.
      unawaited(
        Sfx.instance.load().then((_) => Sfx.instance.music(Song.menu)),
      );
      // The logo gets the time it needs to appear.
      final rest = Duration(milliseconds: kIsWeb ? 0 : 1700) - shown.elapsed;
      await Future<void>.delayed(
        rest > const Duration(milliseconds: 350)
            ? rest
            : const Duration(milliseconds: 350),
      );
      if (mounted) setState(() => _ready = true);
    } catch (error) {
      debugPrint('Could not start: $error');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 700),
    child: _ready
        ? widget.child
        : LoadingScreen(
            progress: _progress,
            failed: _failed,
            onRetry: _start,
          ),
  );
}

/// The logo and a golden bar.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({
    super.key,
    required this.progress,
    this.failed = false,
    this.onRetry,
  });

  final double progress;
  final bool failed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AmbientBackground(
      intensity: 0.6,
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 320,
                height: 260,
                child: LogoReveal.ready
                    ? const Center(
                        child: GameLogo(
                          width: 320,
                          // The page showed it already.
                          reveals: !kIsWeb,
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 112,
                width: 260,
                child: failed
                    ? Column(
                        children: [
                          Text(
                            client.offline.value
                                ? 'You are offline, and I only play online. '
                                      'Check your connection.'
                                : 'I cannot open the club right now.',
                            textAlign: TextAlign.center,
                            style: Typo.body(14),
                          ),
                          const SizedBox(height: 12),
                          GoldButton(
                            label: 'Try again',
                            compact: true,
                            onPressed: onRetry,
                          ),
                        ],
                      )
                    : Align(
                        alignment: Alignment.topCenter,
                        // The page filled the first half.
                        child: GoldBar(
                          value: kIsWeb ? 0.5 + progress / 2 : progress,
                          from: kIsWeb ? 0.5 : 0,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A golden bar in a dark groove.
class GoldBar extends StatelessWidget {
  const GoldBar({
    super.key,
    required this.value,
    this.from = 0,
    this.height = 18,
  });

  final double value;

  /// Where it starts to fill.
  final double from;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    value: '${(value * 100).round()}%',
    child: Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Palette.onyx,
        borderRadius: BorderRadius.circular(height),
        border: Border.all(color: Palette.goldDeep, width: 1.5),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: from, end: value.clamp(0, 1)),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: v,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(height),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Palette.goldLight,
                    Palette.goldBright,
                    Palette.gold,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
