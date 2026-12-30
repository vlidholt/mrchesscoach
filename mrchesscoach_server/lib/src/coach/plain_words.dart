import 'package:dartchess/dartchess.dart';

import '../generated/protocol.dart';
import 'position_facts.dart';

/// What the coach says about a move when he has to find the words himself:
/// without the language model, such as offline. Everything he says is read off
/// the analysed lines, so it is always true.
class PlainWords {
  PlainWords(this.analysis, this.before, this.after);

  final MoveAnalysis analysis;
  final Position before;
  final Position after;

  /// Whether the player made the move. If not, it is the coach's own.
  bool get _yours => analysis.byPlayer;
  String get _my => _yours ? 'your' : 'my';
  String get _me => _yours ? 'you' : 'me';
  String get _they => _yours ? 'I' : 'you';
  String get _their => _yours ? 'my' : 'your';

  bool get _slip => switch (analysis.classification) {
    MoveClass.inaccuracy ||
    MoveClass.mistake ||
    MoveClass.miss ||
    MoveClass.blunder => true,
    _ => false,
  };

  late final _punished = _Outcome(after, analysis.replyLine);
  late final _better = _Outcome(before, analysis.bestLine);

  String? get _best =>
      analysis.bestSan == analysis.san ? null : analysis.bestSan;

  String headline() {
    if (_slip) {
      if (_punished.mates) return 'That walks into checkmate';
      if (_better.mates) return 'There was a checkmate!';
      if (_punished.takesForFree) return 'The ${_punished.taken} is lost';
      if (_punished.gain >= 2) return 'That costs ${_worth(_punished.gain)}';
      if (_better.takesForFree) return 'A free ${_better.taken} got away';
      if (_better.gain >= 2) return 'There was more to win';
    }
    return switch (analysis.classification) {
      MoveClass.brilliant => 'A brilliant sacrifice!',
      MoveClass.great => 'The only good move',
      MoveClass.best => 'The very best move',
      MoveClass.excellent => 'Excellent, nearly perfect',
      MoveClass.good => 'A solid move',
      MoveClass.book => 'A known opening move',
      MoveClass.inaccuracy => 'A little imprecise',
      MoveClass.mistake => 'This makes life harder',
      MoveClass.miss => 'A chance slipped by',
      MoveClass.blunder => 'This changes the game',
    };
  }

  String explanation() {
    if (_slip) return [_harm(), ?_cure()].join(' ');
    final san = analysis.san;
    final own = _Outcome(before, [san, ...analysis.replyLine]);
    if (san.contains('#')) return '$san is checkmate. There is no way out!';
    if (own.mates) return '$san leads to checkmate by force.';
    if (own.takesForFree) {
      return '$san simply wins $_their ${own.taken}.';
    }
    if (own.gain >= 2) return '$san wins ${_worth(own.gain)} by force.';
    return switch (analysis.classification) {
      MoveClass.book =>
        '$san is a tried and tested opening move. Many games have started '
            'this way.',
      MoveClass.brilliant =>
        '$san gives something up and gets more back. Not many would see it.',
      MoveClass.great => 'Only $san keeps everything together here.',
      _ => '$san${_purpose()}',
    };
  }

  /// What the coach is up to when he threatens [line], played from [start]
  /// as if it were his turn.
  static String threat(Position start, List<String> line) {
    final plan = _Outcome(start, line);
    final san = line.first;
    if (plan.mates) {
      return line.length == 1
          ? 'Careful! I am threatening $san, and that is checkmate.'
          : 'Careful! With $san I would force checkmate.';
    }
    if (plan.takesForFree) {
      return 'I want to take your ${plan.taken} with $san.';
    }
    if (plan.gain >= 1) return 'With $san I would win ${_worth(plan.gain)}.';
    return 'I would love to play $san. Can you make it less attractive?';
  }

  /// An answer to one of the common questions about [position], or null if
  /// [question] is another one. [lines] are the best lines from here.
  static String? answer(
    String question,
    Position position,
    Side student,
    List<List<String>> lines,
  ) {
    final q = question.toLowerCase();
    if (q.contains('king') && q.contains('safe')) {
      return _kingSafety(position, student);
    }
    if (q.contains('opponent') || q.contains('threat')) {
      final best = lines.firstOrNull;
      if (best == null || best.isEmpty) return null;
      if (position.turn != student) {
        return 'I would expect ${best.first} next.';
      }
      if (best.length < 2) return null;
      return 'If you play ${best.first}, the best answer is ${best[1]}. '
          'Be ready for that one.';
    }
    if (q.contains('improve')) return _toImprove(position, student);
    if (q.contains('undefended') || q.contains('loose')) {
      final yours = loosePieces(position, student);
      final theirs = loosePieces(position, student.opposite);
      return [
        yours.isEmpty
            ? 'Your pieces are all looked after.'
            : 'Keep an eye on your ${_list(yours)}.',
        theirs.isEmpty
            ? 'So are the others.'
            : 'On the other side, look at the ${_list(theirs)}.',
      ].join(' ');
    }
    return null;
  }

  static String _list(List<String> items) => items.length == 1
      ? items.single
      : '${items.take(items.length - 1).join(', ')} and ${items.last}';

