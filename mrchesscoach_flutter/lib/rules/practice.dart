import '../game/chess_model.dart';
import 'lessons.dart';
import 'rules.dart';

/// What came of a move.
enum Outcome {
  /// Allowed, and there is more to do.
  onward,
  done,

  /// Not the answer: it is taken back.
  wrong,
}

/// How a move was answered.
class Verdict {
  const Verdict(this.outcome, {this.star, this.say, this.reply});

  final Outcome outcome;

  /// The star that was collected.
  final Square? star;

  /// What was wrong.
  final String? say;

  /// How the coach would answer a wrong move.
  final Move? reply;
}

/// A [RulesStep] as it is being played.
class Practice {
  Practice(this.step) {
    reset();
  }

  final RulesStep step;

  late RulesPosition position;
  late Set<Square> stars;

  /// Starts the step over. The coach's first move is still to come.
  void reset() {
    position = RulesPosition.fromFen(step.fen);
    stars = {
      for (final name in step.stars.split(' '))
        if (name.isNotEmpty) Square.parse(name)!,
    };
  }

  /// Plays the coach's first move, if he has one.
  Move? begin() {
    final move = step.first == null ? null : Move.parse(step.first!);
    if (move != null) position = position.play(move);
    return move;
  }

  /// Where each of the player's pieces may go.
  Map<Square, Set<Square>> get targets {
    if (position.turn != Side.white) return const {};
    final targets = <Square, Set<Square>>{};
    for (final move in position.moves) {
      if (step.only != null &&
          position.board.pieceAt(move.from)?.role != step.only) {
        continue;
      }
      (targets[move.from] ??= {}).add(move.to);
    }
    return targets;
  }

  /// The next move to show someone who is stuck: the first of the
  /// [RulesStep.solution] that still has to be played.
  Move? get hint {
    final moves = [
      for (final uci in step.solution.split(' ')) Move.parse(uci)!,
    ];
    // Only when the pieces stand as in the solution does it lead on.
    var at = RulesPosition.fromFen(step.fen);
    if (step.first case final first?) at = at.play(Move.parse(first)!);
    for (final move in moves) {
      if (at.board.placementKey == position.board.placementKey) return move;
      at = at.play(move).withTurn(Side.white);
    }
    return null;
  }

  /// Judges [move] and plays it. After a wrong move [position] shows it
  /// nevertheless; take it back with [undo].
  Verdict play(Move move) {
    _before = position;
    final taken = position.board.pieceAt(move.to) != null;
    final after = position = position.play(move);
    final wrong = _fault(move, after, taken: taken);
    if (wrong != null) return wrong;

    final star = stars.contains(move.to) ? move.to : null;
    if (star != null) stars = {...stars}..remove(star);
    final done = switch (step.goal) {
      Goal.stars => stars.isEmpty,
      Goal.takeAll => !after.board.pieces.values.any(
        (piece) => piece.color == Side.black,
      ),
      _ => true,
    };
    if (done) return Verdict(Outcome.done, star: star);
    position = after.withTurn(Side.white);
    if (!_canFinish()) {
      return const Verdict(
        Outcome.wrong,
        say: 'Now it cannot get there any more. Pawns never turn back!',
      );
    }
    return Verdict(Outcome.onward, star: star);
  }

  late RulesPosition _before;

  /// Takes back a wrong move.
  void undo() => position = _before;

  Verdict? _fault(Move move, RulesPosition after, {required bool taken}) {
    Verdict wrong(String say, [Move? reply]) =>
        Verdict(Outcome.wrong, say: step.wrong ?? say, reply: reply);

    // Moves that lose the piece. For the king they are not even allowed.
    final capture = after.moves
        .where((reply) => reply.to == move.to)
        .firstOrNull;
    switch (step.goal) {
      case Goal.stars || Goal.takeAll:
        if (capture != null) return wrong('I would take you there!', capture);
      case Goal.takeSafely:
        if (!taken) return wrong('Take one of my pieces.');
        if (capture != null) return wrong('Guarded! I take back.', capture);
      case Goal.check:
        if (!after.inCheck) return wrong('That does not attack my king.');
        if (capture != null) {
          return wrong('Check, but I simply take you.', capture);
        }
      case Goal.mate:
        if (after.isMate) return null;
        if (after.isStalemate) {
          return wrong(
            'Stalemate! I cannot move, but I am not in check. Only a draw.',
          );
        }
        return after.inCheck
            ? wrong('Check, but I can still get away.', after.moves.first)
            : wrong('That is not even check yet.');
      case Goal.move:
        final answers = step.answers.isEmpty ? step.solution : step.answers;
        if (!answers.split(' ').contains(move.uci)) {
          return wrong('Not that one.');
        }
      case Goal.escape:
        break;
    }
    return null;
  }

  /// Whether a lone pawn, which cannot turn back, still gets everything.
  /// Other pieces always do.
  bool _canFinish() {
    bool onlyPawns(RulesPosition at) => at.board.pieces.values.every(
      (piece) => piece.color == Side.black || piece.role == Role.pawn,
    );
    bool search(RulesPosition at, Set<Square> stars) {
      final black = at.board.pieces.values.any((p) => p.color == Side.black);
      if (step.goal == Goal.stars ? stars.isEmpty : !black) return true;
      return onlyPawns(at) &&
          at.moves.any(
            (move) => search(
              at.play(move).withTurn(Side.white),
              {...stars}..remove(move.to),
            ),
          );
    }

    return !onlyPawns(position) || search(position, stars);
  }
}
