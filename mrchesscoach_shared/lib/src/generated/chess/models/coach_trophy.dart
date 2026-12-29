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
import 'package:serverpod_database/serverpod_database.dart' as _isd;
import 'package:serverpod_serialization/serverpod_serialization.dart' as _iss;

/// A win against the coach at one of his strengths, without help or undo.
abstract class CoachTrophy
    implements _isd.TableRow<int?>, _iss.ProtocolSerialization {
  CoachTrophy._({
    this.id,
    this.userId,
    required this.level,
    required this.gameId,
    required this.moves,
    DateTime? wonAt,
  }) : wonAt = wonAt ?? DateTime.now();

  factory CoachTrophy({
    int? id,
    _iss.UuidValue? userId,
    required int level,
    required int gameId,
    required int moves,
    DateTime? wonAt,
  }) = _CoachTrophyImpl;

  factory CoachTrophy.fromJson(Map<String, dynamic> jsonSerialization) {
    return CoachTrophy(
      id: jsonSerialization['id'] as int?,
      userId: jsonSerialization['userId'] == null
          ? null
          : _iss.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      level: jsonSerialization['level'] as int,
      gameId: jsonSerialization['gameId'] as int,
      moves: jsonSerialization['moves'] as int,
      wonAt: jsonSerialization['wonAt'] == null
          ? null
          : _iss.DateTimeJsonExtension.fromJson(jsonSerialization['wonAt']),
    );
  }

  static final t = CoachTrophyTable();

  static const db = CoachTrophyRepository._();

  @override
  int? id;

  _iss.UuidValue? userId;

  int level;

  int gameId;

  /// The player's moves in that game.
  int moves;

  DateTime wonAt;

  @override
  _isd.Table<int?> get table => t;

  /// Returns a shallow copy of this [CoachTrophy]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  CoachTrophy copyWith({
    int? id,
    _iss.UuidValue? userId = const _iss.$UndefinedUuidValue(),
    int? level,
    int? gameId,
    int? moves,
    DateTime? wonAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CoachTrophy',
      if (id != null) 'id': id,
      if (userId != null) 'userId': userId?.toJson(),
      'level': level,
      'gameId': gameId,
      'moves': moves,
      'wonAt': wonAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CoachTrophy',
      if (id != null) 'id': id,
      if (userId != null) 'userId': userId?.toJson(),
      'level': level,
      'gameId': gameId,
      'moves': moves,
      'wonAt': wonAt.toJson(),
    };
  }

  static CoachTrophyInclude include() {
    return CoachTrophyInclude._();
  }

  static CoachTrophyIncludeList includeList({
    _isd.WhereExpressionBuilder<CoachTrophyTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<CoachTrophyTable>? orderBy,
    _isd.OrderByListBuilder<CoachTrophyTable>? orderByList,
    CoachTrophyInclude? include,
  }) {
    return CoachTrophyIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CoachTrophy.t),
      orderByList: orderByList?.call(CoachTrophy.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CoachTrophyImpl extends CoachTrophy {
  _CoachTrophyImpl({
    int? id,
    _iss.UuidValue? userId,
    required int level,
    required int gameId,
    required int moves,
    DateTime? wonAt,
  }) : super._(
         id: id,
         userId: userId,
         level: level,
         gameId: gameId,
         moves: moves,
         wonAt: wonAt,
       );

  /// Returns a shallow copy of this [CoachTrophy]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  CoachTrophy copyWith({
    Object? id = _Undefined,
    _iss.UuidValue? userId = const _iss.$UndefinedUuidValue(),
    int? level,
    int? gameId,
    int? moves,
    DateTime? wonAt,
  }) {
    return CoachTrophy(
      id: id is int? ? id : this.id,
      userId: userId is _iss.UndefinedSentinel ? this.userId : userId,
      level: level ?? this.level,
      gameId: gameId ?? this.gameId,
      moves: moves ?? this.moves,
      wonAt: wonAt ?? this.wonAt,
    );
  }
}

