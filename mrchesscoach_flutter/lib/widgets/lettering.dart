import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'surface.dart';

/// The proportions of Alegreya, from the font files, relative to the size.
///
/// Its line box leaves room for tails and accents, which puts most texts off
/// centre. [TitleText] uses this to put what the eye takes for the
/// text in the middle.
abstract final class Lettering {
  static const ascent = 1.016;
  static const descent = 0.345;
  static const capital = 0.637;
  static const figure = 0.598;
  static const small = 0.472;

  static final _letters = RegExp('[A-Za-z]');
  static final _small = RegExp('[aceg-jm-su-z]');

  /// How far the middle of [text] is above the baseline.
  ///
  /// Capitals and figures are centred exactly. A word with small letters sits
  /// a little higher, the more of them the higher, since its weight is lower.
  /// Tails do not count.
  static double middle(String text) {
    final letters = _letters.allMatches(text).length;
    if (letters == 0) return figure / 2;
    final low = _small.allMatches(text).length / letters;
    return (capital - (capital - small) * low / 2) / 2;
  }
}

/// A short plain text on one line, for pills, badges, buttons and tags. Sizes
/// are in design points.
class Label extends StatelessWidget {
  const Label(
    this.text, {
    super.key,
    required this.size,
    this.color,
    this.weight = FontWeight.w600,
  });

  final String text;
  final double size;

  /// By default light in the dark room, and ink on paper.
  final Color? color;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    softWrap: false,
    style: Typo.plain(
      size,
      color: color ?? (OnPaper.of(context) ? Palette.ink : Palette.paper),
      weight: weight,
    ).copyWith(leadingDistribution: TextLeadingDistribution.even),
  );
}

/// A headline of one line, which shrinks to fit narrow places. Its capitals or
/// figures are centred in its box.
class TitleText extends StatelessWidget {
  const TitleText(
    this.text, {
    super.key,
    required this.size,
    this.color = Palette.ivory,
  });

  final String text;

  /// The font size in design points.
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const middle = (Lettering.ascent - Lettering.descent) / 2;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Transform.translate(
        offset: Offset(0, (Lettering.middle(text) - middle) * size),
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: Typo.title(size, color: color).copyWith(
            height: 1.2,
            leadingDistribution: TextLeadingDistribution.even,
          ),
        ),
      ),
    );
  }
}
