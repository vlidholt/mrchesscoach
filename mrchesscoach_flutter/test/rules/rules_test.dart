import 'package:flutter_test/flutter_test.dart';
import 'package:mrchesscoach_flutter/rules/rules.dart';

/// How many ways a game can go on for [depth] moves. The right numbers are
/// well known, and any slip in a rule changes them.
int _count(RulesPosition position, int depth) => depth == 1
    ? position.moves.length
    : position.moves.fold(
        0,
        (sum, move) => sum + _count(position.play(move), depth - 1),
      );

void main() {
  for (final (name, fen, counts) in const [
    (
      'the start of a game',
      'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -',
      [20, 400, 8902],
    ),
    (
      'castling, promotion and pins',
      'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq -',
      [48, 2039, 97862],
    ),
    (
      'taking in passing',
      '8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - -',
      [14, 191, 2812, 43238],
    ),
    (
      'promotion with captures',
      'r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq -',
      [6, 264, 9467],
    ),
  ]) {
    test('Counts the moves: $name', () {
      final position = RulesPosition.fromFen(fen);
      for (final (i, count) in counts.indexed) {
        expect(_count(position, i + 1), count, reason: 'depth ${i + 1}');
      }
    });
  }

  test('A board without kings has moves too', () {
    expect(RulesPosition.fromFen('8/8/8/8/8/8/8/R7 w').moves, hasLength(14));
  });

  test('Knows how a game ends', () {
    final mate = RulesPosition.fromFen('R5k1/5ppp/8/8/8/8/8/6K1 b');
    expect((mate.isMate, mate.isStalemate), (true, false));
    final draw = RulesPosition.fromFen('7k/5Q2/6K1/8/8/8/8/8 b');
    expect((draw.isMate, draw.isStalemate), (false, true));
  });
}