class CoachTrophyUpdateTable extends _isd.UpdateTable<CoachTrophyTable> {
  CoachTrophyUpdateTable(super.table);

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

  _isd.ColumnValue<int, int> gameId(int value) => _isd.ColumnValue(
    table.gameId,
    value,
  );

  _isd.ColumnValue<int, int> moves(int value) => _isd.ColumnValue(
    table.moves,
    value,
  );

  _isd.ColumnValue<DateTime, DateTime> wonAt(DateTime value) =>
      _isd.ColumnValue(
        table.wonAt,
        value,
      );
}

class CoachTrophyTable extends _isd.Table<int?> {
  CoachTrophyTable({super.tableRelation}) : super(tableName: 'coach_trophy') {
    updateTable = CoachTrophyUpdateTable(this);
    userId = _isd.ColumnUuid(
      'userId',
      this,
    );
    level = _isd.ColumnInt(
      'level',
      this,
    );
    gameId = _isd.ColumnInt(
      'gameId',
      this,
    );
    moves = _isd.ColumnInt(
      'moves',
      this,
    );
    wonAt = _isd.ColumnDateTime(
      'wonAt',
      this,
      hasDefault: true,
    );
  }

  late final CoachTrophyUpdateTable updateTable;

  late final _isd.ColumnUuid userId;

  late final _isd.ColumnInt level;

  late final _isd.ColumnInt gameId;

  /// The player's moves in that game.
  late final _isd.ColumnInt moves;

  late final _isd.ColumnDateTime wonAt;

  @override
  List<_isd.Column> get columns => [
    id,
    userId,
    level,
    gameId,
    moves,
    wonAt,
  ];
}

class CoachTrophyInclude extends _isd.IncludeObject {
  CoachTrophyInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<int?> get table => CoachTrophy.t;
}

