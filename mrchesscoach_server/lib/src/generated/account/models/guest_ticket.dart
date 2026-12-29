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

/// Lets someone who signs in bring along what they did as a guest. Only the
/// guest gets the secret, and it works once.
abstract class GuestTicket
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  GuestTicket._({
    this.id,
    required this.secretHash,
    required this.guestId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory GuestTicket({
    int? id,
    required String secretHash,
    required _is.UuidValue guestId,
    DateTime? createdAt,
  }) = _GuestTicketImpl;

  factory GuestTicket.fromJson(Map<String, dynamic> jsonSerialization) {
    return GuestTicket(
      id: jsonSerialization['id'] as int?,
      secretHash: jsonSerialization['secretHash'] as String,
      guestId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['guestId'],
      ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = GuestTicketTable();

  static const db = GuestTicketRepository._();

  @override
  int? id;

  /// SHA-256 of the secret.
  String secretHash;

  _is.UuidValue guestId;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [GuestTicket]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  GuestTicket copyWith({
    int? id,
    String? secretHash,
    _is.UuidValue? guestId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GuestTicket',
      if (id != null) 'id': id,
      'secretHash': secretHash,
      'guestId': guestId.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static GuestTicketInclude include() {
    return GuestTicketInclude._();
  }

  static GuestTicketIncludeList includeList({
    _is.WhereExpressionBuilder<GuestTicketTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GuestTicketTable>? orderBy,
    _is.OrderByListBuilder<GuestTicketTable>? orderByList,
    GuestTicketInclude? include,
  }) {
    return GuestTicketIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GuestTicket.t),
      orderByList: orderByList?.call(GuestTicket.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GuestTicketImpl extends GuestTicket {
  _GuestTicketImpl({
    int? id,
    required String secretHash,
    required _is.UuidValue guestId,
    DateTime? createdAt,
  }) : super._(
         id: id,
         secretHash: secretHash,
         guestId: guestId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [GuestTicket]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  GuestTicket copyWith({
    Object? id = _Undefined,
    String? secretHash,
    _is.UuidValue? guestId,
    DateTime? createdAt,
  }) {
    return GuestTicket(
      id: id is int? ? id : this.id,
      secretHash: secretHash ?? this.secretHash,
      guestId: guestId ?? this.guestId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class GuestTicketUpdateTable extends _is.UpdateTable<GuestTicketTable> {
  GuestTicketUpdateTable(super.table);

  _is.ColumnValue<String, String> secretHash(String value) => _is.ColumnValue(
    table.secretHash,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> guestId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.guestId,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class GuestTicketTable extends _is.Table<int?> {
  GuestTicketTable({super.tableRelation}) : super(tableName: 'guest_ticket') {
    updateTable = GuestTicketUpdateTable(this);
    secretHash = _is.ColumnString(
      'secretHash',
      this,
    );
    guestId = _is.ColumnUuid(
      'guestId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final GuestTicketUpdateTable updateTable;

  /// SHA-256 of the secret.
  late final _is.ColumnString secretHash;

  late final _is.ColumnUuid guestId;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    secretHash,
    guestId,
    createdAt,
  ];
}

class GuestTicketInclude extends _is.IncludeObject {
  GuestTicketInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => GuestTicket.t;
}

class GuestTicketIncludeList extends _is.IncludeList {
  GuestTicketIncludeList._({
    _is.WhereExpressionBuilder<GuestTicketTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(GuestTicket.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => GuestTicket.t;
}

class GuestTicketRepository {
  const GuestTicketRepository._();

  /// Returns a list of [GuestTicket]s matching the given query parameters.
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
  Future<List<GuestTicket>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GuestTicketTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GuestTicketTable>? orderBy,
    _is.OrderByListBuilder<GuestTicketTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<GuestTicket>(
      where: where?.call(GuestTicket.t),
      orderBy: orderBy?.call(GuestTicket.t),
      orderByList: orderByList?.call(GuestTicket.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [GuestTicket]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `GuestTicket.t`.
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
  _ida.Stream<List<GuestTicket>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GuestTicketTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GuestTicketTable>? orderBy,
    _is.OrderByListBuilder<GuestTicketTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<GuestTicket>(
      where: where?.call(GuestTicket.t),
      orderBy: orderBy?.call(GuestTicket.t),
      orderByList: orderByList?.call(GuestTicket.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [GuestTicket] matching the given query parameters.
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
  Future<GuestTicket?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GuestTicketTable>? where,
    int? offset,
    _is.OrderByBuilder<GuestTicketTable>? orderBy,
    _is.OrderByListBuilder<GuestTicketTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<GuestTicket>(
      where: where?.call(GuestTicket.t),
      orderBy: orderBy?.call(GuestTicket.t),
      orderByList: orderByList?.call(GuestTicket.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [GuestTicket] by its [id] or null if no such row exists.
  Future<GuestTicket?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<GuestTicket>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [GuestTicket]s in the list and returns the inserted rows.
  ///
  /// The returned [GuestTicket]s will have their `id` fields set.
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
  Future<List<GuestTicket>> insert(
    _is.DatabaseSession session,
    List<GuestTicket> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<GuestTicket>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [GuestTicket] and returns the inserted row.
  ///
  /// The returned [GuestTicket] will have its `id` field set.
  Future<GuestTicket> insertRow(
    _is.DatabaseSession session,
    GuestTicket row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<GuestTicket>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [GuestTicket]s in the list and returns the resulting rows.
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
  /// The returned [GuestTicket]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GuestTicket>> upsert(
    _is.DatabaseSession session,
    List<GuestTicket> rows, {
    required _is.ColumnSelections<GuestTicketTable> conflictColumns,
    _is.ColumnSelections<GuestTicketTable>? updateColumns,
    _is.WhereExpressionBuilder<GuestTicketTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<GuestTicket>(
      rows,
      conflictColumns: conflictColumns(GuestTicket.t),
      updateColumns: updateColumns?.call(GuestTicket.t),
      updateWhere: updateWhere?.call(GuestTicket.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [GuestTicket] and returns the resulting row.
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
  /// The returned [GuestTicket] will have its `id` field set.
  Future<GuestTicket?> upsertRow(
    _is.DatabaseSession session,
    GuestTicket row, {
    required _is.ColumnSelections<GuestTicketTable> conflictColumns,
    _is.ColumnSelections<GuestTicketTable>? updateColumns,
    _is.WhereExpressionBuilder<GuestTicketTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<GuestTicket>(
      row,
      conflictColumns: conflictColumns(GuestTicket.t),
      updateColumns: updateColumns?.call(GuestTicket.t),
      updateWhere: updateWhere?.call(GuestTicket.t),
      transaction: transaction,
    );
  }

  /// Updates all [GuestTicket]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GuestTicket>> update(
    _is.DatabaseSession session,
    List<GuestTicket> rows, {
    _is.ColumnSelections<GuestTicketTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<GuestTicket>(
      rows,
      columns: columns?.call(GuestTicket.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [GuestTicket]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<GuestTicket> updateRow(
    _is.DatabaseSession session,
    GuestTicket row, {
    _is.ColumnSelections<GuestTicketTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<GuestTicket>(
      row,
      columns: columns?.call(GuestTicket.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GuestTicket] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<GuestTicket?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<GuestTicketUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<GuestTicket>(
      id,
      columnValues: columnValues(GuestTicket.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [GuestTicket]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GuestTicket>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<GuestTicketUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<GuestTicketTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GuestTicketTable>? orderBy,
    _is.OrderByListBuilder<GuestTicketTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<GuestTicket>(
      columnValues: columnValues(GuestTicket.t.updateTable),
      where: where(GuestTicket.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GuestTicket.t),
      orderByList: orderByList?.call(GuestTicket.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [GuestTicket]s in the list and returns the deleted rows.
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
  Future<List<GuestTicket>> delete(
    _is.DatabaseSession session,
    List<GuestTicket> rows, {
    _is.OrderByBuilder<GuestTicketTable>? orderBy,
    _is.OrderByListBuilder<GuestTicketTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<GuestTicket>(
      rows,
      orderBy: orderBy?.call(GuestTicket.t),
      orderByList: orderByList?.call(GuestTicket.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [GuestTicket].
  Future<GuestTicket> deleteRow(
    _is.DatabaseSession session,
    GuestTicket row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<GuestTicket>(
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
  Future<List<GuestTicket>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<GuestTicketTable> where,
    _is.OrderByBuilder<GuestTicketTable>? orderBy,
    _is.OrderByListBuilder<GuestTicketTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<GuestTicket>(
      where: where(GuestTicket.t),
      orderBy: orderBy?.call(GuestTicket.t),
      orderByList: orderByList?.call(GuestTicket.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GuestTicketTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<GuestTicket>(
      where: where?.call(GuestTicket.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [GuestTicket] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<GuestTicketTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<GuestTicket>(
      where: where(GuestTicket.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
