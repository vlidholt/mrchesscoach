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
import '../../coach/models/puzzle_saga.dart' as _ipzhmnwd;

/// What the page of the puzzles shows.
abstract class PuzzleHome
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PuzzleHome._({
    required this.sagas,
    required this.difficulty,
    required this.dayStreak,
  });

  factory PuzzleHome({
    required List<_ipzhmnwd.PuzzleSaga> sagas,
    required int difficulty,
    required int dayStreak,
  }) = _PuzzleHomeImpl;

  factory PuzzleHome.fromJson(Map<String, dynamic> jsonSerialization) {
    return PuzzleHome(
      sagas: _iqtjiupe.Protocol().deserialize<List<_ipzhmnwd.PuzzleSaga>>(
        jsonSerialization['sagas'],
      ),
      difficulty: jsonSerialization['difficulty'] as int,
      dayStreak: jsonSerialization['dayStreak'] as int,
    );
  }

  List<_ipzhmnwd.PuzzleSaga> sagas;

  /// The difficulty played last.
  int difficulty;

  /// Days in a row with a game or a puzzle.
  int dayStreak;

  /// Returns a shallow copy of this [PuzzleHome]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PuzzleHome copyWith({
    List<_ipzhmnwd.PuzzleSaga>? sagas,
    int? difficulty,
    int? dayStreak,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PuzzleHome',
      'sagas': sagas.toJson(valueToJson: (v) => v.toJson()),
      'difficulty': difficulty,
      'dayStreak': dayStreak,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PuzzleHome',
      'sagas': sagas.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'difficulty': difficulty,
      'dayStreak': dayStreak,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PuzzleHomeImpl extends PuzzleHome {
  _PuzzleHomeImpl({
    required List<_ipzhmnwd.PuzzleSaga> sagas,
    required int difficulty,
    required int dayStreak,
  }) : super._(
         sagas: sagas,
         difficulty: difficulty,
         dayStreak: dayStreak,
       );

  /// Returns a shallow copy of this [PuzzleHome]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PuzzleHome copyWith({
    List<_ipzhmnwd.PuzzleSaga>? sagas,
    int? difficulty,
    int? dayStreak,
  }) {
    return PuzzleHome(
      sagas: sagas ?? this.sagas.map((e0) => e0.copyWith()).toList(),
      difficulty: difficulty ?? this.difficulty,
      dayStreak: dayStreak ?? this.dayStreak,
    );
  }
}
