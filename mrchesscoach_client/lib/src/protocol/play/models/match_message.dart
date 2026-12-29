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

/// Something said in a game: a reaction, or text between friends.
abstract class MatchMessage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MatchMessage._({
    this.id,
    required this.matchId,
    this.reaction,
    this.text,
    this.mine,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory MatchMessage({
    int? id,
    required int matchId,
    String? reaction,
    String? text,
    bool? mine,
    DateTime? createdAt,
  }) = _MatchMessageImpl;

  factory MatchMessage.fromJson(Map<String, dynamic> jsonSerialization) {
    return MatchMessage(
      id: jsonSerialization['id'] as int?,
      matchId: jsonSerialization['matchId'] as int,
      reaction: jsonSerialization['reaction'] as String?,
      text: jsonSerialization['text'] as String?,
      mine: jsonSerialization['mine'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['mine']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int matchId;

  /// The key of a reaction, or null for text.
  String? reaction;

  String? text;

  /// Whether the player who asks wrote it. Filled in by the server.
  bool? mine;

  DateTime createdAt;

  /// Returns a shallow copy of this [MatchMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MatchMessage copyWith({
    int? id,
    int? matchId,
    String? reaction,
    String? text,
    bool? mine,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MatchMessage',
      if (id != null) 'id': id,
      'matchId': matchId,
      if (reaction != null) 'reaction': reaction,
      if (text != null) 'text': text,
      if (mine != null) 'mine': mine,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MatchMessage',
      if (id != null) 'id': id,
      'matchId': matchId,
      if (reaction != null) 'reaction': reaction,
      if (text != null) 'text': text,
      if (mine != null) 'mine': mine,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MatchMessageImpl extends MatchMessage {
  _MatchMessageImpl({
    int? id,
    required int matchId,
    String? reaction,
    String? text,
    bool? mine,
    DateTime? createdAt,
  }) : super._(
         id: id,
         matchId: matchId,
         reaction: reaction,
         text: text,
         mine: mine,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [MatchMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MatchMessage copyWith({
    Object? id = _Undefined,
    int? matchId,
    Object? reaction = _Undefined,
    Object? text = _Undefined,
    Object? mine = _Undefined,
    DateTime? createdAt,
  }) {
    return MatchMessage(
      id: id is int? ? id : this.id,
      matchId: matchId ?? this.matchId,
      reaction: reaction is String? ? reaction : this.reaction,
      text: text is String? ? text : this.text,
      mine: mine is bool? ? mine : this.mine,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
