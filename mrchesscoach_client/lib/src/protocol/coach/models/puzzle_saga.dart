/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:mrchesscoach_client/src/protocol/protocol.dart' as _iqtjiupe;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// The levels of one difficulty, played one after the other. Checkmates in 1,
/// 2, 3 and more moves are mixed.
abstract class PuzzleSaga
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PuzzleSaga._({
    required this.difficulty,
    required this.levels,
    required this.nextLevel,
    this.nextMateIn,
    required this.stars,
    required this.skipped,
    required this.solved,
    required this.totalStars,
  });

  factory PuzzleSaga({
    required int difficulty,
    required int levels,
    required int nextLevel,
    int? nextMateIn,
    required List<int> stars,
    required List<int> skipped,
    required int solved,
    required int totalStars,
  }) = _PuzzleSagaImpl;

  factory PuzzleSaga.fromJson(Map<String, dynamic> jsonSerialization) {
    return PuzzleSaga(
      difficulty: jsonSerialization['difficulty'] as int,
      levels: jsonSerialization['levels'] as int,
      nextLevel: jsonSerialization['nextLevel'] as int,
      nextMateIn: jsonSerialization['nextMateIn'] as int?,
      stars: _iqtjiupe.Protocol().deserialize<List<int>>(
        jsonSerialization['stars'],
      ),
      skipped: _iqtjiupe.Protocol().deserialize<List<int>>(
        jsonSerialization['skipped'],
      ),
      solved: jsonSerialization['solved'] as int,
      totalStars: jsonSerialization['totalStars'] as int,
    );
  }

  /// 0 easy, 1 medium, 2 hard, 3 expert.
  int difficulty;

  int levels;

  /// Where to go on: the first level that is neither solved nor skipped, or
  /// one past the last.
  int nextLevel;

  /// Moves to checkmate in the next level, null at the end.
  int? nextMateIn;

  /// Stars of the levels from 1 up to the last one played, 0 for those that
  /// are not solved.
  List<int> stars;

  /// The levels that were skipped and wait for another try.
  List<int> skipped;

  int solved;

  int totalStars;

  /// Returns a shallow copy of this [PuzzleSaga]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PuzzleSaga copyWith({
    int? difficulty,
    int? levels,
    int? nextLevel,
    int? nextMateIn,
    List<int>? stars,
    List<int>? skipped,
    int? solved,
    int? totalStars,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PuzzleSaga',
      'difficulty': difficulty,
      'levels': levels,
      'nextLevel': nextLevel,
      if (nextMateIn != null) 'nextMateIn': nextMateIn,
      'stars': stars.toJson(),
      'skipped': skipped.toJson(),
      'solved': solved,
      'totalStars': totalStars,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PuzzleSaga',
      'difficulty': difficulty,
      'levels': levels,
      'nextLevel': nextLevel,
      if (nextMateIn != null) 'nextMateIn': nextMateIn,
      'stars': stars.toJson(),
      'skipped': skipped.toJson(),
      'solved': solved,
      'totalStars': totalStars,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PuzzleSagaImpl extends PuzzleSaga {
  _PuzzleSagaImpl({
    required int difficulty,
    required int levels,
    required int nextLevel,
    int? nextMateIn,
    required List<int> stars,
    required List<int> skipped,
    required int solved,
    required int totalStars,
  }) : super._(
         difficulty: difficulty,
         levels: levels,
         nextLevel: nextLevel,
         nextMateIn: nextMateIn,
         stars: stars,
         skipped: skipped,
         solved: solved,
         totalStars: totalStars,
       );

  /// Returns a shallow copy of this [PuzzleSaga]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PuzzleSaga copyWith({
    int? difficulty,
    int? levels,
    int? nextLevel,
    Object? nextMateIn = _Undefined,
    List<int>? stars,
    List<int>? skipped,
    int? solved,
    int? totalStars,
  }) {
    return PuzzleSaga(
      difficulty: difficulty ?? this.difficulty,
      levels: levels ?? this.levels,
      nextLevel: nextLevel ?? this.nextLevel,
      nextMateIn: nextMateIn is int? ? nextMateIn : this.nextMateIn,
      stars: stars ?? this.stars.map((e0) => e0).toList(),
      skipped: skipped ?? this.skipped.map((e0) => e0).toList(),
      solved: solved ?? this.solved,
      totalStars: totalStars ?? this.totalStars,
    );
  }
}
