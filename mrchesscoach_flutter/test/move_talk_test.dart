import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mrchesscoach_flutter/game/chess_model.dart';
import 'package:mrchesscoach_flutter/rules/rules.dart';
import 'package:mrchesscoach_flutter/widgets/move_talk.dart';

void main() {
  final start = RulesPosition.of(BoardState.initial);
  List<String> read(String text, [List<RulesPosition>? boards]) => [
    for (final m in readMoves(text, boards ?? [start]))
      '${m.name}:${m.from?.name ?? ''}>${m.to.name}',
  ];

  test('finds the moves in the words', () {
    expect(read('Nf3 is good, and so is e4!'), ['Nf3:g1>f3', 'e4:e2>e4']);
    expect(read('Start with 1.e4 or (Nc3).'), ['e4:e2>e4', 'Nc3:b1>c3']);
  });

  test('follows the line that the text tells', () {
    expect(read('After e4 e5 Nf3 Nc6 Bb5 I am in trouble, Bxc6 comes.'), [
      'e4:e2>e4',
      'e5:e7>e5',
      'Nf3:g1>f3',
      'Nc6:b8>c6',
      'Bb5:f1>b5',
      'Bxc6:b5>c6',
    ]);
  });

  test('squares are places, not pawn moves', () {
    expect(read('Put a pawn on e4 and look at f7.'), ['e4:>e4', 'f7:>f7']);
    expect(read('The f7-square and the c3-d4 chain.'), [
      'f7:>f7',
      'c3:>c3',
      'd4:>d4',
    ]);
  });

  test('and, or and commas go on with what came before', () {
    expect(read('Try Nc3 or d3, e3 and f4.'), [
      'Nc3:b1>c3',
      'd3:d2>d3',
      'e3:e2>e3',
      'f4:f2>f4',
    ]);
    expect(read('It looks at d4 and e5.'), ['d4:>d4', 'e5:>e5']);
  });

  test('knows castling, promotion and disambiguation', () {
    final castle = RulesPosition.fromFen(
      'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1',
    );
    expect(read('O-O or O-O-O', [castle]), ['O-O:e1>g1', 'O-O-O:e8>c8']);
    final promote = RulesPosition.fromFen('6k1/3P4/8/8/8/8/8/R2K3R w - - 0 1');
    expect(read('d8=Q# wins', [promote]), ['d8=Q#:d7>d8']);
    final rooks = RulesPosition.fromFen('6k1/8/8/8/8/8/3K4/R6R w - - 0 1');
    expect(read('Rae1, not Rhe1', [rooks]).first, 'Rae1:a1>e1');
  });

  test('leaves ordinary words alone', () {
    expect(read('A4 paper, b2b sales and Be4utiful play. I am a1.'), [
      'a1:>a1',
    ]);
    expect(read('Castle with O-O soon.', [start]), isEmpty);
  });

  testWidgets('a tap on a move shows it, another one hides it', (tester) async {
    TalkedMove? shown;
    await tester.pumpWidget(
      MaterialApp(
        home: MoveTalk(
          boards: [start],
          child: Column(
            children: [
              const CoachText('Try Nf3 here.', style: TextStyle(fontSize: 14)),
              Builder(
                builder: (context) {
                  shown = MoveTalk.shownOn(context);
                  return const SizedBox();
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Nf3'));
    await tester.pumpAndSettle();
    expect(shown?.arrow?.key, startsWith('g1f3'));
    await tester.tap(find.text('Nf3'));
    await tester.pumpAndSettle();
    expect(shown, isNull);
  });
}
