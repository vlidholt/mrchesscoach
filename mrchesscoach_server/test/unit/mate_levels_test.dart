import 'package:dartchess/dartchess.dart';
import 'package:mrchesscoach_server/src/chess/chess_rules.dart';
import 'package:mrchesscoach_server/src/coach/puzzles.dart';
import 'package:test/test.dart';

void main() {
  final catalog = PuzzleCatalog.instance;

  test('Given the ladders then each has its levels, without repeats', () {
    expect(catalog.mateLevels.keys, [1, 2, 3, 4]);
    for (final levels in catalog.mateLevels.values) {
      expect(levels.length, greaterThanOrEqualTo(1600));
      expect(levels.length % PuzzleCatalog.chapters, 0);
      expect({for (final p in levels) p.id}.length, levels.length);
    }
  });

  test('Given every level then its solution is a checkmate in time', () {
    for (final MapEntry(key: mateIn, value: levels)
        in catalog.mateLevels.entries) {
      for (final p in levels) {
        final moves = p.moves;
        if (mateIn < 4) {
          expect(p.solverMoves, mateIn, reason: p.id);
        } else {
          expect(p.solverMoves, greaterThanOrEqualTo(4), reason: p.id);
        }
        var position = positionFromFen(p.fen);
        for (final uci in moves) {
          final move = Move.parse(uci)!;
          expect(position.isLegal(move), isTrue, reason: '${p.id} $uci');
          position = position.play(move);
        }
        expect(position.isCheckmate, isTrue, reason: p.id);
      }
    }
  });

  test('Given a ladder then it climbs', () {
    for (final levels in catalog.mateLevels.values) {
      for (var i = 1; i < levels.length; i++) {
        expect(levels[i].rating, greaterThanOrEqualTo(levels[i - 1].rating));
      }
    }
  });

  test('Given a year of days then the daily puzzle does not repeat', () {
    final seen = <String>{};
    for (var i = 0; i < 365; i++) {
      final day = DateTime.utc(2026, 12, 1).add(Duration(days: i));
      final p = catalog.daily(day.toIso8601String().substring(0, 10));
      expect(seen.add(p.id), isTrue, reason: '$day');
    }
  });
}
