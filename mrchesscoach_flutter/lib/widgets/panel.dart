import 'package:flutter/material.dart';

import '../theme.dart';
import 'surface.dart';

/// A dark card for a group of things.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.highlight = false,
  });

  /// Ivory paper, for dialogs. Write on it in [Palette.ink].
  const factory Panel.dialog({
    Key? key,
    required Widget child,
    EdgeInsets padding,
  }) = _DialogPanel;

  final Widget child;
  final EdgeInsets padding;

  /// A glow around it, for the one that matters most.
  final bool highlight;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 300),
    padding: padding,
    decoration: ShapeDecoration(
      color: const Color(0xF21D1914),
      shape: softShape(
        22,
        edge: highlight ? Palette.gold : const Color(0x14FFF3DC),
      ),
      shadows: [
        if (highlight)
          const BoxShadow(
            color: Palette.goldGlow,
            blurRadius: 26,
            spreadRadius: -4,
          )
        else
          const BoxShadow(
            color: Color(0x59000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
      ],
    ),
    child: child,
  );
}

class _DialogPanel extends Panel {
  const _DialogPanel({
    super.key,
    required super.child,
    super.padding = const EdgeInsets.fromLTRB(22, 24, 22, 22),
  });

  @override
  Widget build(BuildContext context) => OnPaper(
    child: Container(
      padding: padding,
      decoration: ShapeDecoration(
        color: Palette.paper,
        shape: softShape(28),
        shadows: const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 40,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: child,
    ),
  );
}
