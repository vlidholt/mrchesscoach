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
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart' as _ipxd6h6s;
import 'package:serverpod_database/serverpod_database.dart' as _isd;
import 'package:serverpod_serialization/serverpod_serialization.dart' as _iss;

/// A game of chess between a signed-in player and the computer.
abstract class ChessGame
    implements _isd.TableRow<int?>, _iss.ProtocolSerialization {
  ChessGame._({
    this.id,
    this.userId,
    required this.level,
    required this.playerColor,
    required this.moves,
    required this.sanMoves,
    required this.fen,
    required this.status,
    this.endReason,
    this.evalCp,
    this.evalMate,
    this.legalMoves,
    int? hintsUsed,
    int? takebacks,
    bool? coachEnabled,
    this.startFen,
    this.lessonId,
    bool? awaitingDecision,
    int? retries,
    bool? helpUsed,
    this.trophyPossible,
    this.trophyWon,
    this.analysisCache,
    this.lastFeedback,
    this.opponentFeedback,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : hintsUsed = hintsUsed ?? 0,
       takebacks = takebacks ?? 0,
       coachEnabled = coachEnabled ?? true,
       awaitingDecision = awaitingDecision ?? false,
       retries = retries ?? 0,
       helpUsed = helpUsed ?? false,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory ChessGame({
    int? id,
    _iss.UuidValue? userId,
    required int level,
    required _ipxd6h6s.PlayerColor playerColor,
    required List<String> moves,
    required List<String> sanMoves,
    required String fen,
    required _ipxd6h6s.GameStatus status,
    _ipxd6h6s.GameEndReason? endReason,
    int? evalCp,
    int? evalMate,
    Map<String, String>? legalMoves,
    int? hintsUsed,
    int? takebacks,
    bool? coachEnabled,
    String? startFen,
    String? lessonId,
    bool? awaitingDecision,
    int? retries,
    bool? helpUsed,
    bool? trophyPossible,
    bool? trophyWon,
    String? analysisCache,
    _ipxd6h6s.MoveAnalysis? lastFeedback,
    _ipxd6h6s.MoveAnalysis? opponentFeedback,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _ChessGameImpl;

  factory ChessGame.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChessGame(
      id: jsonSerialization['id'] as int?,
      userId: jsonSerialization['userId'] == null
          ? null
          : _iss.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      level: jsonSerialization['level'] as int,
      playerColor: _ipxd6h6s.PlayerColor.fromJson(
        (jsonSerialization['playerColor'] as String),
      ),
      moves: _ipxd6h6s.Protocol().deserialize<List<String>>(
        jsonSerialization['moves'],
      ),
      sanMoves: _ipxd6h6s.Protocol().deserialize<List<String>>(
        jsonSerialization['sanMoves'],
      ),
      fen: jsonSerialization['fen'] as String,
      status: _ipxd6h6s.GameStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      endReason: jsonSerialization['endReason'] == null
          ? null
          : _ipxd6h6s.GameEndReason.fromJson(
              (jsonSerialization['endReason'] as String),
            ),
      evalCp: jsonSerialization['evalCp'] as int?,
      evalMate: jsonSerialization['evalMate'] as int?,
      legalMoves: jsonSerialization['legalMoves'] == null
          ? null
          : _ipxd6h6s.Protocol().deserialize<Map<String, String>>(
              jsonSerialization['legalMoves'],
            ),
      hintsUsed: jsonSerialization['hintsUsed'] as int?,
      takebacks: jsonSerialization['takebacks'] as int?,
      coachEnabled: jsonSerialization['coachEnabled'] == null
          ? null
          : _iss.BoolJsonExtension.fromJson(jsonSerialization['coachEnabled']),
      startFen: jsonSerialization['startFen'] as String?,
      lessonId: jsonSerialization['lessonId'] as String?,
      awaitingDecision: jsonSerialization['awaitingDecision'] == null
          ? null
          : _iss.BoolJsonExtension.fromJson(
              jsonSerialization['awaitingDecision'],
            ),
      retries: jsonSerialization['retries'] as int?,
      helpUsed: jsonSerialization['helpUsed'] == null
          ? null
          : _iss.BoolJsonExtension.fromJson(jsonSerialization['helpUsed']),
      trophyPossible: jsonSerialization['trophyPossible'] == null
          ? null
          : _iss.BoolJsonExtension.fromJson(
              jsonSerialization['trophyPossible'],
            ),
      trophyWon: jsonSerialization['trophyWon'] == null
          ? null
          : _iss.BoolJsonExtension.fromJson(jsonSerialization['trophyWon']),
      analysisCache: jsonSerialization['analysisCache'] as String?,
      lastFeedback: jsonSerialization['lastFeedback'] == null
          ? null
          : _ipxd6h6s.Protocol().deserialize<_ipxd6h6s.MoveAnalysis>(
              jsonSerialization['lastFeedback'],
            ),
      opponentFeedback: jsonSerialization['opponentFeedback'] == null
          ? null
          : _ipxd6h6s.Protocol().deserialize<_ipxd6h6s.MoveAnalysis>(
              jsonSerialization['opponentFeedback'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _iss.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _iss.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = ChessGameTable();

  static const db = ChessGameRepository._();

  @override
  int? id;

  /// The auth user who plays this game.
  _iss.UuidValue? userId;

  /// Index of the difficulty level, see `ChessLevel`.
  int level;

  /// The side the human plays.
  _ipxd6h6s.PlayerColor playerColor;

  /// Moves played from the start position, in UCI notation (e.g. `e2e4`).
  List<String> moves;

  /// The same moves in standard algebraic notation (e.g. `e4`, `Nf3`).
  List<String> sanMoves;

  /// The current position as FEN.
  String fen;

  /// Whether the game is still going, and if not, how it ended.
  _ipxd6h6s.GameStatus status;

  /// Why the game ended; null while it is active.
  _ipxd6h6s.GameEndReason? endReason;

  /// Engine evaluation in centipawns from White's point of view.
  int? evalCp;

  /// Moves to mate from White's point of view (negative: Black mates).
  int? evalMate;

  /// Legal moves for the player when it is their turn, UCI to SAN (e.g.
  /// `g1f3` to `Nf3`). Filled in by the server on every response.
  Map<String, String>? legalMoves;

  /// Number of hints the player asked for.
  int hintsUsed;

  /// Number of moves the player took back.
  int takebacks;

  /// Whether the AI coach is on: live move verdicts and pauses after
  /// mistakes. Every game is analysed for the review either way.
  bool coachEnabled;

  /// The start position when the game did not start from the initial
  /// position (lessons).
  String? startFen;

  /// The opening course or position lesson this game practises, if any.
  String? lessonId;

  /// The coach paused the game after the player's mistake and waits for
  /// the player to retry or play on.
  bool awaitingDecision;

  /// How often the player retried a move after a coach warning.
  int retries;

  /// The player got help in another way than a hint: the threats, an answer
  /// about the position, or the best move after a mistake.
  bool helpUsed;

  /// Whether winning this game still brings the trophy of its level: a full
  /// game without help or undo. Filled in by the server.
  bool? trophyPossible;

  /// This game has just brought the trophy of its level. Filled in by the
  /// server when the game ends.
  bool? trophyWon;

  /// Engine analysis of recent positions, as JSON.
  String? analysisCache;

  /// The coach's verdict on the player's last move. Filled in by the
  /// server after a move.
  _ipxd6h6s.MoveAnalysis? lastFeedback;

  /// The verdict on the computer's last move. Filled in by the server.
  _ipxd6h6s.MoveAnalysis? opponentFeedback;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _isd.Table<int?> get table => t;

  /// Returns a shallow copy of this [ChessGame]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  ChessGame copyWith({
    int? id,
    _iss.UuidValue? userId = const _iss.$UndefinedUuidValue(),
    int? level,
    _ipxd6h6s.PlayerColor? playerColor,
    List<String>? moves,
    List<String>? sanMoves,
    String? fen,
    _ipxd6h6s.GameStatus? status,
    _ipxd6h6s.GameEndReason? endReason,
    int? evalCp,
    int? evalMate,
    Map<String, String>? legalMoves =
        const _iss.$UndefinedMap<String, String>(),
    int? hintsUsed,
    int? takebacks,
    bool? coachEnabled,
    String? startFen,
    String? lessonId,
    bool? awaitingDecision,
    int? retries,
    bool? helpUsed,
    bool? trophyPossible,
    bool? trophyWon,
    String? analysisCache,
    _ipxd6h6s.MoveAnalysis? lastFeedback =
        const _UndefinedChessGame$lastFeedback(),
    _ipxd6h6s.MoveAnalysis? opponentFeedback =
        const _UndefinedChessGame$lastFeedback(),
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChessGame',
      if (id != null) 'id': id,
      if (userId != null) 'userId': userId?.toJson(),
      'level': level,
      'playerColor': playerColor.toJson(),
      'moves': moves.toJson(),
      'sanMoves': sanMoves.toJson(),
      'fen': fen,
      'status': status.toJson(),
      if (endReason != null) 'endReason': endReason?.toJson(),
      if (evalCp != null) 'evalCp': evalCp,
      if (evalMate != null) 'evalMate': evalMate,
      if (legalMoves != null) 'legalMoves': legalMoves?.toJson(),
      'hintsUsed': hintsUsed,
      'takebacks': takebacks,
      'coachEnabled': coachEnabled,
      if (startFen != null) 'startFen': startFen,
      if (lessonId != null) 'lessonId': lessonId,
      'awaitingDecision': awaitingDecision,
      'retries': retries,
      'helpUsed': helpUsed,
      if (trophyPossible != null) 'trophyPossible': trophyPossible,
      if (trophyWon != null) 'trophyWon': trophyWon,
      if (analysisCache != null) 'analysisCache': analysisCache,
      if (lastFeedback != null) 'lastFeedback': lastFeedback?.toJson(),
      if (opponentFeedback != null)
        'opponentFeedback': opponentFeedback?.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChessGame',
      if (id != null) 'id': id,
      if (userId != null) 'userId': userId?.toJson(),
      'level': level,
      'playerColor': playerColor.toJson(),
      'moves': moves.toJson(),
      'sanMoves': sanMoves.toJson(),
      'fen': fen,
      'status': status.toJson(),
      if (endReason != null) 'endReason': endReason?.toJson(),
      if (evalCp != null) 'evalCp': evalCp,
      if (evalMate != null) 'evalMate': evalMate,
      if (legalMoves != null) 'legalMoves': legalMoves?.toJson(),
      'hintsUsed': hintsUsed,
      'takebacks': takebacks,
      'coachEnabled': coachEnabled,
      if (startFen != null) 'startFen': startFen,
      if (lessonId != null) 'lessonId': lessonId,
      'awaitingDecision': awaitingDecision,
      'retries': retries,
      'helpUsed': helpUsed,
      if (trophyPossible != null) 'trophyPossible': trophyPossible,
      if (trophyWon != null) 'trophyWon': trophyWon,
      if (analysisCache != null) 'analysisCache': analysisCache,
      if (lastFeedback != null)
        'lastFeedback': lastFeedback?.toJsonForProtocol(),
      if (opponentFeedback != null)
        'opponentFeedback': opponentFeedback?.toJsonForProtocol(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static ChessGameInclude include() {
    return ChessGameInclude._();
  }

  static ChessGameIncludeList includeList({
    _isd.WhereExpressionBuilder<ChessGameTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ChessGameTable>? orderBy,
    _isd.OrderByListBuilder<ChessGameTable>? orderByList,
    ChessGameInclude? include,
  }) {
    return ChessGameIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ChessGame.t),
      orderByList: orderByList?.call(ChessGame.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedChessGame$lastFeedback extends _iss.UndefinedSentinel
    implements _ipxd6h6s.MoveAnalysis {
  const _UndefinedChessGame$lastFeedback();
}

class _ChessGameImpl extends ChessGame {
  _ChessGameImpl({
    int? id,
    _iss.UuidValue? userId,
    required int level,
    required _ipxd6h6s.PlayerColor playerColor,
    required List<String> moves,
    required List<String> sanMoves,
    required String fen,
    required _ipxd6h6s.GameStatus status,
    _ipxd6h6s.GameEndReason? endReason,
    int? evalCp,
    int? evalMate,
    Map<String, String>? legalMoves,
    int? hintsUsed,
    int? takebacks,
    bool? coachEnabled,
    String? startFen,
    String? lessonId,
    bool? awaitingDecision,
    int? retries,
    bool? helpUsed,
    bool? trophyPossible,
    bool? trophyWon,
    String? analysisCache,
    _ipxd6h6s.MoveAnalysis? lastFeedback,
    _ipxd6h6s.MoveAnalysis? opponentFeedback,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         userId: userId,
         level: level,
         playerColor: playerColor,
         moves: moves,
         sanMoves: sanMoves,
         fen: fen,
         status: status,
         endReason: endReason,
         evalCp: evalCp,
         evalMate: evalMate,
         legalMoves: legalMoves,
         hintsUsed: hintsUsed,
         takebacks: takebacks,
         coachEnabled: coachEnabled,
         startFen: startFen,
         lessonId: lessonId,
         awaitingDecision: awaitingDecision,
         retries: retries,
         helpUsed: helpUsed,
         trophyPossible: trophyPossible,
         trophyWon: trophyWon,
         analysisCache: analysisCache,
         lastFeedback: lastFeedback,
         opponentFeedback: opponentFeedback,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [ChessGame]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  ChessGame copyWith({
    Object? id = _Undefined,
    _iss.UuidValue? userId = const _iss.$UndefinedUuidValue(),
    int? level,
    _ipxd6h6s.PlayerColor? playerColor,
    List<String>? moves,
    List<String>? sanMoves,
    String? fen,
    _ipxd6h6s.GameStatus? status,
    Object? endReason = _Undefined,
    Object? evalCp = _Undefined,
    Object? evalMate = _Undefined,
    Map<String, String>? legalMoves =
        const _iss.$UndefinedMap<String, String>(),
    int? hintsUsed,
    int? takebacks,
    bool? coachEnabled,
    Object? startFen = _Undefined,
    Object? lessonId = _Undefined,
    bool? awaitingDecision,
    int? retries,
    bool? helpUsed,
    Object? trophyPossible = _Undefined,
    Object? trophyWon = _Undefined,
    Object? analysisCache = _Undefined,
    _ipxd6h6s.MoveAnalysis? lastFeedback =
        const _UndefinedChessGame$lastFeedback(),
    _ipxd6h6s.MoveAnalysis? opponentFeedback =
        const _UndefinedChessGame$lastFeedback(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ChessGame(
      id: id is int? ? id : this.id,
      userId: userId is _iss.UndefinedSentinel ? this.userId : userId,
      level: level ?? this.level,
      playerColor: playerColor ?? this.playerColor,
      moves: moves ?? this.moves.map((e0) => e0).toList(),
      sanMoves: sanMoves ?? this.sanMoves.map((e0) => e0).toList(),
      fen: fen ?? this.fen,
      status: status ?? this.status,
      endReason: endReason is _ipxd6h6s.GameEndReason?
          ? endReason
          : this.endReason,
      evalCp: evalCp is int? ? evalCp : this.evalCp,
      evalMate: evalMate is int? ? evalMate : this.evalMate,
      legalMoves: legalMoves is _iss.UndefinedSentinel
          ? this.legalMoves?.map(
              (
                key0,
                value0,
              ) => MapEntry(
                key0,
                value0,
              ),
            )
          : legalMoves,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      takebacks: takebacks ?? this.takebacks,
      coachEnabled: coachEnabled ?? this.coachEnabled,
      startFen: startFen is String? ? startFen : this.startFen,
      lessonId: lessonId is String? ? lessonId : this.lessonId,
      awaitingDecision: awaitingDecision ?? this.awaitingDecision,
      retries: retries ?? this.retries,
      helpUsed: helpUsed ?? this.helpUsed,
      trophyPossible: trophyPossible is bool?
          ? trophyPossible
          : this.trophyPossible,
      trophyWon: trophyWon is bool? ? trophyWon : this.trophyWon,
      analysisCache: analysisCache is String?
          ? analysisCache
          : this.analysisCache,
      lastFeedback: lastFeedback is _iss.UndefinedSentinel
          ? this.lastFeedback?.copyWith()
          : lastFeedback,
      opponentFeedback: opponentFeedback is _iss.UndefinedSentinel
          ? this.opponentFeedback?.copyWith()
          : opponentFeedback,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ChessGameUpdateTable extends _isd.UpdateTable<ChessGameTable> {
  ChessGameUpdateTable(super.table);

  _isd.ColumnValue<_iss.UuidValue, _iss.UuidValue> userId(
    _iss.UuidValue? value,
  ) => _isd.ColumnValue(
    table.userId,
    value,
  );

  _isd.ColumnValue<int, int> level(int value) => _isd.ColumnValue(
    table.level,
    value,
  );

  _isd.ColumnValue<_ipxd6h6s.PlayerColor, _ipxd6h6s.PlayerColor> playerColor(
    _ipxd6h6s.PlayerColor value,
  ) => _isd.ColumnValue(
    table.playerColor,
    value,
  );

  _isd.ColumnValue<List<String>, List<String>> moves(List<String> value) =>
      _isd.ColumnValue(
        table.moves,
        value,
      );

  _isd.ColumnValue<List<String>, List<String>> sanMoves(List<String> value) =>
      _isd.ColumnValue(
        table.sanMoves,
        value,
      );

  _isd.ColumnValue<String, String> fen(String value) => _isd.ColumnValue(
    table.fen,
    value,
  );

  _isd.ColumnValue<_ipxd6h6s.GameStatus, _ipxd6h6s.GameStatus> status(
    _ipxd6h6s.GameStatus value,
  ) => _isd.ColumnValue(
    table.status,
    value,
  );

  _isd.ColumnValue<_ipxd6h6s.GameEndReason, _ipxd6h6s.GameEndReason> endReason(
    _ipxd6h6s.GameEndReason? value,
  ) => _isd.ColumnValue(
    table.endReason,
    value,
  );

  _isd.ColumnValue<int, int> evalCp(int? value) => _isd.ColumnValue(
    table.evalCp,
    value,
  );

  _isd.ColumnValue<int, int> evalMate(int? value) => _isd.ColumnValue(
    table.evalMate,
    value,
  );

  _isd.ColumnValue<int, int> hintsUsed(int value) => _isd.ColumnValue(
    table.hintsUsed,
    value,
  );

  _isd.ColumnValue<int, int> takebacks(int value) => _isd.ColumnValue(
    table.takebacks,
    value,
  );

  _isd.ColumnValue<bool, bool> coachEnabled(bool value) => _isd.ColumnValue(
    table.coachEnabled,
    value,
  );

  _isd.ColumnValue<String, String> startFen(String? value) => _isd.ColumnValue(
    table.startFen,
    value,
  );

  _isd.ColumnValue<String, String> lessonId(String? value) => _isd.ColumnValue(
    table.lessonId,
    value,
  );

  _isd.ColumnValue<bool, bool> awaitingDecision(bool value) => _isd.ColumnValue(
    table.awaitingDecision,
    value,
  );

  _isd.ColumnValue<int, int> retries(int value) => _isd.ColumnValue(
    table.retries,
    value,
  );

  _isd.ColumnValue<bool, bool> helpUsed(bool value) => _isd.ColumnValue(
    table.helpUsed,
    value,
  );

  _isd.ColumnValue<String, String> analysisCache(String? value) =>
      _isd.ColumnValue(
        table.analysisCache,
        value,
      );

  _isd.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _isd.ColumnValue(
        table.createdAt,
        value,
      );

  _isd.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _isd.ColumnValue(
        table.updatedAt,
        value,
      );
}

class ChessGameTable extends _isd.Table<int?> {
  ChessGameTable({super.tableRelation}) : super(tableName: 'chess_game') {
    updateTable = ChessGameUpdateTable(this);
    userId = _isd.ColumnUuid(
      'userId',
      this,
    );
    level = _isd.ColumnInt(
      'level',
      this,
    );
    playerColor = _isd.ColumnEnum(
      'playerColor',
      this,
      _isd.EnumSerialization.byName,
    );
    moves = _isd.ColumnSerializable<List<String>>(
      'moves',
      this,
    );
    sanMoves = _isd.ColumnSerializable<List<String>>(
      'sanMoves',
      this,
    );
    fen = _isd.ColumnString(
      'fen',
      this,
    );
    status = _isd.ColumnEnum(
      'status',
      this,
      _isd.EnumSerialization.byName,
    );
    endReason = _isd.ColumnEnum(
      'endReason',
      this,
      _isd.EnumSerialization.byName,
    );
    evalCp = _isd.ColumnInt(
      'evalCp',
      this,
    );
    evalMate = _isd.ColumnInt(
      'evalMate',
      this,
    );
    hintsUsed = _isd.ColumnInt(
      'hintsUsed',
      this,
      hasDefault: true,
    );
    takebacks = _isd.ColumnInt(
      'takebacks',
      this,
      hasDefault: true,
    );
    coachEnabled = _isd.ColumnBool(
      'coachEnabled',
      this,
      hasDefault: true,
    );
    startFen = _isd.ColumnString(
      'startFen',
      this,
    );
    lessonId = _isd.ColumnString(
      'lessonId',
      this,
    );
    awaitingDecision = _isd.ColumnBool(
      'awaitingDecision',
      this,
      hasDefault: true,
    );
    retries = _isd.ColumnInt(
      'retries',
      this,
      hasDefault: true,
    );
    helpUsed = _isd.ColumnBool(
      'helpUsed',
      this,
      hasDefault: true,
    );
    analysisCache = _isd.ColumnString(
      'analysisCache',
      this,
    );
    createdAt = _isd.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    updatedAt = _isd.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final ChessGameUpdateTable updateTable;

  /// The auth user who plays this game.
  late final _isd.ColumnUuid userId;

  /// Index of the difficulty level, see `ChessLevel`.
  late final _isd.ColumnInt level;

  /// The side the human plays.
  late final _isd.ColumnEnum<_ipxd6h6s.PlayerColor> playerColor;

  /// Moves played from the start position, in UCI notation (e.g. `e2e4`).
  late final _isd.ColumnSerializable<List<String>> moves;

  /// The same moves in standard algebraic notation (e.g. `e4`, `Nf3`).
  late final _isd.ColumnSerializable<List<String>> sanMoves;

  /// The current position as FEN.
  late final _isd.ColumnString fen;

  /// Whether the game is still going, and if not, how it ended.
  late final _isd.ColumnEnum<_ipxd6h6s.GameStatus> status;

  /// Why the game ended; null while it is active.
  late final _isd.ColumnEnum<_ipxd6h6s.GameEndReason> endReason;

  /// Engine evaluation in centipawns from White's point of view.
  late final _isd.ColumnInt evalCp;

  /// Moves to mate from White's point of view (negative: Black mates).
  late final _isd.ColumnInt evalMate;

  /// Number of hints the player asked for.
  late final _isd.ColumnInt hintsUsed;

  /// Number of moves the player took back.
  late final _isd.ColumnInt takebacks;

  /// Whether the AI coach is on: live move verdicts and pauses after
  /// mistakes. Every game is analysed for the review either way.
  late final _isd.ColumnBool coachEnabled;

  /// The start position when the game did not start from the initial
  /// position (lessons).
  late final _isd.ColumnString startFen;

  /// The opening course or position lesson this game practises, if any.
  late final _isd.ColumnString lessonId;

  /// The coach paused the game after the player's mistake and waits for
  /// the player to retry or play on.
  late final _isd.ColumnBool awaitingDecision;

  /// How often the player retried a move after a coach warning.
  late final _isd.ColumnInt retries;

  /// The player got help in another way than a hint: the threats, an answer
  /// about the position, or the best move after a mistake.
  late final _isd.ColumnBool helpUsed;

  /// Engine analysis of recent positions, as JSON.
  late final _isd.ColumnString analysisCache;

  late final _isd.ColumnDateTime createdAt;

  late final _isd.ColumnDateTime updatedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    userId,
    level,
    playerColor,
    moves,
    sanMoves,
    fen,
    status,
    endReason,
    evalCp,
    evalMate,
    hintsUsed,
    takebacks,
    coachEnabled,
    startFen,
    lessonId,
    awaitingDecision,
    retries,
    helpUsed,
    analysisCache,
    createdAt,
    updatedAt,
  ];
}

class ChessGameInclude extends _isd.IncludeObject {
  ChessGameInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<int?> get table => ChessGame.t;
}

class ChessGameIncludeList extends _isd.IncludeList {
  ChessGameIncludeList._({
    _isd.WhereExpressionBuilder<ChessGameTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ChessGame.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<int?> get table => ChessGame.t;
}

class ChessGameRepository {
  const ChessGameRepository._();

  /// Returns a list of [ChessGame]s matching the given query parameters.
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
  Future<List<ChessGame>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ChessGameTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ChessGameTable>? orderBy,
    _isd.OrderByListBuilder<ChessGameTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ChessGame>(
      where: where?.call(ChessGame.t),
      orderBy: orderBy?.call(ChessGame.t),
      orderByList: orderByList?.call(ChessGame.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ChessGame]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ChessGame.t`.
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
  _ida.Stream<List<ChessGame>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ChessGameTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ChessGameTable>? orderBy,
    _isd.OrderByListBuilder<ChessGameTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ChessGame>(
      where: where?.call(ChessGame.t),
      orderBy: orderBy?.call(ChessGame.t),
      orderByList: orderByList?.call(ChessGame.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ChessGame] matching the given query parameters.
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
  Future<ChessGame?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ChessGameTable>? where,
    int? offset,
    _isd.OrderByBuilder<ChessGameTable>? orderBy,
    _isd.OrderByListBuilder<ChessGameTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ChessGame>(
      where: where?.call(ChessGame.t),
      orderBy: orderBy?.call(ChessGame.t),
      orderByList: orderByList?.call(ChessGame.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ChessGame] by its [id] or null if no such row exists.
  Future<ChessGame?> findById(
    _isd.DatabaseSession session,
    int id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ChessGame>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ChessGame]s in the list and returns the inserted rows.
  ///
  /// The returned [ChessGame]s will have their `id` fields set.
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
  Future<List<ChessGame>> insert(
    _isd.DatabaseSession session,
    List<ChessGame> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ChessGame>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ChessGame] and returns the inserted row.
  ///
  /// The returned [ChessGame] will have its `id` field set.
  Future<ChessGame> insertRow(
    _isd.DatabaseSession session,
    ChessGame row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<ChessGame>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ChessGame]s in the list and returns the resulting rows.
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
  /// The returned [ChessGame]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ChessGame>> upsert(
    _isd.DatabaseSession session,
    List<ChessGame> rows, {
    required _isd.ColumnSelections<ChessGameTable> conflictColumns,
    _isd.ColumnSelections<ChessGameTable>? updateColumns,
    _isd.WhereExpressionBuilder<ChessGameTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ChessGame>(
      rows,
      conflictColumns: conflictColumns(ChessGame.t),
      updateColumns: updateColumns?.call(ChessGame.t),
      updateWhere: updateWhere?.call(ChessGame.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ChessGame] and returns the resulting row.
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
  /// The returned [ChessGame] will have its `id` field set.
  Future<ChessGame?> upsertRow(
    _isd.DatabaseSession session,
    ChessGame row, {
    required _isd.ColumnSelections<ChessGameTable> conflictColumns,
    _isd.ColumnSelections<ChessGameTable>? updateColumns,
    _isd.WhereExpressionBuilder<ChessGameTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ChessGame>(
      row,
      conflictColumns: conflictColumns(ChessGame.t),
      updateColumns: updateColumns?.call(ChessGame.t),
      updateWhere: updateWhere?.call(ChessGame.t),
      transaction: transaction,
    );
  }

  /// Updates all [ChessGame]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ChessGame>> update(
    _isd.DatabaseSession session,
    List<ChessGame> rows, {
    _isd.ColumnSelections<ChessGameTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ChessGame>(
      rows,
      columns: columns?.call(ChessGame.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ChessGame]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ChessGame> updateRow(
    _isd.DatabaseSession session,
    ChessGame row, {
    _isd.ColumnSelections<ChessGameTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<ChessGame>(
      row,
      columns: columns?.call(ChessGame.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ChessGame] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ChessGame?> updateById(
    _isd.DatabaseSession session,
    int id, {
    required _isd.ColumnValueListBuilder<ChessGameUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<ChessGame>(
      id,
      columnValues: columnValues(ChessGame.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ChessGame]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ChessGame>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<ChessGameUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<ChessGameTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<ChessGameTable>? orderBy,
    _isd.OrderByListBuilder<ChessGameTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ChessGame>(
      columnValues: columnValues(ChessGame.t.updateTable),
      where: where(ChessGame.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ChessGame.t),
      orderByList: orderByList?.call(ChessGame.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ChessGame]s in the list and returns the deleted rows.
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
  Future<List<ChessGame>> delete(
    _isd.DatabaseSession session,
    List<ChessGame> rows, {
    _isd.OrderByBuilder<ChessGameTable>? orderBy,
    _isd.OrderByListBuilder<ChessGameTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ChessGame>(
      rows,
      orderBy: orderBy?.call(ChessGame.t),
      orderByList: orderByList?.call(ChessGame.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ChessGame].
  Future<ChessGame> deleteRow(
    _isd.DatabaseSession session,
    ChessGame row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ChessGame>(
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
  Future<List<ChessGame>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<ChessGameTable> where,
    _isd.OrderByBuilder<ChessGameTable>? orderBy,
    _isd.OrderByListBuilder<ChessGameTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ChessGame>(
      where: where(ChessGame.t),
      orderBy: orderBy?.call(ChessGame.t),
      orderByList: orderByList?.call(ChessGame.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<ChessGameTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<ChessGame>(
      where: where?.call(ChessGame.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ChessGame] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<ChessGameTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ChessGame>(
      where: where(ChessGame.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
