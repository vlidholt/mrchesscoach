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

/// Why a game between two players ended.
enum MatchEndReason implements _isc.SerializableModel {
  checkmate,
  resignation,
  timeout,
  stalemate,
  insufficientMaterial,
  threefoldRepetition,
  fiftyMoveRule,
  agreement,

  /// Nobody made the first move, or the invitation was withdrawn.
  notStarted;

  static MatchEndReason fromJson(String name) {
    switch (name) {
      case 'checkmate':
        return MatchEndReason.checkmate;
      case 'resignation':
        return MatchEndReason.resignation;
      case 'timeout':
        return MatchEndReason.timeout;
      case 'stalemate':
        return MatchEndReason.stalemate;
      case 'insufficientMaterial':
        return MatchEndReason.insufficientMaterial;
      case 'threefoldRepetition':
        return MatchEndReason.threefoldRepetition;
      case 'fiftyMoveRule':
        return MatchEndReason.fiftyMoveRule;
      case 'agreement':
        return MatchEndReason.agreement;
      case 'notStarted':
        return MatchEndReason.notStarted;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "MatchEndReason"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
