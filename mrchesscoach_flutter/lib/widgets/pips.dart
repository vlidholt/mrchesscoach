import 'package:flutter/material.dart';

import '../theme.dart';

/// One pip per move to find, lit as they are found.
class Pips extends StatelessWidget {
  const Pips({
    super.key,
    required this.total,
    required this.found,
    required this.solved,
    this.label,
  });

  /// What the row says, if not the moves found.
  final String? label;

  final int total;
  final int found;
  final bool solved;

  @override
  Widget build(BuildContext context) {
    final n = total.clamp(1, 8);
    return Tooltip(
      message: label ?? '$found of $total moves found',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < n; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              width: i < found ? 18 : 11,
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: i < found
                    ? (solved ? Palette.win : Palette.gold)
                    : Colors.white.withValues(alpha: 0.12),
                boxShadow: [
                  if (i < found)
                    BoxShadow(
                      color: (solved ? Palette.win : Palette.gold).withValues(
                        alpha: 0.6,
                      ),
                      blurRadius: 8,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
