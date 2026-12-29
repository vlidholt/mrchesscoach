import 'package:flutter/material.dart';

import '../theme.dart';
import 'art.dart';

/// A dark stone panel with a cut golden edge. While its picture is loading it
/// is drawn in plain colours.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.highlight = false,
    this.scale = 0.72,
  });

  /// Ivory paper in a walnut frame, for dialogs. Write on it in
  /// [Palette.ink].
  const factory Panel.dialog({
    Key? key,
    required Widget child,
    EdgeInsets padding,
  }) = _DialogPanel;

  final Widget child;
  final EdgeInsets padding;

  /// A glow around it, for the one that matters most.
  final bool highlight;

  /// The thickness of the edge.
  final double scale;

  String get _art => 'ui/panel_onyx';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Art.arrivals,
    builder: (context, child) => DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          if (highlight)
            const BoxShadow(
              color: Palette.goldGlow,
              blurRadius: 26,
              spreadRadius: -4,
            ),
        ],
      ),
      child: NineSlice(_art, scale: scale, padding: padding, child: child),
    ),
    child: child,
  );
}

class _DialogPanel extends Panel {
  const _DialogPanel({
    super.key,
    required super.child,
    super.padding = const EdgeInsets.fromLTRB(28, 26, 28, 30),
  }) : super(scale: 0.86);

  @override
  String get _art => 'ui/panel_dialog';
}
