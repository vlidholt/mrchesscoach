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
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart' as _ipxd6h6s;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../../play/models/match_end_reason.dart' as _ivdbo0ey;
import '../../play/models/match_status.dart' as _i5nx4c2s;
import '../../play/models/player_card.dart' as _i5hgxizy;
import '../../play/models/tempo.dart' as _igi7oh87;

/// A game between two players, as one of them sees it.
abstract class MatchView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MatchView._({
    required this.id,
    required this.tempo,
    required this.rated,
    required this.status,
    this.endReason,
    this.myColor,
    required this.me,
    this.opponent,
    required this.moves,
    required this.sanMoves,
    required this.fen,
    required this.legalMoves,
    required this.whiteMs,
    required this.blackMs,
    required this.clockRunning,
    required this.drawOfferedByMe,
    required this.drawOfferedToMe,
    required this.rematchOfferedByMe,
    required this.rematchOfferedToMe,
    this.rematchId,
    this.ratingChange,
    required this.chatAllowed,
    this.inviteCode,
    this.inviteUrl,
    required this.updatedAt,
  });

  factory MatchView({
    required int id,
    required _igi7oh87.Tempo tempo,
    required bool rated,
    required _i5nx4c2s.MatchStatus status,
    _ivdbo0ey.MatchEndReason? endReason,
    _ipxd6h6s.PlayerColor? myColor,
    required _i5hgxizy.PlayerCard me,
    _i5hgxizy.PlayerCard? opponent,
    required List<String> moves,
    required List<String> sanMoves,
    required String fen,
    required Map<String, String> legalMoves,
    required int whiteMs,
    required int blackMs,
    required bool clockRunning,
    required bool drawOfferedByMe,
    required bool drawOfferedToMe,
    required bool rematchOfferedByMe,
    required bool rematchOfferedToMe,
    int? rematchId,
    int? ratingChange,
    required bool chatAllowed,
    String? inviteCode,
    String? inviteUrl,
    required DateTime updatedAt,
  }) = _MatchViewImpl;

  factory MatchView.fromJson(Map<String, dynamic> jsonSerialization) {
    return MatchView(
      id: jsonSerialization['id'] as int,
      tempo: _igi7oh87.Tempo.fromJson((jsonSerialization['tempo'] as String)),
      rated: _isc.BoolJsonExtension.fromJson(jsonSerialization['rated']),
      status: _i5nx4c2s.MatchStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      endReason: jsonSerialization['endReason'] == null
          ? null
          : _ivdbo0ey.MatchEndReason.fromJson(
              (jsonSerialization['endReason'] as String),
            ),
      myColor: jsonSerialization['myColor'] == null
          ? null
          : _ipxd6h6s.PlayerColor.fromJson(
              (jsonSerialization['myColor'] as String),
            ),
      me: _iqtjiupe.Protocol().deserialize<_i5hgxizy.PlayerCard>(
        jsonSerialization['me'],
      ),
      opponent: jsonSerialization['opponent'] == null
          ? null
          : _iqtjiupe.Protocol().deserialize<_i5hgxizy.PlayerCard>(
              jsonSerialization['opponent'],
            ),
      moves: _iqtjiupe.Protocol().deserialize<List<String>>(
        jsonSerialization['moves'],
      ),
      sanMoves: _iqtjiupe.Protocol().deserialize<List<String>>(
        jsonSerialization['sanMoves'],
      ),
      fen: jsonSerialization['fen'] as String,
      legalMoves: _iqtjiupe.Protocol().deserialize<Map<String, String>>(
        jsonSerialization['legalMoves'],
      ),
      whiteMs: jsonSerialization['whiteMs'] as int,
      blackMs: jsonSerialization['blackMs'] as int,
      clockRunning: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['clockRunning'],
      ),
      drawOfferedByMe: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['drawOfferedByMe'],
      ),
      drawOfferedToMe: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['drawOfferedToMe'],
      ),
      rematchOfferedByMe: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['rematchOfferedByMe'],
      ),
      rematchOfferedToMe: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['rematchOfferedToMe'],
      ),
      rematchId: jsonSerialization['rematchId'] as int?,
      ratingChange: jsonSerialization['ratingChange'] as int?,
      chatAllowed: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['chatAllowed'],
      ),
      inviteCode: jsonSerialization['inviteCode'] as String?,
      inviteUrl: jsonSerialization['inviteUrl'] as String?,
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  int id;

  _igi7oh87.Tempo tempo;

  bool rated;

  _i5nx4c2s.MatchStatus status;

  _ivdbo0ey.MatchEndReason? endReason;

  /// The side of the player who asks. Null while an invitation leaves the
  /// colour open.
  _ipxd6h6s.PlayerColor? myColor;

  _i5hgxizy.PlayerCard me;

  /// Null while the invitation is waiting.
  _i5hgxizy.PlayerCard? opponent;

  List<String> moves;

  List<String> sanMoves;

  String fen;

  /// Legal moves when it is the player's turn, UCI to SAN.
  Map<String, String> legalMoves;

  /// Milliseconds left right now.
  int whiteMs;

  int blackMs;

  /// Whether the clock of the side to move is running. It starts after the
  /// first move of each side.
  bool clockRunning;

  /// A draw was offered, by the player or by the opponent.
  bool drawOfferedByMe;

  bool drawOfferedToMe;

  bool rematchOfferedByMe;

  bool rematchOfferedToMe;

  int? rematchId;

  /// How much the player's rating changed, once the game is over.
  int? ratingChange;

  /// Free text is for friends; everyone else has reactions.
  bool chatAllowed;

  String? inviteCode;

  String? inviteUrl;

  DateTime updatedAt;

  /// Returns a shallow copy of this [MatchView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MatchView copyWith({
    int? id,
    _igi7oh87.Tempo? tempo,
    bool? rated,
    _i5nx4c2s.MatchStatus? status,
    _ivdbo0ey.MatchEndReason? endReason,
    _ipxd6h6s.PlayerColor? myColor,
    _i5hgxizy.PlayerCard? me,
    _i5hgxizy.PlayerCard? opponent = const _UndefinedMatchView$opponent(),
    List<String>? moves,
    List<String>? sanMoves,
    String? fen,
    Map<String, String>? legalMoves,
    int? whiteMs,
    int? blackMs,
    bool? clockRunning,
    bool? drawOfferedByMe,
    bool? drawOfferedToMe,
    bool? rematchOfferedByMe,
    bool? rematchOfferedToMe,
    int? rematchId,
    int? ratingChange,
    bool? chatAllowed,
    String? inviteCode,
    String? inviteUrl,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MatchView',
      'id': id,
      'tempo': tempo.toJson(),
      'rated': rated,
      'status': status.toJson(),
      if (endReason != null) 'endReason': endReason?.toJson(),
      if (myColor != null) 'myColor': myColor?.toJson(),
      'me': me.toJson(),
      if (opponent != null) 'opponent': opponent?.toJson(),
      'moves': moves.toJson(),
      'sanMoves': sanMoves.toJson(),
      'fen': fen,
      'legalMoves': legalMoves.toJson(),
      'whiteMs': whiteMs,
      'blackMs': blackMs,
      'clockRunning': clockRunning,
      'drawOfferedByMe': drawOfferedByMe,
      'drawOfferedToMe': drawOfferedToMe,
      'rematchOfferedByMe': rematchOfferedByMe,
      'rematchOfferedToMe': rematchOfferedToMe,
      if (rematchId != null) 'rematchId': rematchId,
      if (ratingChange != null) 'ratingChange': ratingChange,
      'chatAllowed': chatAllowed,
      if (inviteCode != null) 'inviteCode': inviteCode,
      if (inviteUrl != null) 'inviteUrl': inviteUrl,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MatchView',
      'id': id,
      'tempo': tempo.toJson(),
      'rated': rated,
      'status': status.toJson(),
      if (endReason != null) 'endReason': endReason?.toJson(),
      if (myColor != null) 'myColor': myColor?.toJson(),
      'me': me.toJsonForProtocol(),
      if (opponent != null) 'opponent': opponent?.toJsonForProtocol(),
      'moves': moves.toJson(),
      'sanMoves': sanMoves.toJson(),
      'fen': fen,
      'legalMoves': legalMoves.toJson(),
      'whiteMs': whiteMs,
      'blackMs': blackMs,
      'clockRunning': clockRunning,
      'drawOfferedByMe': drawOfferedByMe,
      'drawOfferedToMe': drawOfferedToMe,
      'rematchOfferedByMe': rematchOfferedByMe,
      'rematchOfferedToMe': rematchOfferedToMe,
      if (rematchId != null) 'rematchId': rematchId,
      if (ratingChange != null) 'ratingChange': ratingChange,
      'chatAllowed': chatAllowed,
      if (inviteCode != null) 'inviteCode': inviteCode,
      if (inviteUrl != null) 'inviteUrl': inviteUrl,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedMatchView$opponent extends _isc.UndefinedSentinel
    implements _i5hgxizy.PlayerCard {
  const _UndefinedMatchView$opponent();
}

