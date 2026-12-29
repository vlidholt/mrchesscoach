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

/// The player's rating and results for one tempo.
abstract class TempoRating
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TempoRating._({
    required this.tempo,
    required this.rating,
    required this.provisional,
    required this.wins,
    required this.draws,
    required this.losses,
  });

  factory TempoRating({
    required _igi7oh87.Tempo tempo,
    required int rating,
    required bool provisional,
    required int wins,
    required int draws,
    required int losses,
  }) = _TempoRatingImpl;

  factory TempoRating.fromJson(Map<String, dynamic> jsonSerialization) {
    return TempoRating(
      tempo: _igi7oh87.Tempo.fromJson((jsonSerialization['tempo'] as String)),
      rating: jsonSerialization['rating'] as int,
      provisional: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['provisional'],
      ),
      wins: jsonSerialization['wins'] as int,
      draws: jsonSerialization['draws'] as int,
      losses: jsonSerialization['losses'] as int,
    );
  }

  _igi7oh87.Tempo tempo;

  int rating;

  bool provisional;

  int wins;

  int draws;

  int losses;

  /// Returns a shallow copy of this [TempoRating]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TempoRating copyWith({
    _igi7oh87.Tempo? tempo,
    int? rating,
    bool? provisional,
    int? wins,
    int? draws,
    int? losses,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TempoRating',
      'tempo': tempo.toJson(),
      'rating': rating,
      'provisional': provisional,
      'wins': wins,
      'draws': draws,
      'losses': losses,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TempoRating',
      'tempo': tempo.toJson(),
      'rating': rating,
      'provisional': provisional,
      'wins': wins,
      'draws': draws,
      'losses': losses,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _TempoRatingImpl extends TempoRating {
  _TempoRatingImpl({
    required _igi7oh87.Tempo tempo,
    required int rating,
    required bool provisional,
    required int wins,
    required int draws,
    required int losses,
  }) : super._(
         tempo: tempo,
         rating: rating,
         provisional: provisional,
         wins: wins,
         draws: draws,
         losses: losses,
       );

  /// Returns a shallow copy of this [TempoRating]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TempoRating copyWith({
    _igi7oh87.Tempo? tempo,
    int? rating,
    bool? provisional,
    int? wins,
    int? draws,
    int? losses,
  }) {
    return TempoRating(
      tempo: tempo ?? this.tempo,
      rating: rating ?? this.rating,
      provisional: provisional ?? this.provisional,
      wins: wins ?? this.wins,
      draws: draws ?? this.draws,
      losses: losses ?? this.losses,
    );
  }
}
