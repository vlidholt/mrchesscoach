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

/// What the puzzle menu shows.
abstract class PuzzleHome
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  PuzzleHome._({
    required this.ladders,
    required this.currentMateIn,
    this.dailyStars,
    required this.dailyStreak,
    required this.puzzleRating,
    required this.mistakesToReview,
  });

  factory PuzzleHome({
    required List<_ipxd6h6s.MateLadder> ladders,
    required int currentMateIn,
    int? dailyStars,
    required int dailyStreak,
    required int puzzleRating,
    required int mistakesToReview,
  }) = _PuzzleHomeImpl;

  factory PuzzleHome.fromJson(Map<String, dynamic> jsonSerialization) {
    return PuzzleHome(
      ladders: _ipxd6h6s.Protocol().deserialize<List<_ipxd6h6s.MateLadder>>(
        jsonSerialization['ladders'],
      ),
      currentMateIn: jsonSerialization['currentMateIn'] as int,
      dailyStars: jsonSerialization['dailyStars'] as int?,
      dailyStreak: jsonSerialization['dailyStreak'] as int,
      puzzleRating: jsonSerialization['puzzleRating'] as int,
      mistakesToReview: jsonSerialization['mistakesToReview'] as int,
    );
  }

  List<_ipxd6h6s.MateLadder> ladders;

  /// The ladder played last, which the big button continues.
  int currentMateIn;

  /// Stars on today's puzzle, or null when it is still waiting.
  int? dailyStars;

  int dailyStreak;

  int puzzleRating;

  int mistakesToReview;

  /// Returns a shallow copy of this [PuzzleHome]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  PuzzleHome copyWith({
    List<_ipxd6h6s.MateLadder>? ladders,
    int? currentMateIn,
    int? dailyStars,
    int? dailyStreak,
    int? puzzleRating,
    int? mistakesToReview,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PuzzleHome',
      'ladders': ladders.toJson(valueToJson: (v) => v.toJson()),
      'currentMateIn': currentMateIn,
      if (dailyStars != null) 'dailyStars': dailyStars,
      'dailyStreak': dailyStreak,
      'puzzleRating': puzzleRating,
      'mistakesToReview': mistakesToReview,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PuzzleHome',
      'ladders': ladders.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'currentMateIn': currentMateIn,
      if (dailyStars != null) 'dailyStars': dailyStars,
      'dailyStreak': dailyStreak,
      'puzzleRating': puzzleRating,
      'mistakesToReview': mistakesToReview,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PuzzleHomeImpl extends PuzzleHome {
  _PuzzleHomeImpl({
    required List<_ipxd6h6s.MateLadder> ladders,
    required int currentMateIn,
    int? dailyStars,
    required int dailyStreak,
    required int puzzleRating,
    required int mistakesToReview,
  }) : super._(
         ladders: ladders,
         currentMateIn: currentMateIn,
         dailyStars: dailyStars,
         dailyStreak: dailyStreak,
         puzzleRating: puzzleRating,
         mistakesToReview: mistakesToReview,
       );

  /// Returns a shallow copy of this [PuzzleHome]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  PuzzleHome copyWith({
    List<_ipxd6h6s.MateLadder>? ladders,
    int? currentMateIn,
    Object? dailyStars = _Undefined,
    int? dailyStreak,
    int? puzzleRating,
    int? mistakesToReview,
  }) {
    return PuzzleHome(
      ladders: ladders ?? this.ladders.map((e0) => e0.copyWith()).toList(),
      currentMateIn: currentMateIn ?? this.currentMateIn,
      dailyStars: dailyStars is int? ? dailyStars : this.dailyStars,
      dailyStreak: dailyStreak ?? this.dailyStreak,
      puzzleRating: puzzleRating ?? this.puzzleRating,
      mistakesToReview: mistakesToReview ?? this.mistakesToReview,
    );
  }
}
