import 'package:flutter_test/flutter_test.dart';
import 'package:mrchesscoach_flutter/game/chess_model.dart';
import 'package:mrchesscoach_flutter/rules/lessons.dart';
import 'package:mrchesscoach_flutter/rules/practice.dart';

void main() {
  test('Every lesson has its own name', () {
    final ids = {for (final lesson in rulesLessons) lesson.id};
    expect(ids, hasLength(rulesLessons.length));
  });

  for (final lesson in rulesLessons) {
    for (final (i, step) in lesson.steps.indexed) {
      final name = '${lesson.id} ${i + 1}';

      test('$name: can be done as shown', () {
        final practice = Practice(step)..begin();
        final moves = step.solution.split(' ');
        for (final (n, uci) in moves.indexed) {
          final move = Move.parse(uci)!;
          expect(practice.hint?.uci, uci);
          expect(practice.targets[move.from], contains(move.to), reason: uci);
          expect(
            practice.play(move).outcome,
            n == moves.length - 1 ? Outcome.done : Outcome.onward,
            reason: uci,
          );
        }
      });

      test('$name: every right answer is right', () {
        for (final uci in step.answers.split(' ').where((a) => a.isNotEmpty)) {
          final practice = Practice(step)..begin();
          expect(practice.play(Move.parse(uci)!).outcome, Outcome.done);
        }
      });

      test('$name: words are short enough for the bubble', () {
        expect(step.task.length, lessThanOrEqualTo(36), reason: step.task);
        for (final text in [step.say, step.done, ?step.wrong]) {
          expect(text.length, lessThanOrEqualTo(135), reason: text);
        }
      });
    }
  }

  Verdict play(String lesson, int step, String moves) {
    final practice = Practice(
      rulesLessons.firstWhere((l) => l.id == lesson).steps[step - 1],
    )..begin();
    late Verdict verdict;
    for (final uci in moves.split(' ')) {
      verdict = practice.play(Move.parse(uci)!);
    }
    return verdict;
  }

  test('Answers slips', () {
    // The queen stops in front of the rook.
    expect(play('queen', 2, 'a1a4').reply?.uci, 'd4a4');
    expect(play('taking', 2, 'd4d7').reply?.uci, 'd8d7');
    expect(play('check', 3, 'd1d7').reply?.uci, 'e8d7');
    expect(play('check', 1, 'a1a2').say, contains('does not attack'));
    expect(play('draw', 1, 'g1g6').say, startsWith('Stalemate'));
    expect(play('mate', 1, 'e1e7').say, contains('not even check'));
    // The pawn walks past what it should take.
    expect(play('pawn', 3, 'e2e3').outcome, Outcome.wrong);
  });
}
