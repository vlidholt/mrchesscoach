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
import 'dart:async' as _ida;
import 'package:mrchesscoach_server/src/generated/protocol.dart' as _idwhoq0v;
import 'package:serverpod/serverpod.dart' as _is;
import '../../play/models/match_end_reason.dart' as _ivdbo0ey;
import '../../play/models/match_status.dart' as _i5nx4c2s;
import '../../play/models/tempo.dart' as _igi7oh87;

/// A game between two players. The server keeps the rules and the clocks.
abstract class PlayerMatch
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  PlayerMatch._({
    this.id,
    this.whiteId,
    this.blackId,
    this.hostId,
    this.inviteCode,
    required this.tempo,
    required this.rated,
    required this.status,
    this.endReason,
    required this.moves,
    required this.sanMoves,
    required this.fen,
    required this.whiteMs,
    required this.blackMs,
    required this.turnStartedAt,
    this.drawOfferBy,
    this.rematchOfferBy,
    this.rematchId,
    this.whiteRatingBefore,
    this.blackRatingBefore,
    this.whiteRatingAfter,
    this.blackRatingAfter,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory PlayerMatch({
    int? id,
    _is.UuidValue? whiteId,
    _is.UuidValue? blackId,
    _is.UuidValue? hostId,
    String? inviteCode,
    required _igi7oh87.Tempo tempo,
    required bool rated,
    required _i5nx4c2s.MatchStatus status,
    _ivdbo0ey.MatchEndReason? endReason,
    required List<String> moves,
    required List<String> sanMoves,
    required String fen,
    required int whiteMs,
    required int blackMs,
    required DateTime turnStartedAt,
    _is.UuidValue? drawOfferBy,
    _is.UuidValue? rematchOfferBy,
    int? rematchId,
    int? whiteRatingBefore,
    int? blackRatingBefore,
    int? whiteRatingAfter,
    int? blackRatingAfter,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _PlayerMatchImpl;

  factory PlayerMatch.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlayerMatch(
      id: jsonSerialization['id'] as int?,
      whiteId: jsonSerialization['whiteId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['whiteId']),
      blackId: jsonSerialization['blackId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['blackId']),
      hostId: jsonSerialization['hostId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['hostId']),
      inviteCode: jsonSerialization['inviteCode'] as String?,
      tempo: _igi7oh87.Tempo.fromJson((jsonSerialization['tempo'] as String)),
      rated: _is.BoolJsonExtension.fromJson(jsonSerialization['rated']),
      status: _i5nx4c2s.MatchStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      endReason: jsonSerialization['endReason'] == null
          ? null
          : _ivdbo0ey.MatchEndReason.fromJson(
              (jsonSerialization['endReason'] as String),
            ),
      moves: _idwhoq0v.Protocol().deserialize<List<String>>(
        jsonSerialization['moves'],
      ),
      sanMoves: _idwhoq0v.Protocol().deserialize<List<String>>(
        jsonSerialization['sanMoves'],
      ),
      fen: jsonSerialization['fen'] as String,
      whiteMs: jsonSerialization['whiteMs'] as int,
      blackMs: jsonSerialization['blackMs'] as int,
      turnStartedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['turnStartedAt'],
      ),
      drawOfferBy: jsonSerialization['drawOfferBy'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['drawOfferBy'],
            ),
      rematchOfferBy: jsonSerialization['rematchOfferBy'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['rematchOfferBy'],
            ),
      rematchId: jsonSerialization['rematchId'] as int?,
      whiteRatingBefore: jsonSerialization['whiteRatingBefore'] as int?,
      blackRatingBefore: jsonSerialization['blackRatingBefore'] as int?,
      whiteRatingAfter: jsonSerialization['whiteRatingAfter'] as int?,
      blackRatingAfter: jsonSerialization['blackRatingAfter'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = PlayerMatchTable();

  static const db = PlayerMatchRepository._();

  @override
  int? id;

  _is.UuidValue? whiteId;

  _is.UuidValue? blackId;

  /// Who sent the invitation; null for a quick match.
  _is.UuidValue? hostId;

  /// What the invitation link ends with; null for a quick match.
  String? inviteCode;

  _igi7oh87.Tempo tempo;

  bool rated;

  _i5nx4c2s.MatchStatus status;

  _ivdbo0ey.MatchEndReason? endReason;

  List<String> moves;

  List<String> sanMoves;

  String fen;

  /// What was left on the clocks when the running turn began.
  int whiteMs;

  int blackMs;

  /// When the running turn began.
  DateTime turnStartedAt;

  _is.UuidValue? drawOfferBy;

  _is.UuidValue? rematchOfferBy;

  int? rematchId;

  int? whiteRatingBefore;

  int? blackRatingBefore;

  int? whiteRatingAfter;

  int? blackRatingAfter;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PlayerMatch]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PlayerMatch copyWith({
    int? id,
    _is.UuidValue? whiteId = const _is.$UndefinedUuidValue(),
    _is.UuidValue? blackId = const _is.$UndefinedUuidValue(),
    _is.UuidValue? hostId = const _is.$UndefinedUuidValue(),
    String? inviteCode,
    _igi7oh87.Tempo? tempo,
    bool? rated,
    _i5nx4c2s.MatchStatus? status,
    _ivdbo0ey.MatchEndReason? endReason,
    List<String>? moves,
    List<String>? sanMoves,
    String? fen,
    int? whiteMs,
    int? blackMs,
    DateTime? turnStartedAt,
    _is.UuidValue? drawOfferBy = const _is.$UndefinedUuidValue(),
    _is.UuidValue? rematchOfferBy = const _is.$UndefinedUuidValue(),
    int? rematchId,
    int? whiteRatingBefore,
    int? blackRatingBefore,
    int? whiteRatingAfter,
    int? blackRatingAfter,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlayerMatch',
      if (id != null) 'id': id,
      if (whiteId != null) 'whiteId': whiteId?.toJson(),
      if (blackId != null) 'blackId': blackId?.toJson(),
      if (hostId != null) 'hostId': hostId?.toJson(),
      if (inviteCode != null) 'inviteCode': inviteCode,
      'tempo': tempo.toJson(),
      'rated': rated,
      'status': status.toJson(),
      if (endReason != null) 'endReason': endReason?.toJson(),
      'moves': moves.toJson(),
      'sanMoves': sanMoves.toJson(),
      'fen': fen,
      'whiteMs': whiteMs,
      'blackMs': blackMs,
      'turnStartedAt': turnStartedAt.toJson(),
      if (drawOfferBy != null) 'drawOfferBy': drawOfferBy?.toJson(),
      if (rematchOfferBy != null) 'rematchOfferBy': rematchOfferBy?.toJson(),
      if (rematchId != null) 'rematchId': rematchId,
      if (whiteRatingBefore != null) 'whiteRatingBefore': whiteRatingBefore,
      if (blackRatingBefore != null) 'blackRatingBefore': blackRatingBefore,
      if (whiteRatingAfter != null) 'whiteRatingAfter': whiteRatingAfter,
      if (blackRatingAfter != null) 'blackRatingAfter': blackRatingAfter,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static PlayerMatchInclude include() {
    return PlayerMatchInclude._();
  }

  static PlayerMatchIncludeList includeList({
    _is.WhereExpressionBuilder<PlayerMatchTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlayerMatchTable>? orderBy,
    _is.OrderByListBuilder<PlayerMatchTable>? orderByList,
    PlayerMatchInclude? include,
  }) {
    return PlayerMatchIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PlayerMatch.t),
      orderByList: orderByList?.call(PlayerMatch.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PlayerMatchImpl extends PlayerMatch {
  _PlayerMatchImpl({
    int? id,
    _is.UuidValue? whiteId,
    _is.UuidValue? blackId,
    _is.UuidValue? hostId,
    String? inviteCode,
    required _igi7oh87.Tempo tempo,
    required bool rated,
    required _i5nx4c2s.MatchStatus status,
    _ivdbo0ey.MatchEndReason? endReason,
    required List<String> moves,
    required List<String> sanMoves,
    required String fen,
    required int whiteMs,
    required int blackMs,
    required DateTime turnStartedAt,
    _is.UuidValue? drawOfferBy,
    _is.UuidValue? rematchOfferBy,
    int? rematchId,
    int? whiteRatingBefore,
    int? blackRatingBefore,
    int? whiteRatingAfter,
    int? blackRatingAfter,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         whiteId: whiteId,
         blackId: blackId,
         hostId: hostId,
         inviteCode: inviteCode,
         tempo: tempo,
         rated: rated,
         status: status,
         endReason: endReason,
         moves: moves,
         sanMoves: sanMoves,
         fen: fen,
         whiteMs: whiteMs,
         blackMs: blackMs,
         turnStartedAt: turnStartedAt,
         drawOfferBy: drawOfferBy,
         rematchOfferBy: rematchOfferBy,
         rematchId: rematchId,
         whiteRatingBefore: whiteRatingBefore,
         blackRatingBefore: blackRatingBefore,
         whiteRatingAfter: whiteRatingAfter,
         blackRatingAfter: blackRatingAfter,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [PlayerMatch]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PlayerMatch copyWith({
    Object? id = _Undefined,
    _is.UuidValue? whiteId = const _is.$UndefinedUuidValue(),
    _is.UuidValue? blackId = const _is.$UndefinedUuidValue(),
    _is.UuidValue? hostId = const _is.$UndefinedUuidValue(),
    Object? inviteCode = _Undefined,
    _igi7oh87.Tempo? tempo,
    bool? rated,
    _i5nx4c2s.MatchStatus? status,
    Object? endReason = _Undefined,
    List<String>? moves,
    List<String>? sanMoves,
    String? fen,
    int? whiteMs,
    int? blackMs,
    DateTime? turnStartedAt,
    _is.UuidValue? drawOfferBy = const _is.$UndefinedUuidValue(),
    _is.UuidValue? rematchOfferBy = const _is.$UndefinedUuidValue(),
    Object? rematchId = _Undefined,
    Object? whiteRatingBefore = _Undefined,
    Object? blackRatingBefore = _Undefined,
    Object? whiteRatingAfter = _Undefined,
    Object? blackRatingAfter = _Undefined,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PlayerMatch(
      id: id is int? ? id : this.id,
      whiteId: whiteId is _is.UndefinedSentinel ? this.whiteId : whiteId,
      blackId: blackId is _is.UndefinedSentinel ? this.blackId : blackId,
      hostId: hostId is _is.UndefinedSentinel ? this.hostId : hostId,
      inviteCode: inviteCode is String? ? inviteCode : this.inviteCode,
      tempo: tempo ?? this.tempo,
      rated: rated ?? this.rated,
      status: status ?? this.status,
      endReason: endReason is _ivdbo0ey.MatchEndReason?
          ? endReason
          : this.endReason,
      moves: moves ?? this.moves.map((e0) => e0).toList(),
      sanMoves: sanMoves ?? this.sanMoves.map((e0) => e0).toList(),
      fen: fen ?? this.fen,
      whiteMs: whiteMs ?? this.whiteMs,
      blackMs: blackMs ?? this.blackMs,
      turnStartedAt: turnStartedAt ?? this.turnStartedAt,
      drawOfferBy: drawOfferBy is _is.UndefinedSentinel
          ? this.drawOfferBy
          : drawOfferBy,
      rematchOfferBy: rematchOfferBy is _is.UndefinedSentinel
          ? this.rematchOfferBy
          : rematchOfferBy,
      rematchId: rematchId is int? ? rematchId : this.rematchId,
      whiteRatingBefore: whiteRatingBefore is int?
          ? whiteRatingBefore
          : this.whiteRatingBefore,
      blackRatingBefore: blackRatingBefore is int?
          ? blackRatingBefore
          : this.blackRatingBefore,
      whiteRatingAfter: whiteRatingAfter is int?
          ? whiteRatingAfter
          : this.whiteRatingAfter,
      blackRatingAfter: blackRatingAfter is int?
          ? blackRatingAfter
          : this.blackRatingAfter,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class PlayerMatchUpdateTable extends _is.UpdateTable<PlayerMatchTable> {
  PlayerMatchUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> whiteId(_is.UuidValue? value) =>
      _is.ColumnValue(
        table.whiteId,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> blackId(_is.UuidValue? value) =>
      _is.ColumnValue(
        table.blackId,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> hostId(_is.UuidValue? value) =>
      _is.ColumnValue(
        table.hostId,
        value,
      );

  _is.ColumnValue<String, String> inviteCode(String? value) => _is.ColumnValue(
    table.inviteCode,
    value,
  );

  _is.ColumnValue<_igi7oh87.Tempo, _igi7oh87.Tempo> tempo(
    _igi7oh87.Tempo value,
  ) => _is.ColumnValue(
    table.tempo,
    value,
  );

  _is.ColumnValue<bool, bool> rated(bool value) => _is.ColumnValue(
    table.rated,
    value,
  );

  _is.ColumnValue<_i5nx4c2s.MatchStatus, _i5nx4c2s.MatchStatus> status(
    _i5nx4c2s.MatchStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<_ivdbo0ey.MatchEndReason, _ivdbo0ey.MatchEndReason> endReason(
    _ivdbo0ey.MatchEndReason? value,
  ) => _is.ColumnValue(
    table.endReason,
    value,
  );

  _is.ColumnValue<List<String>, List<String>> moves(List<String> value) =>
      _is.ColumnValue(
        table.moves,
        value,
      );

  _is.ColumnValue<List<String>, List<String>> sanMoves(List<String> value) =>
      _is.ColumnValue(
        table.sanMoves,
        value,
      );

  _is.ColumnValue<String, String> fen(String value) => _is.ColumnValue(
    table.fen,
    value,
  );

  _is.ColumnValue<int, int> whiteMs(int value) => _is.ColumnValue(
    table.whiteMs,
    value,
  );

  _is.ColumnValue<int, int> blackMs(int value) => _is.ColumnValue(
    table.blackMs,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> turnStartedAt(DateTime value) =>
      _is.ColumnValue(
        table.turnStartedAt,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> drawOfferBy(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.drawOfferBy,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> rematchOfferBy(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.rematchOfferBy,
    value,
  );

  _is.ColumnValue<int, int> rematchId(int? value) => _is.ColumnValue(
    table.rematchId,
    value,
  );

  _is.ColumnValue<int, int> whiteRatingBefore(int? value) => _is.ColumnValue(
    table.whiteRatingBefore,
    value,
  );

  _is.ColumnValue<int, int> blackRatingBefore(int? value) => _is.ColumnValue(
    table.blackRatingBefore,
    value,
  );

  _is.ColumnValue<int, int> whiteRatingAfter(int? value) => _is.ColumnValue(
    table.whiteRatingAfter,
    value,
  );

  _is.ColumnValue<int, int> blackRatingAfter(int? value) => _is.ColumnValue(
    table.blackRatingAfter,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class PlayerMatchTable extends _is.Table<int?> {
  PlayerMatchTable({super.tableRelation}) : super(tableName: 'player_match') {
    updateTable = PlayerMatchUpdateTable(this);
    whiteId = _is.ColumnUuid(
      'whiteId',
      this,
    );
    blackId = _is.ColumnUuid(
      'blackId',
      this,
    );
    hostId = _is.ColumnUuid(
      'hostId',
      this,
    );
    inviteCode = _is.ColumnString(
      'inviteCode',
      this,
    );
    tempo = _is.ColumnEnum(
      'tempo',
      this,
      _is.EnumSerialization.byName,
    );
    rated = _is.ColumnBool(
      'rated',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
    );
    endReason = _is.ColumnEnum(
      'endReason',
      this,
      _is.EnumSerialization.byName,
    );
    moves = _is.ColumnSerializable<List<String>>(
      'moves',
      this,
    );
    sanMoves = _is.ColumnSerializable<List<String>>(
      'sanMoves',
      this,
    );
    fen = _is.ColumnString(
      'fen',
      this,
    );
    whiteMs = _is.ColumnInt(
      'whiteMs',
      this,
    );
    blackMs = _is.ColumnInt(
      'blackMs',
      this,
    );
    turnStartedAt = _is.ColumnDateTime(
      'turnStartedAt',
      this,
    );
    drawOfferBy = _is.ColumnUuid(
      'drawOfferBy',
      this,
    );
    rematchOfferBy = _is.ColumnUuid(
      'rematchOfferBy',
      this,
    );
    rematchId = _is.ColumnInt(
      'rematchId',
      this,
    );
    whiteRatingBefore = _is.ColumnInt(
      'whiteRatingBefore',
      this,
    );
    blackRatingBefore = _is.ColumnInt(
      'blackRatingBefore',
      this,
    );
    whiteRatingAfter = _is.ColumnInt(
      'whiteRatingAfter',
      this,
    );
    blackRatingAfter = _is.ColumnInt(
      'blackRatingAfter',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final PlayerMatchUpdateTable updateTable;

  late final _is.ColumnUuid whiteId;

  late final _is.ColumnUuid blackId;

  /// Who sent the invitation; null for a quick match.
  late final _is.ColumnUuid hostId;

  /// What the invitation link ends with; null for a quick match.
  late final _is.ColumnString inviteCode;

  late final _is.ColumnEnum<_igi7oh87.Tempo> tempo;

  late final _is.ColumnBool rated;

  late final _is.ColumnEnum<_i5nx4c2s.MatchStatus> status;

  late final _is.ColumnEnum<_ivdbo0ey.MatchEndReason> endReason;

  late final _is.ColumnSerializable<List<String>> moves;

  late final _is.ColumnSerializable<List<String>> sanMoves;

  late final _is.ColumnString fen;

  /// What was left on the clocks when the running turn began.
  late final _is.ColumnInt whiteMs;

  late final _is.ColumnInt blackMs;

  /// When the running turn began.
  late final _is.ColumnDateTime turnStartedAt;

  late final _is.ColumnUuid drawOfferBy;

  late final _is.ColumnUuid rematchOfferBy;

  late final _is.ColumnInt rematchId;

  late final _is.ColumnInt whiteRatingBefore;

  late final _is.ColumnInt blackRatingBefore;

  late final _is.ColumnInt whiteRatingAfter;

  late final _is.ColumnInt blackRatingAfter;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    whiteId,
    blackId,
    hostId,
    inviteCode,
    tempo,
    rated,
    status,
    endReason,
    moves,
    sanMoves,
    fen,
    whiteMs,
    blackMs,
    turnStartedAt,
    drawOfferBy,
    rematchOfferBy,
    rematchId,
    whiteRatingBefore,
    blackRatingBefore,
    whiteRatingAfter,
    blackRatingAfter,
    createdAt,
    updatedAt,
  ];
}

class PlayerMatchInclude extends _is.IncludeObject {
  PlayerMatchInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PlayerMatch.t;
}

class PlayerMatchIncludeList extends _is.IncludeList {
  PlayerMatchIncludeList._({
    _is.WhereExpressionBuilder<PlayerMatchTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PlayerMatch.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PlayerMatch.t;
}

class PlayerMatchRepository {
  const PlayerMatchRepository._();

  /// Returns a list of [PlayerMatch]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<PlayerMatch>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlayerMatchTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlayerMatchTable>? orderBy,
    _is.OrderByListBuilder<PlayerMatchTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PlayerMatch>(
      where: where?.call(PlayerMatch.t),
      orderBy: orderBy?.call(PlayerMatch.t),
      orderByList: orderByList?.call(PlayerMatch.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PlayerMatch]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `PlayerMatch.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<PlayerMatch>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlayerMatchTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlayerMatchTable>? orderBy,
    _is.OrderByListBuilder<PlayerMatchTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PlayerMatch>(
      where: where?.call(PlayerMatch.t),
      orderBy: orderBy?.call(PlayerMatch.t),
      orderByList: orderByList?.call(PlayerMatch.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PlayerMatch] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<PlayerMatch?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlayerMatchTable>? where,
    int? offset,
    _is.OrderByBuilder<PlayerMatchTable>? orderBy,
    _is.OrderByListBuilder<PlayerMatchTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PlayerMatch>(
      where: where?.call(PlayerMatch.t),
      orderBy: orderBy?.call(PlayerMatch.t),
      orderByList: orderByList?.call(PlayerMatch.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PlayerMatch] by its [id] or null if no such row exists.
  Future<PlayerMatch?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PlayerMatch>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PlayerMatch]s in the list and returns the inserted rows.
  ///
  /// The returned [PlayerMatch]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlayerMatch>> insert(
    _is.DatabaseSession session,
    List<PlayerMatch> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PlayerMatch>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PlayerMatch] and returns the inserted row.
  ///
  /// The returned [PlayerMatch] will have its `id` field set.
  Future<PlayerMatch> insertRow(
    _is.DatabaseSession session,
    PlayerMatch row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PlayerMatch>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PlayerMatch]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [PlayerMatch]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlayerMatch>> upsert(
    _is.DatabaseSession session,
    List<PlayerMatch> rows, {
    required _is.ColumnSelections<PlayerMatchTable> conflictColumns,
    _is.ColumnSelections<PlayerMatchTable>? updateColumns,
    _is.WhereExpressionBuilder<PlayerMatchTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PlayerMatch>(
      rows,
      conflictColumns: conflictColumns(PlayerMatch.t),
      updateColumns: updateColumns?.call(PlayerMatch.t),
      updateWhere: updateWhere?.call(PlayerMatch.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PlayerMatch] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [PlayerMatch] will have its `id` field set.
  Future<PlayerMatch?> upsertRow(
    _is.DatabaseSession session,
    PlayerMatch row, {
    required _is.ColumnSelections<PlayerMatchTable> conflictColumns,
    _is.ColumnSelections<PlayerMatchTable>? updateColumns,
    _is.WhereExpressionBuilder<PlayerMatchTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PlayerMatch>(
      row,
      conflictColumns: conflictColumns(PlayerMatch.t),
      updateColumns: updateColumns?.call(PlayerMatch.t),
      updateWhere: updateWhere?.call(PlayerMatch.t),
      transaction: transaction,
    );
  }

  /// Updates all [PlayerMatch]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlayerMatch>> update(
    _is.DatabaseSession session,
    List<PlayerMatch> rows, {
    _is.ColumnSelections<PlayerMatchTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PlayerMatch>(
      rows,
      columns: columns?.call(PlayerMatch.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PlayerMatch]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PlayerMatch> updateRow(
    _is.DatabaseSession session,
    PlayerMatch row, {
    _is.ColumnSelections<PlayerMatchTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PlayerMatch>(
      row,
      columns: columns?.call(PlayerMatch.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PlayerMatch] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PlayerMatch?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PlayerMatchUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PlayerMatch>(
      id,
      columnValues: columnValues(PlayerMatch.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PlayerMatch]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlayerMatch>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PlayerMatchUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PlayerMatchTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlayerMatchTable>? orderBy,
    _is.OrderByListBuilder<PlayerMatchTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PlayerMatch>(
      columnValues: columnValues(PlayerMatch.t.updateTable),
      where: where(PlayerMatch.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PlayerMatch.t),
      orderByList: orderByList?.call(PlayerMatch.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PlayerMatch]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlayerMatch>> delete(
    _is.DatabaseSession session,
    List<PlayerMatch> rows, {
    _is.OrderByBuilder<PlayerMatchTable>? orderBy,
    _is.OrderByListBuilder<PlayerMatchTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PlayerMatch>(
      rows,
      orderBy: orderBy?.call(PlayerMatch.t),
      orderByList: orderByList?.call(PlayerMatch.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PlayerMatch].
  Future<PlayerMatch> deleteRow(
    _is.DatabaseSession session,
    PlayerMatch row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PlayerMatch>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlayerMatch>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PlayerMatchTable> where,
    _is.OrderByBuilder<PlayerMatchTable>? orderBy,
    _is.OrderByListBuilder<PlayerMatchTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PlayerMatch>(
      where: where(PlayerMatch.t),
      orderBy: orderBy?.call(PlayerMatch.t),
      orderByList: orderByList?.call(PlayerMatch.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlayerMatchTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PlayerMatch>(
      where: where?.call(PlayerMatch.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PlayerMatch] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PlayerMatchTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PlayerMatch>(
      where: where(PlayerMatch.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
