import '../game/chess_model.dart';

/// A position that knows the rules of chess.
///
/// Games and puzzles leave them to the server. The rules lessons cannot: they
/// show boards that no game could reach, without kings or with only one side
/// moving, and they should answer at once.
class RulesPosition {
  RulesPosition(this.board, {this.castling = '', this.passed});

  /// Reads the pieces, the side to move, the castling rights and the square
  /// that a pawn just passed.
  factory RulesPosition.fromFen(String fen) {
    final parts = fen.split(' ');
    return RulesPosition(
      BoardState.fromFen(fen),
      castling: parts.length > 2 ? parts[2] : '',
      passed: parts.length > 3 ? Square.parse(parts[3]) : null,
    );
  }

  /// A position in a game whose castling rights are not known: castling is
  /// possible as long as king and rook are at home.
  RulesPosition.of(BoardState board) : this(board, castling: 'KQkq');

  final BoardState board;

  /// `KQkq`, as in FEN.
  final String castling;

  /// Where a pawn that just went two steps can be taken in passing.
  final Square? passed;

  Side get turn => board.turn;

  static const _straight = [(1, 0), (-1, 0), (0, 1), (0, -1)];
  static const _diagonal = [(1, 1), (1, -1), (-1, 1), (-1, -1)];
  static const _jumps = [
    (1, 2), (2, 1), (2, -1), (1, -2), (-1, -2), (-2, -1), (-2, 1), (-1, 2), //
  ];

  static Square? _at(int file, int rank) =>
      file < 0 || file > 7 || rank < 0 || rank > 7
      ? null
      : Square.fromCoords(file, rank);

  /// The first piece from [from] in the direction [way], and the free squares
  /// before it.
  (Iterable<Square>, Square?) _look(Square from, (int, int) way) {
    final free = <Square>[];
    for (var i = 1; ; i++) {
      final square = _at(from.file + i * way.$1, from.rank + i * way.$2);
      if (square == null) return (free, null);
      if (board.pieces.containsKey(square)) return (free, square);
      free.add(square);
    }
  }

  /// Whether [by] could take a piece on [square].
  bool attacks(Side by, Square square) {
    bool has(int file, int rank, Role role) {
      final from = _at(file, rank);
      return from != null && board.pieces[from] == Piece(by, role);
    }

    for (final (f, r) in _jumps) {
      if (has(square.file + f, square.rank + r, Role.knight)) return true;
    }
    for (final (f, r) in [..._straight, ..._diagonal]) {
      if (has(square.file + f, square.rank + r, Role.king)) return true;
    }
    final behind = by == Side.white ? -1 : 1;
    for (final f in const [-1, 1]) {
      if (has(square.file + f, square.rank + behind, Role.pawn)) return true;
    }
    for (final (ways, role) in [
      (_straight, Role.rook),
      (_diagonal, Role.bishop),
    ]) {
      for (final way in ways) {
        final piece = board.pieces[_look(square, way).$2];
        if (piece == Piece(by, role) || piece == Piece(by, Role.queen)) {
          return true;
        }
      }
    }
    return false;
  }

  /// Whether the king of [side] is attacked. A side may have no king.
  bool isAttacked(Side side) {
    final king = board.kingOf(side);
    return king != null && attacks(side.opposite, king);
  }

  bool get inCheck => isAttacked(turn);

  /// All legal moves of the side to move.
  late final List<Move> moves = [
    for (final move in _candidates())
      if (!play(move).isAttacked(turn)) move,
  ];

  bool get isMate => inCheck && moves.isEmpty;
  bool get isStalemate => !inCheck && moves.isEmpty;

  Iterable<Move> _candidates() sync* {
    for (final MapEntry(key: from, value: piece) in board.pieces.entries) {
      if (piece.color != turn) continue;
      bool free(Square? to) => to != null && board.pieces[to] == null;
      bool enemy(Square? to) =>
          to != null && (board.pieces[to]?.color ?? turn) != turn;
      switch (piece.role) {
        case Role.pawn:
          final up = turn == Side.white ? 1 : -1;
          final last = turn == Side.white ? 7 : 0;
          final home = turn == Side.white ? 1 : 6;
          Iterable<Move> arrive(Square to) => to.rank == last
              ? [
                  for (final role in const [
                    Role.queen,
                    Role.knight,
                    Role.rook,
                    Role.bishop,
                  ])
                    Move(from, to, role),
                ]
              : [Move(from, to)];
          final one = _at(from.file, from.rank + up);
          if (free(one)) {
            yield* arrive(one!);
            final two = _at(from.file, from.rank + 2 * up);
            if (from.rank == home && free(two)) yield Move(from, two!);
          }
          for (final f in const [-1, 1]) {
            final to = _at(from.file + f, from.rank + up);
            if (enemy(to) || (to != null && to == passed)) yield* arrive(to!);
          }
        case Role.knight || Role.king:
          for (final (f, r)
              in piece.role == Role.knight
                  ? _jumps
                  : [..._straight, ..._diagonal]) {
            final to = _at(from.file + f, from.rank + r);
            if (free(to) || enemy(to)) yield Move(from, to!);
          }
          if (piece.role == Role.king) yield* _castles(from);
        case Role.bishop || Role.rook || Role.queen:
          for (final way in [
            if (piece.role != Role.bishop) ..._straight,
            if (piece.role != Role.rook) ..._diagonal,
          ]) {
            final (path, hit) = _look(from, way);
            yield* [for (final to in path) Move(from, to)];
            if (enemy(hit)) yield Move(from, hit!);
          }
      }
    }
  }

  Iterable<Move> _castles(Square king) sync* {
    final rank = turn == Side.white ? 0 : 7;
    if (king != Square.fromCoords(4, rank) || inCheck) return;
    for (final (right, way, rook) in const [('k', 1, 7), ('q', -1, 0)]) {
      final mark = turn == Side.white ? right.toUpperCase() : right;
      final corner = Square.fromCoords(rook, rank);
      if (!castling.contains(mark) ||
          board.pieces[corner] != Piece(turn, Role.rook) ||
          _look(king, (way, 0)).$2 != corner ||
          attacks(turn.opposite, Square.fromCoords(4 + way, rank))) {
        continue;
      }
      yield Move(king, Square.fromCoords(4 + 2 * way, rank));
    }
  }

  /// The position after [move], with the other side to move.
  RulesPosition play(Move move) {
    final piece = board.pieces[move.from];
    final rights = {
      for (final right in castling.split(''))
        if (switch (right) {
              'K' => ('e1', 'h1'),
              'Q' => ('e1', 'a1'),
              'k' => ('e8', 'h8'),
              'q' => ('e8', 'a8'),
              _ => null,
            }
            case (final king, final rook)
            when ![king, rook].contains(move.from.name) && move.to.name != rook)
          right,
    };
    final double =
        piece?.role == Role.pawn && (move.to.rank - move.from.rank).abs() == 2;
    return RulesPosition(
      board.play(move),
      castling: rights.join(),
      passed: double
          ? Square.fromCoords(
              move.from.file,
              (move.from.rank + move.to.rank) ~/ 2,
            )
          : null,
    );
  }

  /// The same position with [side] to move.
  RulesPosition withTurn(Side side) => side == turn
      ? this
      : RulesPosition(board.withTurn(side), castling: castling);
}
