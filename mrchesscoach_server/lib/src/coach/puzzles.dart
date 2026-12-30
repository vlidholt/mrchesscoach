import 'dart:collection';
import 'dart:convert';
import 'dart:math';

import 'content/mate_levels.dart';
import 'content/puzzle_data.dart';

/// A puzzle from the Lichess puzzle database (CC0).
class Puzzle {
  const Puzzle({
    required this.id,
    required this.fen,
    required this.moves,
    required this.rating,
    required this.themes,
    required this.openingTags,
  });

  final String id;

  /// The position before the opponent's setup move.
  final String fen;

  /// The setup move followed by the solution, alternating with the
  /// opponent's replies (UCI).
  final List<String> moves;
  final int rating;
  final List<String> themes;
  final List<String> openingTags;

  /// The moves the solver has to find.
  int get solverMoves => moves.length ~/ 2;

  static Puzzle? parse(String line) {
    final f = line.split(',');
    if (f.length < 6) return null;
    return Puzzle(
      id: f[0],
      fen: f[1],
      moves: f[2].split(' '),
      rating: int.parse(f[3]),
      themes: f[4].split(' '),
      openingTags: f[5].isEmpty ? const [] : f[5].split(' '),
    );
  }
}

/// The puzzles of one length. There are thousands, so each is only read when
/// it is played.
class MateLevels extends ListBase<Puzzle> {
  MateLevels(this._lines);

  final List<String> _lines;

  @override
  int get length => _lines.length;

  @override
  set length(int value) => throw UnsupportedError('Levels do not change');

  @override
  Puzzle operator [](int index) => Puzzle.parse(_lines[index])!;

  @override
  void operator []=(int index, Puzzle value) =>
      throw UnsupportedError('Levels do not change');

  String idAt(int index) =>
      _lines[index].substring(0, _lines[index].indexOf(','));
}

/// A checkmate puzzle: its length (4 for four and more), and its place among
/// those, from 1. Results are stored by it.
typedef MateLevelId = ({int mateIn, int level});

/// A named set of puzzles shown in the trainer.
class PuzzleSet {
  const PuzzleSet(this.key, this.name, this.description, this.category);

  /// A Lichess theme, or `opening:<Family>` for an opening's traps, or
  /// `mixed` for rated puzzles of every theme.
  final String key;
  final String name;
  final String description;

  /// `tactics`, `mates`, `endgames` or `openings`.
  final String category;
}

const puzzleSetCatalog = [
  PuzzleSet(
    'mixed',
    'Rated puzzles',
    'A mix of everything, matched to your rating.',
    'tactics',
  ),
  PuzzleSet('fork', 'Forks', 'One piece attacks two at once.', 'tactics'),
  PuzzleSet(
    'pin',
    'Pins',
    'A piece cannot move without exposing something more valuable.',
    'tactics',
  ),
  PuzzleSet(
    'skewer',
    'Skewers',
    'Attack a valuable piece and win what stands behind it.',
    'tactics',
  ),
  PuzzleSet(
    'discoveredAttack',
    'Discovered attacks',
    'Move one piece to unleash another.',
    'tactics',
  ),
  PuzzleSet(
    'doubleCheck',
    'Double check',
    'Two pieces give check at once. Only the king can move.',
    'tactics',
  ),
  PuzzleSet(
    'hangingPiece',
    'Loose pieces',
    'Spot and win undefended material.',
    'tactics',
  ),
  PuzzleSet(
    'trappedPiece',
    'Trapped pieces',
    'Corner a piece that has nowhere to go.',
    'tactics',
  ),
  PuzzleSet(
    'deflection',
    'Deflection',
    'Lure a defender away from its duty.',
    'tactics',
  ),
  PuzzleSet(
    'attraction',
    'Attraction',
    'Drag a piece onto a fatal square.',
    'tactics',
  ),
  PuzzleSet(
    'capturingDefender',
    'Remove the defender',
    'Capture the piece that holds everything together.',
    'tactics',
  ),
  PuzzleSet(
    'sacrifice',
    'Sacrifices',
    'Give material to get something bigger.',
    'tactics',
  ),
  PuzzleSet(
    'xRayAttack',
    'X-ray attacks',
    'Attack through an enemy piece.',
    'tactics',
  ),
  PuzzleSet(
    'intermezzo',
    'In-between moves',
    'Insert a stronger move before the expected one.',
    'tactics',
  ),
  PuzzleSet(
    'clearance',
    'Clearance',
    'Clear a square or line for another piece.',
    'tactics',
  ),
  PuzzleSet(
    'interference',
    'Interference',
    'Block the line between two enemy pieces.',
    'tactics',
  ),
  PuzzleSet(
    'quietMove',
    'Quiet moves',
    'The strongest move is not a check or capture.',
    'tactics',
  ),
  PuzzleSet(
    'defensiveMove',
    'Defence',
    'Find the only move that holds.',
    'tactics',
  ),
  PuzzleSet(
    'kingsideAttack',
    'Kingside attacks',
    'Break open the castled king.',
    'tactics',
  ),
  PuzzleSet(
    'exposedKing',
    'Exposed king',
    'Punish a king without shelter.',
    'tactics',
  ),
  PuzzleSet(
    'advancedPawn',
    'Advanced pawns',
    'A pawn close to promotion changes everything.',
    'tactics',
  ),
  PuzzleSet(
    'promotion',
    'Promotion',
    'Push the pawn through to a new queen.',
    'tactics',
  ),
  PuzzleSet('mateIn1', 'Mate in 1', 'Find the checkmate in one move.', 'mates'),
  PuzzleSet('mateIn2', 'Mate in 2', 'Force checkmate in two moves.', 'mates'),
  PuzzleSet('mateIn3', 'Mate in 3', 'Force checkmate in three moves.', 'mates'),
  PuzzleSet(
    'backRankMate',
    'Back-rank mates',
    'The king is trapped behind its own pawns.',
    'mates',
  ),
  PuzzleSet(
    'smotheredMate',
    'Smothered mates',
    'A knight mates a king boxed in by its own pieces.',
    'mates',
  ),
  PuzzleSet(
    'pawnEndgame',
    'Pawn endgames',
    'Opposition, races and breakthroughs.',
    'endgames',
  ),
  PuzzleSet(
    'rookEndgame',
    'Rook endgames',
    'The most common endgame, played precisely.',
    'endgames',
  ),
  PuzzleSet(
    'bishopEndgame',
    'Bishop endgames',
    'Good bishops, bad bishops and colour complexes.',
    'endgames',
  ),
  PuzzleSet(
    'knightEndgame',
    'Knight endgames',
    'Knights are tricky. Count every jump.',
    'endgames',
  ),
  PuzzleSet(
    'queenEndgame',
    'Queen endgames',
    'Checks, shelter and promotion races.',
    'endgames',
  ),
  PuzzleSet(
    'endgame',
    'Endgame mix',
    'All kinds of endgame technique.',
    'endgames',
  ),
];