class _MatchViewImpl extends MatchView {
  _MatchViewImpl({
    required int id,
    required _igi7oh87.Tempo tempo,
    required bool rated,
    required _i5nx4c2s.MatchStatus status,
    _ivdbo0ey.MatchEndReason? endReason,
    _ipxd6h6s.PlayerColor? myColor,
    required _i5hgxizy.PlayerCard me,
    _i5hgxizy.PlayerCard? opponent,
    required List<String> moves,
    required List<String> sanMoves,
    required String fen,
    required Map<String, String> legalMoves,
    required int whiteMs,
    required int blackMs,
    required bool clockRunning,
    required bool drawOfferedByMe,
    required bool drawOfferedToMe,
    required bool rematchOfferedByMe,
    required bool rematchOfferedToMe,
    int? rematchId,
    int? ratingChange,
    required bool chatAllowed,
    String? inviteCode,
    String? inviteUrl,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         tempo: tempo,
         rated: rated,
         status: status,
         endReason: endReason,
         myColor: myColor,
         me: me,
         opponent: opponent,
         moves: moves,
         sanMoves: sanMoves,
         fen: fen,
         legalMoves: legalMoves,
         whiteMs: whiteMs,
         blackMs: blackMs,
         clockRunning: clockRunning,
         drawOfferedByMe: drawOfferedByMe,
         drawOfferedToMe: drawOfferedToMe,
         rematchOfferedByMe: rematchOfferedByMe,
         rematchOfferedToMe: rematchOfferedToMe,
         rematchId: rematchId,
         ratingChange: ratingChange,
         chatAllowed: chatAllowed,
         inviteCode: inviteCode,
         inviteUrl: inviteUrl,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [MatchView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MatchView copyWith({
    int? id,
    _igi7oh87.Tempo? tempo,
    bool? rated,
    _i5nx4c2s.MatchStatus? status,
    Object? endReason = _Undefined,
    Object? myColor = _Undefined,
    _i5hgxizy.PlayerCard? me,
    _i5hgxizy.PlayerCard? opponent = const _UndefinedMatchView$opponent(),
    List<String>? moves,
    List<String>? sanMoves,
    String? fen,
    Map<String, String>? legalMoves,
    int? whiteMs,
    int? blackMs,
    bool? clockRunning,
    bool? drawOfferedByMe,
    bool? drawOfferedToMe,
    bool? rematchOfferedByMe,
    bool? rematchOfferedToMe,
    Object? rematchId = _Undefined,
    Object? ratingChange = _Undefined,
    bool? chatAllowed,
    Object? inviteCode = _Undefined,
    Object? inviteUrl = _Undefined,
    DateTime? updatedAt,
  }) {
    return MatchView(
      id: id ?? this.id,
      tempo: tempo ?? this.tempo,
      rated: rated ?? this.rated,
      status: status ?? this.status,
      endReason: endReason is _ivdbo0ey.MatchEndReason?
          ? endReason
          : this.endReason,
      myColor: myColor is _ipxd6h6s.PlayerColor? ? myColor : this.myColor,
      me: me ?? this.me.copyWith(),
      opponent: opponent is _isc.UndefinedSentinel
          ? this.opponent?.copyWith()
          : opponent,
      moves: moves ?? this.moves.map((e0) => e0).toList(),
      sanMoves: sanMoves ?? this.sanMoves.map((e0) => e0).toList(),
      fen: fen ?? this.fen,
      legalMoves:
          legalMoves ??
          this.legalMoves.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
      whiteMs: whiteMs ?? this.whiteMs,
      blackMs: blackMs ?? this.blackMs,
      clockRunning: clockRunning ?? this.clockRunning,
      drawOfferedByMe: drawOfferedByMe ?? this.drawOfferedByMe,
      drawOfferedToMe: drawOfferedToMe ?? this.drawOfferedToMe,
      rematchOfferedByMe: rematchOfferedByMe ?? this.rematchOfferedByMe,
      rematchOfferedToMe: rematchOfferedToMe ?? this.rematchOfferedToMe,
      rematchId: rematchId is int? ? rematchId : this.rematchId,
      ratingChange: ratingChange is int? ? ratingChange : this.ratingChange,
      chatAllowed: chatAllowed ?? this.chatAllowed,
      inviteCode: inviteCode is String? ? inviteCode : this.inviteCode,
      inviteUrl: inviteUrl is String? ? inviteUrl : this.inviteUrl,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
