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
import 'package:mrchesscoach_server/src/generated/protocol.dart' as _idwhoq0v;
import 'package:serverpod/serverpod.dart' as _is;

/// Kept only on the device: how its data looked when it last matched the
/// server's, to find what was done offline since.
abstract class OfflineState
    implements _is.SerializableModel, _is.ProtocolSerialization {
  OfflineState._({
    this.id,
    this.player,
    required this.base,
  });

  factory OfflineState({
    int? id,
    String? player,
    required Map<String, String> base,
  }) = _OfflineStateImpl;

  factory OfflineState.fromJson(Map<String, dynamic> jsonSerialization) {
    return OfflineState(
      id: jsonSerialization['id'] as int?,
      player: jsonSerialization['player'] as String?,
      base: _idwhoq0v.Protocol().deserialize<Map<String, String>>(
        jsonSerialization['base'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Who the data belongs to, or null if this device never reached the server.
  String? player;

  /// A fingerprint of every row, by its table and key.
  Map<String, String> base;

  /// Returns a shallow copy of this [OfflineState]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  OfflineState copyWith({
    int? id,
    String? player,
    Map<String, String>? base,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OfflineState',
      if (id != null) 'id': id,
      if (player != null) 'player': player,
      'base': base.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OfflineState',
      if (id != null) 'id': id,
      if (player != null) 'player': player,
      'base': base.toJson(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OfflineStateImpl extends OfflineState {
  _OfflineStateImpl({
    int? id,
    String? player,
    required Map<String, String> base,
  }) : super._(
         id: id,
         player: player,
         base: base,
       );

  /// Returns a shallow copy of this [OfflineState]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  OfflineState copyWith({
    Object? id = _Undefined,
    Object? player = _Undefined,
    Map<String, String>? base,
  }) {
    return OfflineState(
      id: id is int? ? id : this.id,
      player: player is String? ? player : this.player,
      base:
          base ??
          this.base.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
    );
  }
}
