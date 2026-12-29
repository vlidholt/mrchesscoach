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
import 'package:serverpod_serialization/serverpod_serialization.dart' as _iss;

/// Help with the puzzle at hand.
abstract class PuzzleHint
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  PuzzleHint._({
    required this.from,
    this.uci,
  });

  factory PuzzleHint({
    required String from,
    String? uci,
  }) = _PuzzleHintImpl;

  factory PuzzleHint.fromJson(Map<String, dynamic> jsonSerialization) {
    return PuzzleHint(
      from: jsonSerialization['from'] as String,
      uci: jsonSerialization['uci'] as String?,
    );
  }

  /// The square of the piece to move, e.g. `g1`.
  String from;

  /// The whole move (UCI), at the second hint.
  String? uci;

  /// Returns a shallow copy of this [PuzzleHint]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  PuzzleHint copyWith({
    String? from,
    String? uci,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PuzzleHint',
      'from': from,
      if (uci != null) 'uci': uci,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PuzzleHint',
      'from': from,
      if (uci != null) 'uci': uci,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PuzzleHintImpl extends PuzzleHint {
  _PuzzleHintImpl({
    required String from,
    String? uci,
  }) : super._(
         from: from,
         uci: uci,
       );

  /// Returns a shallow copy of this [PuzzleHint]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  PuzzleHint copyWith({
    String? from,
    Object? uci = _Undefined,
  }) {
    return PuzzleHint(
      from: from ?? this.from,
      uci: uci is String? ? uci : this.uci,
    );
  }
}
