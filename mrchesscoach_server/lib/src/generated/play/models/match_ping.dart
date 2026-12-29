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
import 'package:serverpod/serverpod.dart' as _is;

/// Tells the servers that a game or someone's list of games changed.
abstract class MatchPing
    implements _is.SerializableModel, _is.ProtocolSerialization {
  MatchPing._({
    required this.matchId,
    this.messageId,
  });

  factory MatchPing({
    required int matchId,
    int? messageId,
  }) = _MatchPingImpl;

  factory MatchPing.fromJson(Map<String, dynamic> jsonSerialization) {
    return MatchPing(
      matchId: jsonSerialization['matchId'] as int,
      messageId: jsonSerialization['messageId'] as int?,
    );
  }

  int matchId;

  int? messageId;

  /// Returns a shallow copy of this [MatchPing]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MatchPing copyWith({
    int? matchId,
    int? messageId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MatchPing',
      'matchId': matchId,
      if (messageId != null) 'messageId': messageId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MatchPingImpl extends MatchPing {
  _MatchPingImpl({
    required int matchId,
    int? messageId,
  }) : super._(
         matchId: matchId,
         messageId: messageId,
       );

  /// Returns a shallow copy of this [MatchPing]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MatchPing copyWith({
    int? matchId,
    Object? messageId = _Undefined,
  }) {
    return MatchPing(
      matchId: matchId ?? this.matchId,
      messageId: messageId is int? ? messageId : this.messageId,
    );
  }
}
