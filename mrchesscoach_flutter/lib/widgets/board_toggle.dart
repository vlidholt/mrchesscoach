import 'package:flutter/material.dart';

import '../board/stage.dart';
import '../settings.dart';
import '../theme.dart';

/// Changes between the board in 3D and the one seen from above. Says what one
/// gets, and is not there when 3D is not to be had.
class BoardToggle extends StatelessWidget {
  const BoardToggle({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Settings.instance,
    builder: (context, _) {
      if (BoardModels.ready == null) return const SizedBox.shrink();
      final spatial = Settings.instance.board3d;
      return RoundButton(
        label: spatial ? 'See the board from above' : 'See the board in 3D',
        text: spatial ? '2D' : '3D',
        size: size,
        onPressed: () => Settings.instance.board3d = !spatial,
      );
    },
  );
}
