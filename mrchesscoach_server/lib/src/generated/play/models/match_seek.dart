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
import 'package:serverpod/serverpod.dart' as _is;
import '../../play/models/tempo.dart' as _igi7oh87;

/// Someone waiting for a quick match.
abstract class MatchSeek
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  MatchSeek._({
    this.id,
    required this.userId,
    required this.tempo,
    required this.rating,
    DateTime? since,
    DateTime? seenAt,
    this.matchId,
  }) : since = since ?? DateTime.now(),
       seenAt = seenAt ?? DateTime.now();

  factory MatchSeek({
    int? id,
    required _is.UuidValue userId,
    required _igi7oh87.Tempo tempo,
    required int rating,
    DateTime? since,
    DateTime? seenAt,
    int? matchId,
  }) = _MatchSeekImpl;

  factory MatchSeek.fromJson(Map<String, dynamic> jsonSerialization) {
    return MatchSeek(
      id: jsonSerialization['id'] as int?,
      userId: _is.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      tempo: _igi7oh87.Tempo.fromJson((jsonSerialization['tempo'] as String)),
      rating: jsonSerialization['rating'] as int,
      since: jsonSerialization['since'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['since']),
      seenAt: jsonSerialization['seenAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['seenAt']),
      matchId: jsonSerialization['matchId'] as int?,
    );
  }

  static final t = MatchSeekTable();

  static const db = MatchSeekRepository._();

  @override
  int? id;

  _is.UuidValue userId;

  _igi7oh87.Tempo tempo;

  int rating;

  DateTime since;

  /// Renewed while the player waits; an old one is ignored.
  DateTime seenAt;

  /// The game that was found.
  int? matchId;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [MatchSeek]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MatchSeek copyWith({
    int? id,
    _is.UuidValue? userId,
    _igi7oh87.Tempo? tempo,
    int? rating,
    DateTime? since,
    DateTime? seenAt,
    int? matchId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MatchSeek',
      if (id != null) 'id': id,
      'userId': userId.toJson(),
      'tempo': tempo.toJson(),
      'rating': rating,
      'since': since.toJson(),
      'seenAt': seenAt.toJson(),
      if (matchId != null) 'matchId': matchId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static MatchSeekInclude include() {
    return MatchSeekInclude._();
  }

  static MatchSeekIncludeList includeList({
    _is.WhereExpressionBuilder<MatchSeekTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MatchSeekTable>? orderBy,
    _is.OrderByListBuilder<MatchSeekTable>? orderByList,
    MatchSeekInclude? include,
  }) {
    return MatchSeekIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MatchSeek.t),
      orderByList: orderByList?.call(MatchSeek.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MatchSeekImpl extends MatchSeek {
  _MatchSeekImpl({
    int? id,
    required _is.UuidValue userId,
    required _igi7oh87.Tempo tempo,
    required int rating,
    DateTime? since,
    DateTime? seenAt,
    int? matchId,
  }) : super._(
         id: id,
         userId: userId,
         tempo: tempo,
         rating: rating,
         since: since,
         seenAt: seenAt,
         matchId: matchId,
       );

  /// Returns a shallow copy of this [MatchSeek]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MatchSeek copyWith({
    Object? id = _Undefined,
    _is.UuidValue? userId,
    _igi7oh87.Tempo? tempo,
    int? rating,
    DateTime? since,
    DateTime? seenAt,
    Object? matchId = _Undefined,
  }) {
    return MatchSeek(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      tempo: tempo ?? this.tempo,
      rating: rating ?? this.rating,
      since: since ?? this.since,
      seenAt: seenAt ?? this.seenAt,
      matchId: matchId is int? ? matchId : this.matchId,
    );
  }
}

class MatchSeekUpdateTable extends _is.UpdateTable<MatchSeekTable> {
  MatchSeekUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> userId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.userId,
        value,
      );

  _is.ColumnValue<_igi7oh87.Tempo, _igi7oh87.Tempo> tempo(
    _igi7oh87.Tempo value,
  ) => _is.ColumnValue(
    table.tempo,
    value,
  );

  _is.ColumnValue<int, int> rating(int value) => _is.ColumnValue(
    table.rating,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> since(DateTime value) => _is.ColumnValue(
    table.since,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> seenAt(DateTime value) => _is.ColumnValue(
    table.seenAt,
    value,
  );

  _is.ColumnValue<int, int> matchId(int? value) => _is.ColumnValue(
    table.matchId,
    value,
  );
}

class MatchSeekTable extends _is.Table<int?> {
  MatchSeekTable({super.tableRelation}) : super(tableName: 'match_seek') {
    updateTable = MatchSeekUpdateTable(this);
    userId = _is.ColumnUuid(
      'userId',
      this,
    );
    tempo = _is.ColumnEnum(
      'tempo',
      this,
      _is.EnumSerialization.byName,
    );
    rating = _is.ColumnInt(
      'rating',
      this,
    );
    since = _is.ColumnDateTime(
      'since',
      this,
      hasDefault: true,
    );
    seenAt = _is.ColumnDateTime(
      'seenAt',
      this,
      hasDefault: true,
    );
    matchId = _is.ColumnInt(
      'matchId',
      this,
    );
  }

  late final MatchSeekUpdateTable updateTable;

  late final _is.ColumnUuid userId;

  late final _is.ColumnEnum<_igi7oh87.Tempo> tempo;

  late final _is.ColumnInt rating;

  late final _is.ColumnDateTime since;

  /// Renewed while the player waits; an old one is ignored.
  late final _is.ColumnDateTime seenAt;

  /// The game that was found.
  late final _is.ColumnInt matchId;

  @override
  List<_is.Column> get columns => [
    id,
    userId,
    tempo,
    rating,
    since,
    seenAt,
    matchId,
  ];
}

class MatchSeekInclude extends _is.IncludeObject {
  MatchSeekInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => MatchSeek.t;
}

class MatchSeekIncludeList extends _is.IncludeList {
  MatchSeekIncludeList._({
    _is.WhereExpressionBuilder<MatchSeekTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MatchSeek.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => MatchSeek.t;
}

class MatchSeekRepository {
  const MatchSeekRepository._();

  /// Returns a list of [MatchSeek]s matching the given query parameters.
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
  Future<List<MatchSeek>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MatchSeekTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MatchSeekTable>? orderBy,
    _is.OrderByListBuilder<MatchSeekTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MatchSeek>(
      where: where?.call(MatchSeek.t),
      orderBy: orderBy?.call(MatchSeek.t),
      orderByList: orderByList?.call(MatchSeek.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [MatchSeek]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `MatchSeek.t`.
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
  _ida.Stream<List<MatchSeek>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MatchSeekTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MatchSeekTable>? orderBy,
    _is.OrderByListBuilder<MatchSeekTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<MatchSeek>(
      where: where?.call(MatchSeek.t),
      orderBy: orderBy?.call(MatchSeek.t),
      orderByList: orderByList?.call(MatchSeek.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [MatchSeek] matching the given query parameters.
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
  Future<MatchSeek?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MatchSeekTable>? where,
    int? offset,
    _is.OrderByBuilder<MatchSeekTable>? orderBy,
    _is.OrderByListBuilder<MatchSeekTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MatchSeek>(
      where: where?.call(MatchSeek.t),
      orderBy: orderBy?.call(MatchSeek.t),
      orderByList: orderByList?.call(MatchSeek.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MatchSeek] by its [id] or null if no such row exists.
  Future<MatchSeek?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MatchSeek>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MatchSeek]s in the list and returns the inserted rows.
  ///
  /// The returned [MatchSeek]s will have their `id` fields set.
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
  Future<List<MatchSeek>> insert(
    _is.DatabaseSession session,
    List<MatchSeek> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MatchSeek>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MatchSeek] and returns the inserted row.
  ///
  /// The returned [MatchSeek] will have its `id` field set.
  Future<MatchSeek> insertRow(
    _is.DatabaseSession session,
    MatchSeek row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<MatchSeek>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [MatchSeek]s in the list and returns the resulting rows.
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
  /// The returned [MatchSeek]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MatchSeek>> upsert(
    _is.DatabaseSession session,
    List<MatchSeek> rows, {
    required _is.ColumnSelections<MatchSeekTable> conflictColumns,
    _is.ColumnSelections<MatchSeekTable>? updateColumns,
    _is.WhereExpressionBuilder<MatchSeekTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MatchSeek>(
      rows,
      conflictColumns: conflictColumns(MatchSeek.t),
      updateColumns: updateColumns?.call(MatchSeek.t),
      updateWhere: updateWhere?.call(MatchSeek.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MatchSeek] and returns the resulting row.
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
  /// The returned [MatchSeek] will have its `id` field set.
  Future<MatchSeek?> upsertRow(
    _is.DatabaseSession session,
    MatchSeek row, {
    required _is.ColumnSelections<MatchSeekTable> conflictColumns,
    _is.ColumnSelections<MatchSeekTable>? updateColumns,
    _is.WhereExpressionBuilder<MatchSeekTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MatchSeek>(
      row,
      conflictColumns: conflictColumns(MatchSeek.t),
      updateColumns: updateColumns?.call(MatchSeek.t),
      updateWhere: updateWhere?.call(MatchSeek.t),
      transaction: transaction,
    );
  }

  /// Updates all [MatchSeek]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MatchSeek>> update(
    _is.DatabaseSession session,
    List<MatchSeek> rows, {
    _is.ColumnSelections<MatchSeekTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MatchSeek>(
      rows,
      columns: columns?.call(MatchSeek.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MatchSeek]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MatchSeek> updateRow(
    _is.DatabaseSession session,
    MatchSeek row, {
    _is.ColumnSelections<MatchSeekTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<MatchSeek>(
      row,
      columns: columns?.call(MatchSeek.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MatchSeek] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MatchSeek?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<MatchSeekUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<MatchSeek>(
      id,
      columnValues: columnValues(MatchSeek.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MatchSeek]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MatchSeek>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<MatchSeekUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<MatchSeekTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MatchSeekTable>? orderBy,
    _is.OrderByListBuilder<MatchSeekTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MatchSeek>(
      columnValues: columnValues(MatchSeek.t.updateTable),
      where: where(MatchSeek.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MatchSeek.t),
      orderByList: orderByList?.call(MatchSeek.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MatchSeek]s in the list and returns the deleted rows.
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
  Future<List<MatchSeek>> delete(
    _is.DatabaseSession session,
    List<MatchSeek> rows, {
    _is.OrderByBuilder<MatchSeekTable>? orderBy,
    _is.OrderByListBuilder<MatchSeekTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MatchSeek>(
      rows,
      orderBy: orderBy?.call(MatchSeek.t),
      orderByList: orderByList?.call(MatchSeek.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MatchSeek].
  Future<MatchSeek> deleteRow(
    _is.DatabaseSession session,
    MatchSeek row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MatchSeek>(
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
  Future<List<MatchSeek>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MatchSeekTable> where,
    _is.OrderByBuilder<MatchSeekTable>? orderBy,
    _is.OrderByListBuilder<MatchSeekTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MatchSeek>(
      where: where(MatchSeek.t),
      orderBy: orderBy?.call(MatchSeek.t),
      orderByList: orderByList?.call(MatchSeek.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MatchSeekTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<MatchSeek>(
      where: where?.call(MatchSeek.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MatchSeek] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MatchSeekTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MatchSeek>(
      where: where(MatchSeek.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