class CoachTrophyIncludeList extends _isd.IncludeList {
  CoachTrophyIncludeList._({
    _isd.WhereExpressionBuilder<CoachTrophyTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CoachTrophy.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<int?> get table => CoachTrophy.t;
}

class CoachTrophyRepository {
  const CoachTrophyRepository._();

  /// Returns a list of [CoachTrophy]s matching the given query parameters.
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
  Future<List<CoachTrophy>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<CoachTrophyTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<CoachTrophyTable>? orderBy,
    _isd.OrderByListBuilder<CoachTrophyTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CoachTrophy>(
      where: where?.call(CoachTrophy.t),
      orderBy: orderBy?.call(CoachTrophy.t),
      orderByList: orderByList?.call(CoachTrophy.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [CoachTrophy]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `CoachTrophy.t`.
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
  _ida.Stream<List<CoachTrophy>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<CoachTrophyTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<CoachTrophyTable>? orderBy,
    _isd.OrderByListBuilder<CoachTrophyTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<CoachTrophy>(
      where: where?.call(CoachTrophy.t),
      orderBy: orderBy?.call(CoachTrophy.t),
      orderByList: orderByList?.call(CoachTrophy.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [CoachTrophy] matching the given query parameters.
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
  Future<CoachTrophy?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<CoachTrophyTable>? where,
    int? offset,
    _isd.OrderByBuilder<CoachTrophyTable>? orderBy,
    _isd.OrderByListBuilder<CoachTrophyTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CoachTrophy>(
      where: where?.call(CoachTrophy.t),
      orderBy: orderBy?.call(CoachTrophy.t),
      orderByList: orderByList?.call(CoachTrophy.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CoachTrophy] by its [id] or null if no such row exists.
  Future<CoachTrophy?> findById(
    _isd.DatabaseSession session,
    int id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CoachTrophy>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CoachTrophy]s in the list and returns the inserted rows.
  ///
  /// The returned [CoachTrophy]s will have their `id` fields set.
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
  Future<List<CoachTrophy>> insert(
    _isd.DatabaseSession session,
    List<CoachTrophy> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CoachTrophy>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CoachTrophy] and returns the inserted row.
  ///
  /// The returned [CoachTrophy] will have its `id` field set.
  Future<CoachTrophy> insertRow(
    _isd.DatabaseSession session,
    CoachTrophy row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<CoachTrophy>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [CoachTrophy]s in the list and returns the resulting rows.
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
  /// The returned [CoachTrophy]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CoachTrophy>> upsert(
    _isd.DatabaseSession session,
    List<CoachTrophy> rows, {
    required _isd.ColumnSelections<CoachTrophyTable> conflictColumns,
    _isd.ColumnSelections<CoachTrophyTable>? updateColumns,
    _isd.WhereExpressionBuilder<CoachTrophyTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CoachTrophy>(
      rows,
      conflictColumns: conflictColumns(CoachTrophy.t),
      updateColumns: updateColumns?.call(CoachTrophy.t),
      updateWhere: updateWhere?.call(CoachTrophy.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CoachTrophy] and returns the resulting row.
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
  /// The returned [CoachTrophy] will have its `id` field set.
  Future<CoachTrophy?> upsertRow(
    _isd.DatabaseSession session,
    CoachTrophy row, {
    required _isd.ColumnSelections<CoachTrophyTable> conflictColumns,
    _isd.ColumnSelections<CoachTrophyTable>? updateColumns,
    _isd.WhereExpressionBuilder<CoachTrophyTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CoachTrophy>(
      row,
      conflictColumns: conflictColumns(CoachTrophy.t),
      updateColumns: updateColumns?.call(CoachTrophy.t),
      updateWhere: updateWhere?.call(CoachTrophy.t),
      transaction: transaction,
    );
  }

  /// Updates all [CoachTrophy]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CoachTrophy>> update(
    _isd.DatabaseSession session,
    List<CoachTrophy> rows, {
    _isd.ColumnSelections<CoachTrophyTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CoachTrophy>(
      rows,
      columns: columns?.call(CoachTrophy.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CoachTrophy]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CoachTrophy> updateRow(
    _isd.DatabaseSession session,
    CoachTrophy row, {
    _isd.ColumnSelections<CoachTrophyTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<CoachTrophy>(
      row,
      columns: columns?.call(CoachTrophy.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CoachTrophy] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CoachTrophy?> updateById(
    _isd.DatabaseSession session,
    int id, {
    required _isd.ColumnValueListBuilder<CoachTrophyUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<CoachTrophy>(
      id,
      columnValues: columnValues(CoachTrophy.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CoachTrophy]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CoachTrophy>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<CoachTrophyUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<CoachTrophyTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<CoachTrophyTable>? orderBy,
    _isd.OrderByListBuilder<CoachTrophyTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CoachTrophy>(
      columnValues: columnValues(CoachTrophy.t.updateTable),
      where: where(CoachTrophy.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CoachTrophy.t),
      orderByList: orderByList?.call(CoachTrophy.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CoachTrophy]s in the list and returns the deleted rows.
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
  Future<List<CoachTrophy>> delete(
    _isd.DatabaseSession session,
    List<CoachTrophy> rows, {
    _isd.OrderByBuilder<CoachTrophyTable>? orderBy,
    _isd.OrderByListBuilder<CoachTrophyTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CoachTrophy>(
      rows,
      orderBy: orderBy?.call(CoachTrophy.t),
      orderByList: orderByList?.call(CoachTrophy.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CoachTrophy].
  Future<CoachTrophy> deleteRow(
    _isd.DatabaseSession session,
    CoachTrophy row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CoachTrophy>(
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
  Future<List<CoachTrophy>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<CoachTrophyTable> where,
    _isd.OrderByBuilder<CoachTrophyTable>? orderBy,
    _isd.OrderByListBuilder<CoachTrophyTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CoachTrophy>(
      where: where(CoachTrophy.t),
      orderBy: orderBy?.call(CoachTrophy.t),
      orderByList: orderByList?.call(CoachTrophy.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<CoachTrophyTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<CoachTrophy>(
      where: where?.call(CoachTrophy.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CoachTrophy] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<CoachTrophyTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CoachTrophy>(
      where: where(CoachTrophy.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
