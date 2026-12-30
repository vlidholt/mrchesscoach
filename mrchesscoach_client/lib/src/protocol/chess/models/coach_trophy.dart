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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// A win against the coach at one of his strengths, without help or undo.
abstract class CoachTrophy
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CoachTrophy._({
    this.id,
    required this.level,
    required this.gameId,
    required this.moves,
    DateTime? wonAt,
  }) : wonAt = wonAt ?? DateTime.now();

  factory CoachTrophy({
    int? id,
    required int level,
    required int gameId,
    required int moves,
    DateTime? wonAt,
  }) = _CoachTrophyImpl;

  factory CoachTrophy.fromJson(Map<String, dynamic> jsonSerialization) {
    return CoachTrophy(
      id: jsonSerialization['id'] as int?,
      level: jsonSerialization['level'] as int,
      gameId: jsonSerialization['gameId'] as int,
      moves: jsonSerialization['moves'] as int,
      wonAt: jsonSerialization['wonAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['wonAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int level;

  int gameId;

  /// The player's moves in that game.
  int moves;

  DateTime wonAt;

  /// Returns a shallow copy of this [CoachTrophy]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CoachTrophy copyWith({
    int? id,
    int? level,
    int? gameId,
    int? moves,
    DateTime? wonAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CoachTrophy',
      if (id != null) 'id': id,
      'level': level,
      'gameId': gameId,
      'moves': moves,
      'wonAt': wonAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CoachTrophy',
      if (id != null) 'id': id,
      'level': level,
      'gameId': gameId,
      'moves': moves,
      'wonAt': wonAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CoachTrophyImpl extends CoachTrophy {
  _CoachTrophyImpl({
    int? id,
    required int level,
    required int gameId,
    required int moves,
    DateTime? wonAt,
  }) : super._(
         id: id,
         level: level,
         gameId: gameId,
         moves: moves,
         wonAt: wonAt,
       );

  /// Returns a shallow copy of this [CoachTrophy]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CoachTrophy copyWith({
    Object? id = _Undefined,
    int? level,
    int? gameId,
    int? moves,
    DateTime? wonAt,
  }) {
    return CoachTrophy(
      id: id is int? ? id : this.id,
      level: level ?? this.level,
      gameId: gameId ?? this.gameId,
      moves: moves ?? this.moves,
      wonAt: wonAt ?? this.wonAt,
    );
  }
}
