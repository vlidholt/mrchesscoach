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

/// What a player has done, as it travels between the server and a device that
/// plays offline.
abstract class PlayerData
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  PlayerData._({
    this.stats,
    required this.games,
    required this.analyses,
    required this.trophies,
    required this.lessons,
    required this.levels,
    required this.days,
    required this.attempts,
  });

  factory PlayerData({
    _ipxd6h6s.PlayerStats? stats,
    required List<_ipxd6h6s.ChessGame> games,
    required List<_ipxd6h6s.MoveAnalysis> analyses,
    required List<_ipxd6h6s.CoachTrophy> trophies,
    required List<_ipxd6h6s.LessonProgress> lessons,
    required List<_ipxd6h6s.MateLevelResult> levels,
    required List<_ipxd6h6s.DailyResult> days,
    required List<_ipxd6h6s.PuzzleAttempt> attempts,
  }) = _PlayerDataImpl;

  factory PlayerData.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlayerData(
      stats: jsonSerialization['stats'] == null
          ? null
          : _ipxd6h6s.Protocol().deserialize<_ipxd6h6s.PlayerStats>(
              jsonSerialization['stats'],
            ),
      games: _ipxd6h6s.Protocol().deserialize<List<_ipxd6h6s.ChessGame>>(
        jsonSerialization['games'],
      ),
      analyses: _ipxd6h6s.Protocol().deserialize<List<_ipxd6h6s.MoveAnalysis>>(
        jsonSerialization['analyses'],
      ),
      trophies: _ipxd6h6s.Protocol().deserialize<List<_ipxd6h6s.CoachTrophy>>(
        jsonSerialization['trophies'],
      ),
      lessons: _ipxd6h6s.Protocol().deserialize<List<_ipxd6h6s.LessonProgress>>(
        jsonSerialization['lessons'],
      ),
      levels: _ipxd6h6s.Protocol().deserialize<List<_ipxd6h6s.MateLevelResult>>(
        jsonSerialization['levels'],
      ),
      days: _ipxd6h6s.Protocol().deserialize<List<_ipxd6h6s.DailyResult>>(
        jsonSerialization['days'],
      ),
      attempts: _ipxd6h6s.Protocol().deserialize<List<_ipxd6h6s.PuzzleAttempt>>(
        jsonSerialization['attempts'],
      ),
    );
  }

  _ipxd6h6s.PlayerStats? stats;

  List<_ipxd6h6s.ChessGame> games;

  List<_ipxd6h6s.MoveAnalysis> analyses;

  List<_ipxd6h6s.CoachTrophy> trophies;

  List<_ipxd6h6s.LessonProgress> lessons;

  List<_ipxd6h6s.MateLevelResult> levels;

  List<_ipxd6h6s.DailyResult> days;

  List<_ipxd6h6s.PuzzleAttempt> attempts;

  /// Returns a shallow copy of this [PlayerData]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  PlayerData copyWith({
    _ipxd6h6s.PlayerStats? stats = const _UndefinedPlayerData$stats(),
    List<_ipxd6h6s.ChessGame>? games,
    List<_ipxd6h6s.MoveAnalysis>? analyses,
    List<_ipxd6h6s.CoachTrophy>? trophies,
    List<_ipxd6h6s.LessonProgress>? lessons,
    List<_ipxd6h6s.MateLevelResult>? levels,
    List<_ipxd6h6s.DailyResult>? days,
    List<_ipxd6h6s.PuzzleAttempt>? attempts,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlayerData',
      if (stats != null) 'stats': stats?.toJson(),
      'games': games.toJson(valueToJson: (v) => v.toJson()),
      'analyses': analyses.toJson(valueToJson: (v) => v.toJson()),
      'trophies': trophies.toJson(valueToJson: (v) => v.toJson()),
      'lessons': lessons.toJson(valueToJson: (v) => v.toJson()),
      'levels': levels.toJson(valueToJson: (v) => v.toJson()),
      'days': days.toJson(valueToJson: (v) => v.toJson()),
      'attempts': attempts.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PlayerData',
      if (stats != null) 'stats': stats?.toJsonForProtocol(),
      'games': games.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'analyses': analyses.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'trophies': trophies.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'lessons': lessons.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'levels': levels.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'days': days.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'attempts': attempts.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _UndefinedPlayerData$stats extends _iss.UndefinedSentinel
    implements _ipxd6h6s.PlayerStats {
  const _UndefinedPlayerData$stats();
}

class _PlayerDataImpl extends PlayerData {
  _PlayerDataImpl({
    _ipxd6h6s.PlayerStats? stats,
    required List<_ipxd6h6s.ChessGame> games,
    required List<_ipxd6h6s.MoveAnalysis> analyses,
    required List<_ipxd6h6s.CoachTrophy> trophies,
    required List<_ipxd6h6s.LessonProgress> lessons,
    required List<_ipxd6h6s.MateLevelResult> levels,
    required List<_ipxd6h6s.DailyResult> days,
    required List<_ipxd6h6s.PuzzleAttempt> attempts,
  }) : super._(
         stats: stats,
         games: games,
         analyses: analyses,
         trophies: trophies,
         lessons: lessons,
         levels: levels,
         days: days,
         attempts: attempts,
       );

  /// Returns a shallow copy of this [PlayerData]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  PlayerData copyWith({
    _ipxd6h6s.PlayerStats? stats = const _UndefinedPlayerData$stats(),
    List<_ipxd6h6s.ChessGame>? games,
    List<_ipxd6h6s.MoveAnalysis>? analyses,
    List<_ipxd6h6s.CoachTrophy>? trophies,
    List<_ipxd6h6s.LessonProgress>? lessons,
    List<_ipxd6h6s.MateLevelResult>? levels,
    List<_ipxd6h6s.DailyResult>? days,
    List<_ipxd6h6s.PuzzleAttempt>? attempts,
  }) {
    return PlayerData(
      stats: stats is _iss.UndefinedSentinel ? this.stats?.copyWith() : stats,
      games: games ?? this.games.map((e0) => e0.copyWith()).toList(),
      analyses: analyses ?? this.analyses.map((e0) => e0.copyWith()).toList(),
      trophies: trophies ?? this.trophies.map((e0) => e0.copyWith()).toList(),
      lessons: lessons ?? this.lessons.map((e0) => e0.copyWith()).toList(),
      levels: levels ?? this.levels.map((e0) => e0.copyWith()).toList(),
      days: days ?? this.days.map((e0) => e0.copyWith()).toList(),
      attempts: attempts ?? this.attempts.map((e0) => e0.copyWith()).toList(),
    );
  }
}
