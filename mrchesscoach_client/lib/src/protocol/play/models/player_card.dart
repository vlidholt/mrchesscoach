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

/// What players see of each other.
abstract class PlayerCard
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PlayerCard._({
    required this.name,
    required this.rating,
    required this.provisional,
    required this.online,
  });

  factory PlayerCard({
    required String name,
    required int rating,
    required bool provisional,
    required bool online,
  }) = _PlayerCardImpl;

  factory PlayerCard.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlayerCard(
      name: jsonSerialization['name'] as String,
      rating: jsonSerialization['rating'] as int,
      provisional: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['provisional'],
      ),
      online: _isc.BoolJsonExtension.fromJson(jsonSerialization['online']),
    );
  }

  String name;

  int rating;

  /// The rating still moves a lot, after few games.
  bool provisional;

  bool online;

  /// Returns a shallow copy of this [PlayerCard]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PlayerCard copyWith({
    String? name,
    int? rating,
    bool? provisional,
    bool? online,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlayerCard',
      'name': name,
      'rating': rating,
      'provisional': provisional,
      'online': online,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PlayerCard',
      'name': name,
      'rating': rating,
      'provisional': provisional,
      'online': online,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PlayerCardImpl extends PlayerCard {
  _PlayerCardImpl({
    required String name,
    required int rating,
    required bool provisional,
    required bool online,
  }) : super._(
         name: name,
         rating: rating,
         provisional: provisional,
         online: online,
       );

  /// Returns a shallow copy of this [PlayerCard]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PlayerCard copyWith({
    String? name,
    int? rating,
    bool? provisional,
    bool? online,
  }) {
    return PlayerCard(
      name: name ?? this.name,
      rating: rating ?? this.rating,
      provisional: provisional ?? this.provisional,
      online: online ?? this.online,
    );
  }
}
