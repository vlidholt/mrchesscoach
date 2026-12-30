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

/// Everything the progress screen shows.
abstract class PlayerProgress
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PlayerProgress._({
    required this.gamesPlayed,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.recentAccuracy,
    this.averageAccuracy,
    required this.puzzleRating,
    required this.puzzleRatingHistory,
    required this.puzzlesSolved,
    required this.puzzlesFailed,
    required this.puzzleStreak,
    required this.bestPuzzleStreak,
    required this.dayStreak,
    required this.classTotals,
    required this.lessonsCompleted,
    required this.openingsCompleted,
  });

  factory PlayerProgress({
    required int gamesPlayed,
    required int wins,
    required int draws,
    required int losses,
    required List<double> recentAccuracy,
    double? averageAccuracy,
    required int puzzleRating,
    required List<int> puzzleRatingHistory,
    required int puzzlesSolved,
    required int puzzlesFailed,
    required int puzzleStreak,
    required int bestPuzzleStreak,
    required int dayStreak,
    required Map<String, int> classTotals,
    required int lessonsCompleted,
    required int openingsCompleted,
  }) = _PlayerProgressImpl;

  factory PlayerProgress.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlayerProgress(
      gamesPlayed: jsonSerialization['gamesPlayed'] as int,
      wins: jsonSerialization['wins'] as int,
      draws: jsonSerialization['draws'] as int,
      losses: jsonSerialization['losses'] as int,
      recentAccuracy: _iqtjiupe.Protocol().deserialize<List<double>>(
        jsonSerialization['recentAccuracy'],
      ),
      averageAccuracy: (jsonSerialization['averageAccuracy'] as num?)
          ?.toDouble(),
      puzzleRating: jsonSerialization['puzzleRating'] as int,
      puzzleRatingHistory: _iqtjiupe.Protocol().deserialize<List<int>>(
        jsonSerialization['puzzleRatingHistory'],
      ),
      puzzlesSolved: jsonSerialization['puzzlesSolved'] as int,
      puzzlesFailed: jsonSerialization['puzzlesFailed'] as int,
      puzzleStreak: jsonSerialization['puzzleStreak'] as int,
      bestPuzzleStreak: jsonSerialization['bestPuzzleStreak'] as int,
      dayStreak: jsonSerialization['dayStreak'] as int,
      classTotals: _iqtjiupe.Protocol().deserialize<Map<String, int>>(
        jsonSerialization['classTotals'],
      ),
      lessonsCompleted: jsonSerialization['lessonsCompleted'] as int,
      openingsCompleted: jsonSerialization['openingsCompleted'] as int,
    );
  }

  int gamesPlayed;

  int wins;

  int draws;

  int losses;

  /// Accuracy of recent games, oldest first.
  List<double> recentAccuracy;

  double? averageAccuracy;

  int puzzleRating;

  /// Puzzle rating after each recent attempt, oldest first.
  List<int> puzzleRatingHistory;

  int puzzlesSolved;

  int puzzlesFailed;

  int puzzleStreak;

  int bestPuzzleStreak;

  /// Days in a row with activity.
  int dayStreak;

  /// Totals of each classification over the player's games, by name.
  Map<String, int> classTotals;

  int lessonsCompleted;

  int openingsCompleted;

  /// Returns a shallow copy of this [PlayerProgress]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PlayerProgress copyWith({
    int? gamesPlayed,
    int? wins,
    int? draws,
    int? losses,
    List<double>? recentAccuracy,
    double? averageAccuracy,
    int? puzzleRating,
    List<int>? puzzleRatingHistory,
    int? puzzlesSolved,
    int? puzzlesFailed,
    int? puzzleStreak,
    int? bestPuzzleStreak,
    int? dayStreak,
    Map<String, int>? classTotals,
    int? lessonsCompleted,
    int? openingsCompleted,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlayerProgress',
      'gamesPlayed': gamesPlayed,
      'wins': wins,
      'draws': draws,
      'losses': losses,
      'recentAccuracy': recentAccuracy.toJson(),
      if (averageAccuracy != null) 'averageAccuracy': averageAccuracy,
      'puzzleRating': puzzleRating,
      'puzzleRatingHistory': puzzleRatingHistory.toJson(),
      'puzzlesSolved': puzzlesSolved,
      'puzzlesFailed': puzzlesFailed,
      'puzzleStreak': puzzleStreak,
      'bestPuzzleStreak': bestPuzzleStreak,
      'dayStreak': dayStreak,
      'classTotals': classTotals.toJson(),
      'lessonsCompleted': lessonsCompleted,
      'openingsCompleted': openingsCompleted,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PlayerProgress',
      'gamesPlayed': gamesPlayed,
      'wins': wins,
      'draws': draws,
      'losses': losses,
      'recentAccuracy': recentAccuracy.toJson(),
      if (averageAccuracy != null) 'averageAccuracy': averageAccuracy,
      'puzzleRating': puzzleRating,
      'puzzleRatingHistory': puzzleRatingHistory.toJson(),
      'puzzlesSolved': puzzlesSolved,
      'puzzlesFailed': puzzlesFailed,
      'puzzleStreak': puzzleStreak,
      'bestPuzzleStreak': bestPuzzleStreak,
      'dayStreak': dayStreak,
      'classTotals': classTotals.toJson(),
      'lessonsCompleted': lessonsCompleted,
      'openingsCompleted': openingsCompleted,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PlayerProgressImpl extends PlayerProgress {
  _PlayerProgressImpl({
    required int gamesPlayed,
    required int wins,
    required int draws,
    required int losses,
    required List<double> recentAccuracy,
    double? averageAccuracy,
    required int puzzleRating,
    required List<int> puzzleRatingHistory,
    required int puzzlesSolved,
    required int puzzlesFailed,
    required int puzzleStreak,
    required int bestPuzzleStreak,
    required int dayStreak,
    required Map<String, int> classTotals,
    required int lessonsCompleted,
    required int openingsCompleted,
  }) : super._(
         gamesPlayed: gamesPlayed,
         wins: wins,
         draws: draws,
         losses: losses,
         recentAccuracy: recentAccuracy,
         averageAccuracy: averageAccuracy,
         puzzleRating: puzzleRating,
         puzzleRatingHistory: puzzleRatingHistory,
         puzzlesSolved: puzzlesSolved,
         puzzlesFailed: puzzlesFailed,
         puzzleStreak: puzzleStreak,
         bestPuzzleStreak: bestPuzzleStreak,
         dayStreak: dayStreak,
         classTotals: classTotals,
         lessonsCompleted: lessonsCompleted,
         openingsCompleted: openingsCompleted,
       );

  /// Returns a shallow copy of this [PlayerProgress]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PlayerProgress copyWith({
    int? gamesPlayed,
    int? wins,
    int? draws,
    int? losses,
    List<double>? recentAccuracy,
    Object? averageAccuracy = _Undefined,
    int? puzzleRating,
    List<int>? puzzleRatingHistory,
    int? puzzlesSolved,
    int? puzzlesFailed,
    int? puzzleStreak,
    int? bestPuzzleStreak,
    int? dayStreak,
    Map<String, int>? classTotals,
    int? lessonsCompleted,
    int? openingsCompleted,
  }) {
    return PlayerProgress(
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      wins: wins ?? this.wins,
      draws: draws ?? this.draws,
      losses: losses ?? this.losses,
      recentAccuracy:
          recentAccuracy ?? this.recentAccuracy.map((e0) => e0).toList(),
      averageAccuracy: averageAccuracy is double?
          ? averageAccuracy
          : this.averageAccuracy,
      puzzleRating: puzzleRating ?? this.puzzleRating,
      puzzleRatingHistory:
          puzzleRatingHistory ??
          this.puzzleRatingHistory.map((e0) => e0).toList(),
      puzzlesSolved: puzzlesSolved ?? this.puzzlesSolved,
      puzzlesFailed: puzzlesFailed ?? this.puzzlesFailed,
      puzzleStreak: puzzleStreak ?? this.puzzleStreak,
      bestPuzzleStreak: bestPuzzleStreak ?? this.bestPuzzleStreak,
      dayStreak: dayStreak ?? this.dayStreak,
      classTotals:
          classTotals ??
          this.classTotals.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
      lessonsCompleted: lessonsCompleted ?? this.lessonsCompleted,
      openingsCompleted: openingsCompleted ?? this.openingsCompleted,
    );
  }
}
