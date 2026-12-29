import 'dart:math';

import 'package:flutter/material.dart';

/// A screen with a board on a phone that lies on its side: the board takes the
/// whole height, everything else is in one column beside it.
class SidewaysLayout extends StatelessWidget {
  const SidewaysLayout({
    super.key,
    required this.size,
    required this.board,
    required this.children,
    this.meter,
  });

  /// Whether a wide screen is that low.
  static bool fits(BoxConstraints c) => c.maxHeight < 520;

  static const meterWidth = 18.0;

  final Size size;
  final Widget Function(double size) board;

  /// The column beside the board, from the top bar to the actions.
  final List<Widget> children;

  /// Stands to the left of the board, [meterWidth] wide.
  final Widget? meter;

  @override
  Widget build(BuildContext context) {
    final side = (size.width * 0.42).clamp(280.0, 400.0);
    final meter = this.meter;
    final board = min(
      size.width - side - 26 - (meter == null ? 0 : meterWidth + 8),
      size.height - 12,
    ).clamp(200.0, 520.0);
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (meter != null) ...[
            SizedBox(width: meterWidth, height: board * 0.92, child: meter),
            const SizedBox(width: 8),
          ],
          this.board(board),
          const SizedBox(width: 10),
          SizedBox(
            width: side,
            height: size.height - 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}
