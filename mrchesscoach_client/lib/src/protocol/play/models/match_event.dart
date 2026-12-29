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
import 'package:mrchesscoach_client/src/protocol/protocol.dart' as _iqtjiupe;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../../play/models/match_message.dart' as _it27d6yk;
import '../../play/models/match_view.dart' as _ijfboco7;

/// News from a running game: its new state, or something said.
abstract class MatchEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MatchEvent._({
    this.match,
    this.message,
  });

  factory MatchEvent({
    _ijfboco7.MatchView? match,
    _it27d6yk.MatchMessage? message,
  }) = _MatchEventImpl;

  factory MatchEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return MatchEvent(
      match: jsonSerialization['match'] == null
          ? null
          : _iqtjiupe.Protocol().deserialize<_ijfboco7.MatchView>(
              jsonSerialization['match'],
            ),
      message: jsonSerialization['message'] == null
          ? null
          : _iqtjiupe.Protocol().deserialize<_it27d6yk.MatchMessage>(
              jsonSerialization['message'],
            ),
    );
  }

  _ijfboco7.MatchView? match;

  _it27d6yk.MatchMessage? message;

  /// Returns a shallow copy of this [MatchEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MatchEvent copyWith({
    _ijfboco7.MatchView? match = const _UndefinedMatchEvent$match(),
    _it27d6yk.MatchMessage? message = const _UndefinedMatchEvent$message(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MatchEvent',
      if (match != null) 'match': match?.toJson(),
      if (message != null) 'message': message?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MatchEvent',
      if (match != null) 'match': match?.toJsonForProtocol(),
      if (message != null) 'message': message?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UndefinedMatchEvent$match extends _isc.UndefinedSentinel
    implements _ijfboco7.MatchView {
  const _UndefinedMatchEvent$match();
}

class _UndefinedMatchEvent$message extends _isc.UndefinedSentinel
    implements _it27d6yk.MatchMessage {
  const _UndefinedMatchEvent$message();
}

class _MatchEventImpl extends MatchEvent {
  _MatchEventImpl({
    _ijfboco7.MatchView? match,
    _it27d6yk.MatchMessage? message,
  }) : super._(
         match: match,
         message: message,
       );

  /// Returns a shallow copy of this [MatchEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MatchEvent copyWith({
    _ijfboco7.MatchView? match = const _UndefinedMatchEvent$match(),
    _it27d6yk.MatchMessage? message = const _UndefinedMatchEvent$message(),
  }) {
    return MatchEvent(
      match: match is _isc.UndefinedSentinel ? this.match?.copyWith() : match,
      message: message is _isc.UndefinedSentinel
          ? this.message?.copyWith()
          : message,
    );
  }
}