  static String? _kingSafety(Position position, Side student) {
    final board = position.board;
    final king = board.kingOf(student);
    if (king == null) return null;
    final other = student.opposite;
    if (board.attacksTo(king, other).isNotEmpty) {
      return 'You are in check, so your king comes first now.';
    }
    final around = attacks(
      Piece(color: student, role: Role.king),
      king,
      SquareSet.empty,
    ).squares;
    final attacked = around
        .where((s) => board.attacksTo(s, other).isNotEmpty)
        .length;
    final pawns = around.where((s) {
      final piece = board.pieceAt(s);
      return piece?.color == student && piece?.role == Role.pawn;
    }).length;
    final centre = king.file >= 3 && king.file <= 4;
    if (attacked >= 3) {
      return 'Not really. $attacked of the squares around it are under fire, '
          'so bring a defender closer.';
    }
    if (centre && gamePhase(position, 0) != 'endgame') {
      return position.castles.castlingRights.squares.any(
            (s) => s.rank == king.rank,
          )
          ? 'For now, but the middle is no place to stay. Castle soon.'
          : 'It is a bit exposed in the middle. Keep pieces close to it.';
    }
    return pawns >= 2
        ? 'Yes. It has $pawns pawns around it, so leave them where they are.'
        : 'It is fine right now, but it has few pawns around it. Watch the '
              'checks.';
  }

  static String? _toImprove(Position position, Side student) {
    final board = position.board;
    final home = student == Side.white ? 0 : 7;
    ({int moves, String name, bool home})? worst;
    for (final (square, piece) in board.pieces) {
      if (piece.color != student ||
          piece.role == Role.pawn ||
          piece.role == Role.king ||
          piece.role == Role.queen) {
        continue;
      }
      final moves = attacks(
        piece,
        square,
        board.occupied,
      ).squares.where((s) => board.pieceAt(s)?.color != student).length;
      // A rook in its corner is less urgent than a sleeping knight or bishop.
      final weight = moves + (piece.role == Role.rook ? 3 : 0);
      if (worst == null || weight < worst.moves) {
        worst = (
          moves: weight,
          name: '${roleName(piece.role)} on ${square.name}',
          home: square.rank == home,
        );
      }
    }
    if (worst == null) return null;
    return worst.home
        ? 'The ${worst.name}. It is still at home and has little to do.'
        : 'The ${worst.name}. It has the fewest good squares of them all.';
  }

  String _harm() {
    final san = analysis.san;
    if (_punished.mates) {
      return _punished.line.length == 1
          ? 'After $san, ${_punished.line.first} is checkmate.'
          : 'After $san, ${_punished.line.first} leads to checkmate by '
                'force.';
    }
    if (_punished.takesForFree) {
      return 'Now $_they can take $_my ${_punished.taken} with '
          '${_punished.line.first}, for nothing in return.';
    }
    if (_punished.gain >= 1) {
      return 'After ${_punished.line.first}, $san costs $_me '
          '${_worth(_punished.gain)}.';
    }
    if (_punished.line.isNotEmpty) {
      return '$san leaves $_me worse off after ${_punished.line.first}.';
    }
    return '$san is not the best here.';
  }

  String? _cure() {
    final best = _best;
    if (best == null) return null;
    if (_better.mates) {
      return _better.line.length == 1
          ? '$best was checkmate!'
          : '$best would have forced checkmate.';
    }
    if (_better.takesForFree) {
      return '$best would have won $_their ${_better.taken}.';
    }
    if (_better.gain >= 1) {
      return '$best would have won ${_worth(_better.gain)}.';
    }
    if (_punished.takesForFree || _punished.gain >= 2 || _punished.mates) {
      return '$best would have kept everything safe.';
    }
    return '$best was stronger.';
  }

  /// What a quiet good move does for the position.
  String _purpose() {
    final san = analysis.san;
    if (san.startsWith('O-O')) return ' brings the king to safety.';
    if (san.contains('+')) return ' gives check and keeps the pressure on.';
    if (san.contains('x')) return ' is a good trade.';
    final move = Move.parse(analysis.uci);
    if (move is! NormalMove) return ' is a good move.';
    final role = before.board.pieceAt(move.from)?.role;
    final home = move.from.rank == (before.turn == Side.white ? 0 : 7);
    final centre = const {'d4', 'e4', 'd5', 'e5'}.contains(move.to.name);
    if (role == Role.pawn && centre) return ' takes space in the centre.';
    if (home && (role == Role.knight || role == Role.bishop)) {
      return ' brings a new piece into the game.';
    }
    if (role == Role.rook) return ' gives the rook something to do.';
    return ' keeps everything under control.';
  }

  /// About how much was won, in pieces rather than numbers.
  static String _worth(int pawns) => switch (pawns) {
    <= 1 => 'a pawn',
    2 => 'two pawns',
    3 || 4 => 'a piece',
    5 || 6 => 'a rook',
    7 || 8 => 'a lot',
    _ => 'a queen',
  };
}

/// What the side to move gets out of a line.
class _Outcome {
  _Outcome(Position start, this.line) {
    if (line.isEmpty) return;
    final uci = _uci(start, line);
    final end = playLine(start, uci);
    mates = end.isCheckmate && end.turn != start.turn;
    gain =
        materialBalance(end, start.turn) - materialBalance(start, start.turn);
    final first = Move.parse(uci.firstOrNull ?? '');
    if (first is! NormalMove) return;
    final piece = start.board.pieceAt(first.to);
    if (piece == null || piece.color == start.turn) return;
    taken = '${roleName(piece.role)} on ${first.to.name}';
    takesForFree = gain >= pieceValues[piece.role]!;
  }

  final List<String> line;
  bool mates = false;
  int gain = 0;
  String? taken;

  /// The first move takes a piece, and nothing is lost for it.
  bool takesForFree = false;

  static List<String> _uci(Position start, List<String> line) {
    final uci = <String>[];
    var position = start;
    for (final san in line) {
      final move = position.parseSan(san);
      if (move == null) break;
      uci.add(move.uci);
      position = position.play(move);
    }
    return uci;
  }
}
