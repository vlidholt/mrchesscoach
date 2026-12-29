import 'package:flutter/material.dart';

import 'art.dart';

/// A faceted golden star, or the empty place of one.
class Star extends StatelessWidget {
  const Star({super.key, required this.size, this.lit = true});

  final double size;
  final bool lit;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: OverflowBox(
      maxWidth: size * 1.4,
      maxHeight: size * 1.4,
      child: ArtImage(
        'ui/star_${size > 40 ? 'big_' : ''}${lit ? 'on' : 'off'}',
        width: size * 1.24,
      ),
    ),
  );
}

/// Up to three stars, of which [stars] are lit.
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, required this.size});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$stars of 3 stars',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: size * 0.06),
            child: Star(size: size, lit: i < stars),
          ),
      ],
    ),
  );
}
