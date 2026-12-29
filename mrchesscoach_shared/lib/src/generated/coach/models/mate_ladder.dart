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
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart' as _ipxd6h6s;
import 'package:serverpod_serialization/serverpod_serialization.dart' as _iss;

/// The levels of "Checkmate in 1", 2, 3 or 4+, and how far the player is.
abstract class MateLadder
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  MateLadder._({
    required this.mateIn,
    required this.levels,
    required this.chapterLevels,
    required this.nextLevel,
    required this.stars,
    required this.totalStars,
  });

  factory MateLadder({
    required int mateIn,
    required int levels,
    required int chapterLevels,
    required int nextLevel,
    required List<int> stars,
    required int totalStars,
  }) = _MateLadderImpl;

  factory MateLadder.fromJson(Map<String, dynamic> jsonSerialization) {
    return MateLadder(
      mateIn: jsonSerialization['mateIn'] as int,
      levels: jsonSerialization['levels'] as int,
      chapterLevels: jsonSerialization['chapterLevels'] as int,
      nextLevel: jsonSerialization['nextLevel'] as int,
      stars: _ipxd6h6s.Protocol().deserialize<List<int>>(
        jsonSerialization['stars'],
      ),
      totalStars: jsonSerialization['totalStars'] as int,
    );
  }

  int mateIn;

  int levels;

  /// Levels in each of its chapters, which get harder. The first level of every
  /// chapter is open, the others open one after the other.
  int chapterLevels;

  /// Where to go on: the first unsolved level after the one played last, or
  /// one past the last.
  int nextLevel;

  /// Stars of every level from 1 to the last solved one, 0 for unsolved ones.
  List<int> stars;

  int totalStars;

  /// Returns a shallow copy of this [MateLadder]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  MateLadder copyWith({
    int? mateIn,
    int? levels,
    int? chapterLevels,
    int? nextLevel,
    List<int>? stars,
    int? totalStars,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MateLadder',
      'mateIn': mateIn,
      'levels': levels,
      'chapterLevels': chapterLevels,
      'nextLevel': nextLevel,
      'stars': stars.toJson(),
      'totalStars': totalStars,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MateLadder',
      'mateIn': mateIn,
      'levels': levels,
      'chapterLevels': chapterLevels,
      'nextLevel': nextLevel,
      'stars': stars.toJson(),
      'totalStars': totalStars,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _MateLadderImpl extends MateLadder {
  _MateLadderImpl({
    required int mateIn,
    required int levels,
    required int chapterLevels,
    required int nextLevel,
    required List<int> stars,
    required int totalStars,
  }) : super._(
         mateIn: mateIn,
         levels: levels,
         chapterLevels: chapterLevels,
         nextLevel: nextLevel,
         stars: stars,
         totalStars: totalStars,
       );

  /// Returns a shallow copy of this [MateLadder]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  MateLadder copyWith({
    int? mateIn,
    int? levels,
    int? chapterLevels,
    int? nextLevel,
    List<int>? stars,
    int? totalStars,
  }) {
    return MateLadder(
      mateIn: mateIn ?? this.mateIn,
      levels: levels ?? this.levels,
      chapterLevels: chapterLevels ?? this.chapterLevels,
      nextLevel: nextLevel ?? this.nextLevel,
      stars: stars ?? this.stars.map((e0) => e0).toList(),
      totalStars: totalStars ?? this.totalStars,
    );
  }
}
