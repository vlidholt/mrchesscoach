import 'dart:math';

/// A rating with how sure it is ([deviation]) and how steady the player's
/// results are ([volatility]).
typedef Glicko = ({double rating, double deviation, double volatility});

const _scale = 173.7178;
const _tau = 0.5;

/// The rating of [player] after one game against [opponent] by the Glicko-2
/// method (http://www.glicko.net/glicko/glicko2.pdf). [score] is 1 for a win,
/// 0.5 for a draw and 0 for a loss; [idle] is how many rating periods have
/// passed since the last game, which makes the old rating less certain.
Glicko rate(Glicko player, Glicko opponent, double score, {double idle = 1}) {
  final mu = (player.rating - 1500) / _scale;
  final phi = player.deviation / _scale;
  final sigma = player.volatility;
  final muJ = (opponent.rating - 1500) / _scale;
  final phiJ = opponent.deviation / _scale;

  final g = 1 / sqrt(1 + 3 * phiJ * phiJ / (pi * pi));
  final expected = 1 / (1 + exp(-g * (mu - muJ)));
  final v = 1 / (g * g * expected * (1 - expected));
  final delta = v * g * (score - expected);

  // The new volatility, by the Illinois algorithm.
  final a = log(sigma * sigma);
  double f(double x) {
    final ex = exp(x);
    final d = phi * phi + v + ex;
    return ex * (delta * delta - d) / (2 * d * d) - (x - a) / (_tau * _tau);
  }

  var lower = a;
  double upper;
  if (delta * delta > phi * phi + v) {
    upper = log(delta * delta - phi * phi - v);
  } else {
    var k = 1;
    while (f(a - k * _tau) < 0) {
      k++;
    }
    upper = a - k * _tau;
  }
  var fLower = f(lower);
  var fUpper = f(upper);
  while ((upper - lower).abs() > 1e-6) {
    final next = lower + (lower - upper) * fLower / (fUpper - fLower);
    final fNext = f(next);
    if (fNext * fUpper <= 0) {
      lower = upper;
      fLower = fUpper;
    } else {
      fLower /= 2;
    }
    upper = next;
    fUpper = fNext;
  }
  final newSigma = exp(lower / 2);

  final phiStar = sqrt(phi * phi + newSigma * newSigma * idle);
  final newPhi = 1 / sqrt(1 / (phiStar * phiStar) + 1 / v);
  final newMu = mu + newPhi * newPhi * g * (score - expected);
  return (
    rating: (newMu * _scale + 1500).clamp(100, 3500).toDouble(),
    // Never quite certain, so that ratings can keep up with a player.
    deviation: (newPhi * _scale).clamp(45, 350).toDouble(),
    volatility: newSigma,
  );
}
