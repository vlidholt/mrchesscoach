import 'package:mrchesscoach_server/src/play/glicko.dart';
import 'package:test/test.dart';

void main() {
  const fresh = (rating: 1200.0, deviation: 350.0, volatility: 0.06);

  test('Given two new players when one wins then both move equally far', () {
    final won = rate(fresh, fresh, 1);
    final lost = rate(fresh, fresh, 0);
    expect(won.rating, greaterThan(1300));
    expect(won.rating - 1200, closeTo(1200 - lost.rating, 0.01));
    expect(won.deviation, lessThan(350));
  });

  test('Given the example of the paper then one game gives its share', () {
    // Glickman's player: 1500, 200, 0.06; a win against 1400 with RD 30.
    final after = rate(
      (rating: 1500, deviation: 200, volatility: 0.06),
      (rating: 1400, deviation: 30, volatility: 0.06),
      1,
    );
    expect(after.rating, closeTo(1563.6, 0.5));
    expect(after.deviation, closeTo(175.4, 0.5));
  });

  test('Given settled players when equals draw then nothing changes', () {
    const settled = (rating: 1600.0, deviation: 60.0, volatility: 0.06);
    expect(rate(settled, settled, 0.5).rating, closeTo(1600, 0.01));
  });

  test('Given a much stronger player when they win then it hardly counts', () {
    const strong = (rating: 2200.0, deviation: 60.0, volatility: 0.06);
    const weak = (rating: 1200.0, deviation: 60.0, volatility: 0.06);
    expect(rate(strong, weak, 1).rating - 2200, lessThan(1));
    expect(rate(strong, weak, 0).rating, lessThan(2185));
  });
}
