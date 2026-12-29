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

/// The result on the puzzle of a day.
abstract class DailyResult
    implements _isd.TableRow<int?>, _iss.ProtocolSerialization {
  DailyResult._({
    this.id,
    required this.userId,
    required this.day,
    required this.stars,
  });

  factory DailyResult({
    int? id,
    required _iss.UuidValue userId,
    required String day,
    required int stars,
  }) = _DailyResultImpl;

  factory DailyResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return DailyResult(
      id: jsonSerialization['id'] as int?,
      userId: _iss.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      day: jsonSerialization['day'] as String,
      stars: jsonSerialization['stars'] as int,
    );
  }

  static final t = DailyResultTable();

  static const db = DailyResultRepository._();

  @override
  int? id;

  _iss.UuidValue userId;

  /// yyyy-mm-dd, UTC.
  String day;

  int stars;

  @override
  _isd.Table<int?> get table => t;

  /// Returns a shallow copy of this [DailyResult]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  DailyResult copyWith({
    int? id,
    _iss.UuidValue? userId,
    String? day,
    int? stars,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DailyResult',
      if (id != null) 'id': id,
      'userId': userId.toJson(),
      'day': day,
      'stars': stars,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DailyResult',
      if (id != null) 'id': id,
      'userId': userId.toJson(),
      'day': day,
      'stars': stars,
    };
  }

  static DailyResultInclude include() {
    return DailyResultInclude._();
  }

  static DailyResultIncludeList includeList({
    _isd.WhereExpressionBuilder<DailyResultTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<DailyResultTable>? orderBy,
    _isd.OrderByListBuilder<DailyResultTable>? orderByList,
    DailyResultInclude? include,
  }) {
    return DailyResultIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DailyResult.t),
      orderByList: orderByList?.call(DailyResult.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DailyResultImpl extends DailyResult {
  _DailyResultImpl({
    int? id,
    required _iss.UuidValue userId,
    required String day,
    required int stars,
  }) : super._(
         id: id,
         userId: userId,
         day: day,
         stars: stars,
       );

  /// Returns a shallow copy of this [DailyResult]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  DailyResult copyWith({
    Object? id = _Undefined,
    _iss.UuidValue? userId,
    String? day,
    int? stars,
  }) {
    return DailyResult(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      day: day ?? this.day,
      stars: stars ?? this.stars,
    );
  }
}

class DailyResultUpdateTable extends _isd.UpdateTable<DailyResultTable> {
  DailyResultUpdateTable(super.table);

  _isd.ColumnValue<_iss.UuidValue, _iss.UuidValue> userId(
    _iss.UuidValue value,
  ) => _isd.ColumnValue(
    table.userId,
    value,
  );

  _isd.ColumnValue<String, String> day(String value) => _isd.ColumnValue(
    table.day,
    value,
  );

  _isd.ColumnValue<int, int> stars(int value) => _isd.ColumnValue(
    table.stars,
    value,
  );
}

class DailyResultTable extends _isd.Table<int?> {
  DailyResultTable({super.tableRelation}) : super(tableName: 'daily_result') {
    updateTable = DailyResultUpdateTable(this);
    userId = _isd.ColumnUuid(
      'userId',
      this,
    );
    day = _isd.ColumnString(
      'day',
      this,
    );
    stars = _isd.ColumnInt(
      'stars',
      this,
    );
  }

  late final DailyResultUpdateTable updateTable;

  late final _isd.ColumnUuid userId;

  /// yyyy-mm-dd, UTC.
  late final _isd.ColumnString day;

  late final _isd.ColumnInt stars;

  @override
  List<_isd.Column> get columns => [
    id,
    userId,
    day,
    stars,
  ];
}

class DailyResultInclude extends _isd.IncludeObject {
  DailyResultInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<int?> get table => DailyResult.t;
}