/// The puzzles compiled into the server (`content/puzzle_data.dart`).
class PuzzleCatalog {
  PuzzleCatalog._(this.puzzles, this.mateLevels)
    : _byId = {for (final p in puzzles) p.id: p},
      _levelById = {
        for (final MapEntry(key: mateIn, value: levels) in mateLevels.entries)
          for (var i = 0; i < levels.length; i++) levels.idAt(i): (mateIn, i),
      };

  /// Easy, medium, hard and expert: every length has a quarter of its levels
  /// in each.
  static const difficulties = 4;

  static PuzzleCatalog? _instance;

  /// Parses the catalog once.
  static PuzzleCatalog get instance => _instance ??= _load();

  static PuzzleCatalog _load() => PuzzleCatalog._(_parse(puzzlesCsv), {
    for (final MapEntry(:key, :value) in mateLevelsCsv.entries)
      key: MateLevels(_lines(value)),
  });

  static List<String> _lines(String csv) => [
    for (final line in const LineSplitter().convert(csv))
      if (line.isNotEmpty && !line.startsWith('#')) line,
  ];

  static List<Puzzle> _parse(String csv) => [
    for (final line in _lines(csv)) ?Puzzle.parse(line),
  ];

  final List<Puzzle> puzzles;

  /// The checkmate puzzles by the number of moves (4 stands for four and
  /// more), the easiest first.
  final Map<int, MateLevels> mateLevels;

  /// The levels of every difficulty, in the order in which they are played:
  /// which puzzle of [mateLevels] each of them is. The lengths are mixed, and
  /// every length gets harder on the way.
  ///
  /// People are in the middle of this: the order must not change.
  late final List<List<MateLevelId>> sagas = [
    for (var i = 0; i < difficulties; i++) _saga(i),
  ];

  List<MateLevelId> _saga(int difficulty) {
    const all = 1000000;
    final places = <({int at, MateLevelId id})>[];
    for (final MapEntry(key: mateIn, value: levels) in mateLevels.entries) {
      final count = levels.length ~/ difficulties;
      // The first levels of all are short; the longer ones join in later.
      final start = difficulty == 0
          ? const {1: 0, 2: 6000, 3: 14000, 4: 26000}[mateIn]!
          : 0;
      for (var i = 0; i < count; i++) {
        // Spread evenly, but not so evenly that one can tell what comes next.
        final shift = (i * 7919 + mateIn * 104729) % 1000;
        places.add((
          at: start + (all - start) * (i * 1000 + shift) ~/ (count * 1000),
          id: (mateIn: mateIn, level: difficulty * count + i + 1),
        ));
      }
    }
    places.sort((a, b) {
      final order = a.at.compareTo(b.at);
      return order != 0 ? order : a.id.mateIn.compareTo(b.id.mateIn);
    });
    return [for (final place in places) place.id];
  }

  final Map<String, Puzzle> _byId;
  final Map<String, (int, int)> _levelById;
  final _random = Random();

  /// Whether [id] is one of the tactics to practise and not only a level.
  bool isTactic(String id) => _byId.containsKey(id);

  Puzzle? byId(String id) {
    if (_byId[id] case final puzzle?) return puzzle;
    final level = _levelById[id];
    return level == null ? null : mateLevels[level.$1]![level.$2];
  }

  Iterable<Puzzle> inSet(String key) {
    if (key == 'mixed') return puzzles;
    if (key.startsWith('opening:')) {
      final family = key.substring('opening:'.length);
      return puzzles.where(
        (p) =>
            p.themes.contains('opening') && p.openingTags.firstOrNull == family,
      );
    }
    return puzzles.where((p) => p.themes.contains(key));
  }

  int countFor(String key) => inSet(key).length;

  /// A puzzle from [key] close to [rating], avoiding [recent] ids.
  Puzzle? pick(String key, int rating, Set<String> recent) {
    final candidates = inSet(key).where((p) => !recent.contains(p.id)).toList();
    if (candidates.isEmpty) {
      final all = inSet(key).toList();
      return all.isEmpty ? null : all[_random.nextInt(all.length)];
    }
    for (final window in [100, 200, 350, 600, 3000]) {
      final near = candidates
          .where((p) => (p.rating - rating).abs() <= window)
          .toList();
      if (near.length >= 3 || window == 3000) {
        if (near.isEmpty) break;
        return near[_random.nextInt(near.length)];
      }
    }
    return candidates[_random.nextInt(candidates.length)];
  }
}
