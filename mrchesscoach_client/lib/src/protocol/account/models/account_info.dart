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

/// Who is playing on this device.
abstract class AccountInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AccountInfo._({
    required this.guest,
    this.email,
    this.name,
  });

  factory AccountInfo({
    required bool guest,
    String? email,
    String? name,
  }) = _AccountInfoImpl;

  factory AccountInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return AccountInfo(
      guest: _isc.BoolJsonExtension.fromJson(jsonSerialization['guest']),
      email: jsonSerialization['email'] as String?,
      name: jsonSerialization['name'] as String?,
    );
  }

  /// A guest has not signed in. Everything but playing others works.
  bool guest;

  String? email;

  /// The name other players see. Null until the player has chosen one.
  String? name;

  /// Returns a shallow copy of this [AccountInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AccountInfo copyWith({
    bool? guest,
    String? email,
    String? name,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AccountInfo',
      'guest': guest,
      if (email != null) 'email': email,
      if (name != null) 'name': name,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AccountInfo',
      'guest': guest,
      if (email != null) 'email': email,
      if (name != null) 'name': name,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AccountInfoImpl extends AccountInfo {
  _AccountInfoImpl({
    required bool guest,
    String? email,
    String? name,
  }) : super._(
         guest: guest,
         email: email,
         name: name,
       );

  /// Returns a shallow copy of this [AccountInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AccountInfo copyWith({
    bool? guest,
    Object? email = _Undefined,
    Object? name = _Undefined,
  }) {
    return AccountInfo(
      guest: guest ?? this.guest,
      email: email is String? ? email : this.email,
      name: name is String? ? name : this.name,
    );
  }
}
