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

/// The best result on one level of the checkmate puzzles.
abstract class MateLevelResult
    implements _isd.TableRow<int?>, _iss.ProtocolSerialization {
  MateLevelResult._({
    this.id,
    required this.userId,
    required this.mateIn,
    required this.level,
    required this.stars,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory MateLevelResult({
    int? id,
    required _iss.UuidValue userId,
    required int mateIn,
    required int level,
    required int stars,
    DateTime? updatedAt,
  }) = _MateLevelResultImpl;

  factory MateLevelResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return MateLevelResult(
      id: jsonSerialization['id'] as int?,
      userId: _iss.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      mateIn: jsonSerialization['mateIn'] as int,
      level: jsonSerialization['level'] as int,
      stars: jsonSerialization['stars'] as int,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _iss.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = MateLevelResultTable();

  static const db = MateLevelResultRepository._();

  @override
  int? id;

  _iss.UuidValue userId;

  /// Moves to checkmate: 1, 2, 3, or 4 for four and more.
  int mateIn;

  /// The level, from 1.
  int level;

  int stars;

  DateTime updatedAt;

  @override
  _isd.Table<int?> get table => t;

  /// Returns a shallow copy of this [MateLevelResult]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  MateLevelResult copyWith({
    int? id,
    _iss.UuidValue? userId,
    int? mateIn,
    int? level,
    int? stars,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MateLevelResult',
      if (id != null) 'id': id,
      'userId': userId.toJson(),
      'mateIn': mateIn,
      'level': level,
      'stars': stars,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MateLevelResult',
      if (id != null) 'id': id,
      'userId': userId.toJson(),
      'mateIn': mateIn,
      'level': level,
      'stars': stars,
      'updatedAt': updatedAt.toJson(),
    };
  }

  static MateLevelResultInclude include() {
    return MateLevelResultInclude._();
  }

  static MateLevelResultIncludeList includeList({
    _isd.WhereExpressionBuilder<MateLevelResultTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MateLevelResultTable>? orderBy,
    _isd.OrderByListBuilder<MateLevelResultTable>? orderByList,
    MateLevelResultInclude? include,
  }) {
    return MateLevelResultIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MateLevelResult.t),
      orderByList: orderByList?.call(MateLevelResult.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MateLevelResultImpl extends MateLevelResult {
  _MateLevelResultImpl({
    int? id,
    required _iss.UuidValue userId,
    required int mateIn,
    required int level,
    required int stars,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         userId: userId,
         mateIn: mateIn,
         level: level,
         stars: stars,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [MateLevelResult]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  MateLevelResult copyWith({
    Object? id = _Undefined,
    _iss.UuidValue? userId,
    int? mateIn,
    int? level,
    int? stars,
    DateTime? updatedAt,
  }) {
    return MateLevelResult(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      mateIn: mateIn ?? this.mateIn,
      level: level ?? this.level,
      stars: stars ?? this.stars,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class MateLevelResultUpdateTable
    extends _isd.UpdateTable<MateLevelResultTable> {
  MateLevelResultUpdateTable(super.table);

  _isd.ColumnValue<_iss.UuidValue, _iss.UuidValue> userId(
    _iss.UuidValue value,
  ) => _isd.ColumnValue(
    table.userId,
    value,
  );

  _isd.ColumnValue<int, int> mateIn(int value) => _isd.ColumnValue(
    table.mateIn,
    value,
  );

  _isd.ColumnValue<int, int> level(int value) => _isd.ColumnValue(
    table.level,
    value,
  );

  _isd.ColumnValue<int, int> stars(int value) => _isd.ColumnValue(
    table.stars,
    value,
  );

  _isd.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _isd.ColumnValue(
        table.updatedAt,
        value,
      );
}

class MateLevelResultTable extends _isd.Table<int?> {
  MateLevelResultTable({super.tableRelation})
    : super(tableName: 'mate_level_result') {
    updateTable = MateLevelResultUpdateTable(this);
    userId = _isd.ColumnUuid(
      'userId',
      this,
    );
    mateIn = _isd.ColumnInt(
      'mateIn',
      this,
    );
    level = _isd.ColumnInt(
      'level',
      this,
    );
    stars = _isd.ColumnInt(
      'stars',
      this,
    );
    updatedAt = _isd.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final MateLevelResultUpdateTable updateTable;

  late final _isd.ColumnUuid userId;

  /// Moves to checkmate: 1, 2, 3, or 4 for four and more.
  late final _isd.ColumnInt mateIn;

  /// The level, from 1.
  late final _isd.ColumnInt level;

  late final _isd.ColumnInt stars;

  late final _isd.ColumnDateTime updatedAt;

  @override
  List<_isd.Column> get columns => [
    id,
    userId,
    mateIn,
    level,
    stars,
    updatedAt,
  ];
}

class MateLevelResultInclude extends _isd.IncludeObject {
  MateLevelResultInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<int?> get table => MateLevelResult.t;
}

class MateLevelResultIncludeList extends _isd.IncludeList {
  MateLevelResultIncludeList._({
    _isd.WhereExpressionBuilder<MateLevelResultTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MateLevelResult.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<int?> get table => MateLevelResult.t;
}

class MateLevelResultRepository {
  const MateLevelResultRepository._();

  /// Returns a list of [MateLevelResult]s matching the given query parameters.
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
  Future<List<MateLevelResult>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MateLevelResultTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MateLevelResultTable>? orderBy,
    _isd.OrderByListBuilder<MateLevelResultTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MateLevelResult>(
      where: where?.call(MateLevelResult.t),
      orderBy: orderBy?.call(MateLevelResult.t),
      orderByList: orderByList?.call(MateLevelResult.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [MateLevelResult]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `MateLevelResult.t`.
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
  _ida.Stream<List<MateLevelResult>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MateLevelResultTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MateLevelResultTable>? orderBy,
    _isd.OrderByListBuilder<MateLevelResultTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<MateLevelResult>(
      where: where?.call(MateLevelResult.t),
      orderBy: orderBy?.call(MateLevelResult.t),
      orderByList: orderByList?.call(MateLevelResult.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [MateLevelResult] matching the given query parameters.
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
  Future<MateLevelResult?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MateLevelResultTable>? where,
    int? offset,
    _isd.OrderByBuilder<MateLevelResultTable>? orderBy,
    _isd.OrderByListBuilder<MateLevelResultTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MateLevelResult>(
      where: where?.call(MateLevelResult.t),
      orderBy: orderBy?.call(MateLevelResult.t),
      orderByList: orderByList?.call(MateLevelResult.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MateLevelResult] by its [id] or null if no such row exists.
  Future<MateLevelResult?> findById(
    _isd.DatabaseSession session,
    int id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MateLevelResult>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MateLevelResult]s in the list and returns the inserted rows.
  ///
  /// The returned [MateLevelResult]s will have their `id` fields set.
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
  Future<List<MateLevelResult>> insert(
    _isd.DatabaseSession session,
    List<MateLevelResult> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MateLevelResult>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MateLevelResult] and returns the inserted row.
  ///
  /// The returned [MateLevelResult] will have its `id` field set.
  Future<MateLevelResult> insertRow(
    _isd.DatabaseSession session,
    MateLevelResult row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<MateLevelResult>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [MateLevelResult]s in the list and returns the resulting rows.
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
  /// The returned [MateLevelResult]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MateLevelResult>> upsert(
    _isd.DatabaseSession session,
    List<MateLevelResult> rows, {
    required _isd.ColumnSelections<MateLevelResultTable> conflictColumns,
    _isd.ColumnSelections<MateLevelResultTable>? updateColumns,
    _isd.WhereExpressionBuilder<MateLevelResultTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MateLevelResult>(
      rows,
      conflictColumns: conflictColumns(MateLevelResult.t),
      updateColumns: updateColumns?.call(MateLevelResult.t),
      updateWhere: updateWhere?.call(MateLevelResult.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MateLevelResult] and returns the resulting row.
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
  /// The returned [MateLevelResult] will have its `id` field set.
  Future<MateLevelResult?> upsertRow(
    _isd.DatabaseSession session,
    MateLevelResult row, {
    required _isd.ColumnSelections<MateLevelResultTable> conflictColumns,
    _isd.ColumnSelections<MateLevelResultTable>? updateColumns,
    _isd.WhereExpressionBuilder<MateLevelResultTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MateLevelResult>(
      row,
      conflictColumns: conflictColumns(MateLevelResult.t),
      updateColumns: updateColumns?.call(MateLevelResult.t),
      updateWhere: updateWhere?.call(MateLevelResult.t),
      transaction: transaction,
    );
  }

  /// Updates all [MateLevelResult]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MateLevelResult>> update(
    _isd.DatabaseSession session,
    List<MateLevelResult> rows, {
    _isd.ColumnSelections<MateLevelResultTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MateLevelResult>(
      rows,
      columns: columns?.call(MateLevelResult.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MateLevelResult]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MateLevelResult> updateRow(
    _isd.DatabaseSession session,
    MateLevelResult row, {
    _isd.ColumnSelections<MateLevelResultTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<MateLevelResult>(
      row,
      columns: columns?.call(MateLevelResult.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MateLevelResult] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MateLevelResult?> updateById(
    _isd.DatabaseSession session,
    int id, {
    required _isd.ColumnValueListBuilder<MateLevelResultUpdateTable>
    columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<MateLevelResult>(
      id,
      columnValues: columnValues(MateLevelResult.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MateLevelResult]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MateLevelResult>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<MateLevelResultUpdateTable>
    columnValues,
    required _isd.WhereExpressionBuilder<MateLevelResultTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<MateLevelResultTable>? orderBy,
    _isd.OrderByListBuilder<MateLevelResultTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MateLevelResult>(
      columnValues: columnValues(MateLevelResult.t.updateTable),
      where: where(MateLevelResult.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MateLevelResult.t),
      orderByList: orderByList?.call(MateLevelResult.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MateLevelResult]s in the list and returns the deleted rows.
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
  Future<List<MateLevelResult>> delete(
    _isd.DatabaseSession session,
    List<MateLevelResult> rows, {
    _isd.OrderByBuilder<MateLevelResultTable>? orderBy,
    _isd.OrderByListBuilder<MateLevelResultTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MateLevelResult>(
      rows,
      orderBy: orderBy?.call(MateLevelResult.t),
      orderByList: orderByList?.call(MateLevelResult.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MateLevelResult].
  Future<MateLevelResult> deleteRow(
    _isd.DatabaseSession session,
    MateLevelResult row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MateLevelResult>(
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
  Future<List<MateLevelResult>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<MateLevelResultTable> where,
    _isd.OrderByBuilder<MateLevelResultTable>? orderBy,
    _isd.OrderByListBuilder<MateLevelResultTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MateLevelResult>(
      where: where(MateLevelResult.t),
      orderBy: orderBy?.call(MateLevelResult.t),
      orderByList: orderByList?.call(MateLevelResult.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<MateLevelResultTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<MateLevelResult>(
      where: where?.call(MateLevelResult.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MateLevelResult] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<MateLevelResultTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MateLevelResult>(
      where: where(MateLevelResult.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
