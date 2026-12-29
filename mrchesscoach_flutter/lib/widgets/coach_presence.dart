import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Shows the coach in [child] only while he is not somewhere in front of it:
/// there is one of him. When a dialog with him opens, he leaves the page
/// below, and returns when it closes.
class OneCoach extends StatefulWidget {
  const OneCoach({super.key, required this.child});

  final Widget child;

  @override
  State<OneCoach> createState() => _OneCoachState();
}

class _OneCoachState extends State<OneCoach> {
  static final _everyone = <_OneCoachState>[];

  /// Counts the pages in the order in which they came.
  static final _pages = Expando<int>();
  static int _count = 0;

  static bool _waiting = false;

  /// Has everyone look again, after the frame that changed something.
  static void _look() {
    if (_waiting) return;
    _waiting = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _waiting = false;
        for (final one in _everyone) {
          one._check();
        }
      })
      ..ensureVisualUpdate();
  }

  ModalRoute<Object?>? _route;
  bool _here = true;

  int get _page => _route == null ? 0 : _pages[_route!]!;

  /// Whether his page is on its way out.
  bool get _leaving =>
      _route?.animation?.status == AnimationStatus.reverse ||
      _route?.animation?.status == AnimationStatus.dismissed;

  void _check() {
    final here = !_everyone.any(
      (other) => !other._leaving && other._page > _page,
    );
    if (here != _here && mounted) setState(() => _here = here);
  }

  @override
  void initState() {
    super.initState();
    _everyone.add(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      _route?.animation?.removeStatusListener(_moved);
      _route = route;
      if (route != null) _pages[route] ??= ++_count;
      route?.animation?.addStatusListener(_moved);
    }
    _look();
  }

  void _moved(AnimationStatus status) => _look();

  @override
  void dispose() {
    _route?.animation?.removeStatusListener(_moved);
    _everyone.remove(this);
    _look();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: _here ? 1 : 0,
    duration: const Duration(milliseconds: 260),
    curve: Curves.easeOut,
    child: AnimatedSlide(
      offset: _here ? Offset.zero : const Offset(0, 0.05),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}