class DailyResultIncludeList extends _isd.IncludeList {
  DailyResultIncludeList._({
    _isd.WhereExpressionBuilder<DailyResultTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(DailyResult.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<int?> get table => DailyResult.t;
}

class DailyResultRepository {
  const DailyResultRepository._();

  /// Returns a list of [DailyResult]s matching the given query parameters.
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
  Future<List<DailyResult>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<DailyResultTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<DailyResultTable>? orderBy,
    _isd.OrderByListBuilder<DailyResultTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<DailyResult>(
      where: where?.call(DailyResult.t),
      orderBy: orderBy?.call(DailyResult.t),
      orderByList: orderByList?.call(DailyResult.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [DailyResult]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `DailyResult.t`.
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
  _ida.Stream<List<DailyResult>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<DailyResultTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<DailyResultTable>? orderBy,
    _isd.OrderByListBuilder<DailyResultTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<DailyResult>(
      where: where?.call(DailyResult.t),
      orderBy: orderBy?.call(DailyResult.t),
      orderByList: orderByList?.call(DailyResult.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [DailyResult] matching the given query parameters.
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
  Future<DailyResult?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<DailyResultTable>? where,
    int? offset,
    _isd.OrderByBuilder<DailyResultTable>? orderBy,
    _isd.OrderByListBuilder<DailyResultTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<DailyResult>(
      where: where?.call(DailyResult.t),
      orderBy: orderBy?.call(DailyResult.t),
      orderByList: orderByList?.call(DailyResult.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [DailyResult] by its [id] or null if no such row exists.
  Future<DailyResult?> findById(
    _isd.DatabaseSession session,
    int id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<DailyResult>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [DailyResult]s in the list and returns the inserted rows.
  ///
  /// The returned [DailyResult]s will have their `id` fields set.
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
  Future<List<DailyResult>> insert(
    _isd.DatabaseSession session,
    List<DailyResult> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<DailyResult>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [DailyResult] and returns the inserted row.
  ///
  /// The returned [DailyResult] will have its `id` field set.
  Future<DailyResult> insertRow(
    _isd.DatabaseSession session,
    DailyResult row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<DailyResult>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [DailyResult]s in the list and returns the resulting rows.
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
  /// The returned [DailyResult]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DailyResult>> upsert(
    _isd.DatabaseSession session,
    List<DailyResult> rows, {
    required _isd.ColumnSelections<DailyResultTable> conflictColumns,
    _isd.ColumnSelections<DailyResultTable>? updateColumns,
    _isd.WhereExpressionBuilder<DailyResultTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<DailyResult>(
      rows,
      conflictColumns: conflictColumns(DailyResult.t),
      updateColumns: updateColumns?.call(DailyResult.t),
      updateWhere: updateWhere?.call(DailyResult.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [DailyResult] and returns the resulting row.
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
  /// The returned [DailyResult] will have its `id` field set.
  Future<DailyResult?> upsertRow(
    _isd.DatabaseSession session,
    DailyResult row, {
    required _isd.ColumnSelections<DailyResultTable> conflictColumns,
    _isd.ColumnSelections<DailyResultTable>? updateColumns,
    _isd.WhereExpressionBuilder<DailyResultTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<DailyResult>(
      row,
      conflictColumns: conflictColumns(DailyResult.t),
      updateColumns: updateColumns?.call(DailyResult.t),
      updateWhere: updateWhere?.call(DailyResult.t),
      transaction: transaction,
    );
  }

  /// Updates all [DailyResult]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DailyResult>> update(
    _isd.DatabaseSession session,
    List<DailyResult> rows, {
    _isd.ColumnSelections<DailyResultTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<DailyResult>(
      rows,
      columns: columns?.call(DailyResult.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [DailyResult]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<DailyResult> updateRow(
    _isd.DatabaseSession session,
    DailyResult row, {
    _isd.ColumnSelections<DailyResultTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<DailyResult>(
      row,
      columns: columns?.call(DailyResult.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DailyResult] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<DailyResult?> updateById(
    _isd.DatabaseSession session,
    int id, {
    required _isd.ColumnValueListBuilder<DailyResultUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<DailyResult>(
      id,
      columnValues: columnValues(DailyResult.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [DailyResult]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DailyResult>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<DailyResultUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<DailyResultTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<DailyResultTable>? orderBy,
    _isd.OrderByListBuilder<DailyResultTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<DailyResult>(
      columnValues: columnValues(DailyResult.t.updateTable),
      where: where(DailyResult.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DailyResult.t),
      orderByList: orderByList?.call(DailyResult.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [DailyResult]s in the list and returns the deleted rows.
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
  Future<List<DailyResult>> delete(
    _isd.DatabaseSession session,
    List<DailyResult> rows, {
    _isd.OrderByBuilder<DailyResultTable>? orderBy,
    _isd.OrderByListBuilder<DailyResultTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<DailyResult>(
      rows,
      orderBy: orderBy?.call(DailyResult.t),
      orderByList: orderByList?.call(DailyResult.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [DailyResult].
  Future<DailyResult> deleteRow(
    _isd.DatabaseSession session,
    DailyResult row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<DailyResult>(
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
  Future<List<DailyResult>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<DailyResultTable> where,
    _isd.OrderByBuilder<DailyResultTable>? orderBy,
    _isd.OrderByListBuilder<DailyResultTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<DailyResult>(
      where: where(DailyResult.t),
      orderBy: orderBy?.call(DailyResult.t),
      orderByList: orderByList?.call(DailyResult.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<DailyResultTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<DailyResult>(
      where: where?.call(DailyResult.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [DailyResult] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<DailyResultTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<DailyResult>(
      where: where(DailyResult.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
