import 'package:dartchess/dartchess.dart';
import 'package:mrchesscoach_server/src/generated/protocol.dart';
import 'package:mrchesscoach_server/src/coach/plain_words.dart';
import 'package:test/test.dart';

PlainWords words(
  List<String> game,
  String san,
  MoveClass verdict, {
  List<String> reply = const [],
  List<String> best = const [],
  bool byPlayer = true,
}) {
  Position before = Chess.initial;
  for (final m in game) {
    before = before.play(before.parseSan(m)!);
  }
  final move = before.parseSan(san)!;
  return PlainWords(
    MoveAnalysis(
      gameId: 1,
      ply: game.length,
      byPlayer: byPlayer,
      uci: move.uci,
      san: san,
      fenBefore: before.fen,
      classification: verdict,
      winBefore: 50,
      winAfter: 10,
      accuracy: 40,
      bestUci: best.isEmpty ? null : before.parseSan(best.first)!.uci,
      bestSan: best.firstOrNull,
      bestLine: best,
      replyLine: reply,
    ),
    before,
    before.play(move),
  );
}

void main() {
  test('a lost queen is named, in the coach\'s voice', () {
    final w = words(
      ['e4', 'd5', 'exd5', 'Qxd5'],
      'Qh5',
      MoveClass.blunder,
      reply: ['Qxh5', 'Nc3', 'Qg4'],
      best: ['Nc3', 'Qa5'],
    );
    expect(w.headline(), 'The queen on h5 is lost');
    expect(
      w.explanation(),
      'Now I can take your queen on h5 with Qxh5, for nothing in return. '
      'Nc3 would have kept everything safe.',
    );
  });

  test('checkmates are seen from both sides', () {
    final walked = words(
      ['f3', 'e5'],
      'g4',
      MoveClass.blunder,
      reply: ['Qh4#'],
      best: ['e4'],
    );
    expect(walked.headline(), 'That walks into checkmate');
    expect(walked.explanation(), startsWith('After g4, Qh4# is checkmate.'));
    final missed = words(
      ['f3', 'e5', 'g4'],
      'Nc6',
      MoveClass.miss,
      reply: ['e4'],
      best: ['Qh4#'],
    );
    expect(missed.headline(), 'There was a checkmate!');
    expect(missed.explanation(), endsWith('Qh4# was checkmate!'));
  });

  test('his own slips are his', () {
    final w = words(
      ['e4', 'd5', 'exd5', 'Qxd5', 'Nc3'],
      'Qe5+',
      MoveClass.inaccuracy,
      reply: ['Be2'],
      best: ['Qa5'],
      byPlayer: false,
    );
    expect(w.explanation(), startsWith('Qe5+ leaves me worse off'));
  });

  test('good moves get a reason', () {
    expect(
      words(['e4', 'e5'], 'Nf3', MoveClass.best).explanation(),
      'Nf3 brings a new piece into the game.',
    );
    expect(
      words([], 'e4', MoveClass.excellent).explanation(),
      'e4 takes space in the centre.',
    );
  });

  test('threats are said in the first person', () {
    Position p = Chess.initial;
    for (final m in ['f3', 'e5', 'g4']) {
      p = p.play(p.parseSan(m)!);
    }
    expect(PlainWords.threat(p, ['Qh4#']), contains('that is checkmate'));
  });

  test('common questions get an answer of their own', () {
    final p = Chess.initial;
    expect(
      PlainWords.answer('Is my king safe?', p, Side.white, const []),
      contains('Castle soon'),
    );
    expect(
      PlainWords.answer('Which piece should I improve?', p, Side.white, []),
      contains('still at home'),
    );
    expect(
      PlainWords.answer('What is my opponent up to?', p, Side.white, [
        ['e4', 'e5'],
      ]),
      contains('the best answer is e5'),
    );
    expect(PlainWords.answer('Hello?', p, Side.white, const []), isNull);
  });
}
