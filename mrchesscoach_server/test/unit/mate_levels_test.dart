import 'package:dartchess/dartchess.dart';
import 'package:mrchesscoach_server/coach.dart';
import 'package:test/test.dart';

void main() {
  final catalog = PuzzleCatalog.instance;

  test('Given the ladders then each has its levels, without repeats', () {
    expect(catalog.mateLevels.keys, [1, 2, 3, 4]);
    for (final levels in catalog.mateLevels.values) {
      expect(levels.length, greaterThanOrEqualTo(1600));
      expect(levels.length % PuzzleCatalog.difficulties, 0);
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

  test('Given the difficulties then every puzzle is a level of one', () {
    expect(catalog.sagas, hasLength(PuzzleCatalog.difficulties));
    final all = [for (final saga in catalog.sagas) ...saga];
    expect(all, hasLength(10000));
    expect(all.toSet(), hasLength(10000));
  });

  test('Given a difficulty then the lengths are mixed all the way', () {
    for (final (i, saga) in catalog.sagas.indexed) {
      for (var at = i == 0 ? 60 : 0; at + 30 <= saga.length; at += 30) {
        final lengths = {for (final id in saga.skip(at).take(30)) id.mateIn};
        expect(lengths, {1, 2, 3, 4}, reason: 'difficulty $i, level $at');
      }
    }
    // The very first levels are short.
    expect(catalog.sagas.first.take(4).map((id) => id.mateIn), everyElement(1));
  });

  // The results of players depend on it.
  test('Given a level then it never becomes another puzzle', () {
    String at(int difficulty, int level) {
      final id = catalog.sagas[difficulty][level - 1];
      return '${id.mateIn}:${id.level}';
    }

    expect(
      [for (var i = 0; i < 4; i++) at(i, 1)],
      ['1:1', '3:601', '3:1201', '3:1801'],
    );
    expect(
      [for (var i = 0; i < 4; i++) at(i, 1234)],
      ['1:374', '3:897', '3:1497', '3:2097'],
    );
  });
}
