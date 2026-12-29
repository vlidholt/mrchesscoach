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

/// How much time the players have. Each has a rating of its own.
enum Tempo implements _isc.SerializableModel {
  /// 3 minutes each.
  blitz,

  /// 10 minutes each.
  rapid,

  /// 30 minutes each.
  classical,

  /// 3 days for every move.
  relaxed;

  static Tempo fromJson(String name) {
    switch (name) {
      case 'blitz':
        return Tempo.blitz;
      case 'rapid':
        return Tempo.rapid;
      case 'classical':
        return Tempo.classical;
      case 'relaxed':
        return Tempo.relaxed;
      default:
        throw ArgumentError('Value "$name" cannot be converted to "Tempo"');
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
