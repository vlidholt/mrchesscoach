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
import '../../play/models/tempo.dart' as _igi7oh87;

/// What an invitation says before it is accepted. Needs no sign-in.
abstract class InviteInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  InviteInfo._({
    required this.code,
    required this.hostName,
    required this.tempo,
    required this.rated,
    required this.taken,
  });

  factory InviteInfo({
    required String code,
    required String hostName,
    required _igi7oh87.Tempo tempo,
    required bool rated,
    required bool taken,
  }) = _InviteInfoImpl;

  factory InviteInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return InviteInfo(
      code: jsonSerialization['code'] as String,
      hostName: jsonSerialization['hostName'] as String,
      tempo: _igi7oh87.Tempo.fromJson((jsonSerialization['tempo'] as String)),
      rated: _isc.BoolJsonExtension.fromJson(jsonSerialization['rated']),
      taken: _isc.BoolJsonExtension.fromJson(jsonSerialization['taken']),
    );
  }

  String code;

  String hostName;

  _igi7oh87.Tempo tempo;

  bool rated;

  /// Someone has accepted it, or it was withdrawn.
  bool taken;

  /// Returns a shallow copy of this [InviteInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InviteInfo copyWith({
    String? code,
    String? hostName,
    _igi7oh87.Tempo? tempo,
    bool? rated,
    bool? taken,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InviteInfo',
      'code': code,
      'hostName': hostName,
      'tempo': tempo.toJson(),
      'rated': rated,
      'taken': taken,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InviteInfo',
      'code': code,
      'hostName': hostName,
      'tempo': tempo.toJson(),
      'rated': rated,
      'taken': taken,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _InviteInfoImpl extends InviteInfo {
  _InviteInfoImpl({
    required String code,
    required String hostName,
    required _igi7oh87.Tempo tempo,
    required bool rated,
    required bool taken,
  }) : super._(
         code: code,
         hostName: hostName,
         tempo: tempo,
         rated: rated,
         taken: taken,
       );

  /// Returns a shallow copy of this [InviteInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InviteInfo copyWith({
    String? code,
    String? hostName,
    _igi7oh87.Tempo? tempo,
    bool? rated,
    bool? taken,
  }) {
    return InviteInfo(
      code: code ?? this.code,
      hostName: hostName ?? this.hostName,
      tempo: tempo ?? this.tempo,
      rated: rated ?? this.rated,
      taken: taken ?? this.taken,
    );
  }
}
