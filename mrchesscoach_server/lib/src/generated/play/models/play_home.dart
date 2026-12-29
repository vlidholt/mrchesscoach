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
import '../../play/models/match_view.dart' as _ijfboco7;
import '../../play/models/tempo_rating.dart' as _i60mbzy3;

/// What the screen for playing others shows.
abstract class PlayHome
    implements _is.SerializableModel, _is.ProtocolSerialization {
  PlayHome._({
    this.name,
    required this.ratings,
    required this.running,
    required this.finished,
  });

  factory PlayHome({
    String? name,
    required List<_i60mbzy3.TempoRating> ratings,
    required List<_ijfboco7.MatchView> running,
    required List<_ijfboco7.MatchView> finished,
  }) = _PlayHomeImpl;

  factory PlayHome.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlayHome(
      name: jsonSerialization['name'] as String?,
      ratings: _idwhoq0v.Protocol().deserialize<List<_i60mbzy3.TempoRating>>(
        jsonSerialization['ratings'],
      ),
      running: _idwhoq0v.Protocol().deserialize<List<_ijfboco7.MatchView>>(
        jsonSerialization['running'],
      ),
      finished: _idwhoq0v.Protocol().deserialize<List<_ijfboco7.MatchView>>(
        jsonSerialization['finished'],
      ),
    );
  }

  String? name;

  List<_i60mbzy3.TempoRating> ratings;

  /// Running games and open invitations, the player's turn first.
  List<_ijfboco7.MatchView> running;

  /// The latest finished games.
  List<_ijfboco7.MatchView> finished;

  /// Returns a shallow copy of this [PlayHome]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PlayHome copyWith({
    String? name,
    List<_i60mbzy3.TempoRating>? ratings,
    List<_ijfboco7.MatchView>? running,
    List<_ijfboco7.MatchView>? finished,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlayHome',
      if (name != null) 'name': name,
      'ratings': ratings.toJson(valueToJson: (v) => v.toJson()),
      'running': running.toJson(valueToJson: (v) => v.toJson()),
      'finished': finished.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PlayHome',
      if (name != null) 'name': name,
      'ratings': ratings.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'running': running.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'finished': finished.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PlayHomeImpl extends PlayHome {
  _PlayHomeImpl({
    String? name,
    required List<_i60mbzy3.TempoRating> ratings,
    required List<_ijfboco7.MatchView> running,
    required List<_ijfboco7.MatchView> finished,
  }) : super._(
         name: name,
         ratings: ratings,
         running: running,
         finished: finished,
       );

  /// Returns a shallow copy of this [PlayHome]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PlayHome copyWith({
    Object? name = _Undefined,
    List<_i60mbzy3.TempoRating>? ratings,
    List<_ijfboco7.MatchView>? running,
    List<_ijfboco7.MatchView>? finished,
  }) {
    return PlayHome(
      name: name is String? ? name : this.name,
      ratings: ratings ?? this.ratings.map((e0) => e0.copyWith()).toList(),
      running: running ?? this.running.map((e0) => e0.copyWith()).toList(),
      finished: finished ?? this.finished.map((e0) => e0.copyWith()).toList(),
    );
  }
}
