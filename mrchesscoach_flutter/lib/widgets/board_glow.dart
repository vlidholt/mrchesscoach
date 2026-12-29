import 'package:flutter/material.dart';

/// A glow around the board that flares up and fades.
class BoardGlow extends StatelessWidget {
  const BoardGlow({
    super.key,
    required this.color,
    required this.radius,
    required this.strength,
  });

  final Color color;
  final double radius;
  final double strength;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1600),
        builder: (context, t, _) {
          final a = t < 0.15
              ? t / 0.15
              : 1 -
                    Curves.easeOut.transform(
                      (t - 0.15) / 0.85,
                    );
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.55 * strength * a),
                  blurRadius: 50,
                  spreadRadius: 8,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
