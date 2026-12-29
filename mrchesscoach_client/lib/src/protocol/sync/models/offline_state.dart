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
import 'package:mrchesscoach_client/src/protocol/protocol.dart' as _iqtjiupe;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:serverpod_database/serverpod_database.dart' as _isd;

/// Kept only on the device: how its data looked when it last matched the
/// server's, to find what was done offline since.
abstract class OfflineState
    implements _isd.TableRow<int?>, _isc.ProtocolSerialization {
  OfflineState._({
    this.id,
    this.player,
    required this.base,
  });

  factory OfflineState({
    int? id,
    String? player,
    required Map<String, String> base,
  }) = _OfflineStateImpl;

  factory OfflineState.fromJson(Map<String, dynamic> jsonSerialization) {
    return OfflineState(
      id: jsonSerialization['id'] as int?,
      player: jsonSerialization['player'] as String?,
      base: _iqtjiupe.Protocol().deserialize<Map<String, String>>(
        jsonSerialization['base'],
      ),
    );
  }

  static final t = OfflineStateTable();

  static const db = OfflineStateRepository._();

  @override
  int? id;

  /// Who the data belongs to, or null if this device never reached the server.
  String? player;

  /// A fingerprint of every row, by its table and key.
  Map<String, String> base;

  @override
  _isd.Table<int?> get table => t;

  /// Returns a shallow copy of this [OfflineState]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  OfflineState copyWith({
    int? id,
    String? player,
    Map<String, String>? base,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OfflineState',
      if (id != null) 'id': id,
      if (player != null) 'player': player,
      'base': base.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OfflineState',
      if (id != null) 'id': id,
      if (player != null) 'player': player,
      'base': base.toJson(),
    };
  }

  static OfflineStateInclude include() {
    return OfflineStateInclude._();
  }

  static OfflineStateIncludeList includeList({
    _isd.WhereExpressionBuilder<OfflineStateTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<OfflineStateTable>? orderBy,
    _isd.OrderByListBuilder<OfflineStateTable>? orderByList,
    OfflineStateInclude? include,
  }) {
    return OfflineStateIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OfflineState.t),
      orderByList: orderByList?.call(OfflineState.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OfflineStateImpl extends OfflineState {
  _OfflineStateImpl({
    int? id,
    String? player,
    required Map<String, String> base,
  }) : super._(
         id: id,
         player: player,
         base: base,
       );

  /// Returns a shallow copy of this [OfflineState]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  OfflineState copyWith({
    Object? id = _Undefined,
    Object? player = _Undefined,
    Map<String, String>? base,
  }) {
    return OfflineState(
      id: id is int? ? id : this.id,
      player: player is String? ? player : this.player,
      base:
          base ??
          this.base.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
    );
  }
}

class OfflineStateUpdateTable extends _isd.UpdateTable<OfflineStateTable> {
  OfflineStateUpdateTable(super.table);

  _isd.ColumnValue<String, String> player(String? value) => _isd.ColumnValue(
    table.player,
    value,
  );

  _isd.ColumnValue<Map<String, String>, Map<String, String>> base(
    Map<String, String> value,
  ) => _isd.ColumnValue(
    table.base,
    value,
  );
}

class OfflineStateTable extends _isd.Table<int?> {
  OfflineStateTable({super.tableRelation}) : super(tableName: 'offline_state') {
    updateTable = OfflineStateUpdateTable(this);
    player = _isd.ColumnString(
      'player',
      this,
    );
    base = _isd.ColumnSerializable<Map<String, String>>(
      'base',
      this,
    );
  }

  late final OfflineStateUpdateTable updateTable;

  /// Who the data belongs to, or null if this device never reached the server.
  late final _isd.ColumnString player;

  /// A fingerprint of every row, by its table and key.
  late final _isd.ColumnSerializable<Map<String, String>> base;

  @override
  List<_isd.Column> get columns => [
    id,
    player,
    base,
  ];
}

class OfflineStateInclude extends _isd.IncludeObject {
  OfflineStateInclude._();

  @override
  Map<String, _isd.Include?> get includes => {};

  @override
  _isd.Table<int?> get table => OfflineState.t;
}

class OfflineStateIncludeList extends _isd.IncludeList {
  OfflineStateIncludeList._({
    _isd.WhereExpressionBuilder<OfflineStateTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(OfflineState.t);
  }

  @override
  Map<String, _isd.Include?> get includes => include?.includes ?? {};

  @override
  _isd.Table<int?> get table => OfflineState.t;
}

class OfflineStateRepository {
  const OfflineStateRepository._();

  /// Returns a list of [OfflineState]s matching the given query parameters.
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
  Future<List<OfflineState>> find(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<OfflineStateTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<OfflineStateTable>? orderBy,
    _isd.OrderByListBuilder<OfflineStateTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<OfflineState>(
      where: where?.call(OfflineState.t),
      orderBy: orderBy?.call(OfflineState.t),
      orderByList: orderByList?.call(OfflineState.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [OfflineState]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `OfflineState.t`.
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
  _ida.Stream<List<OfflineState>> watch(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<OfflineStateTable>? where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<OfflineStateTable>? orderBy,
    _isd.OrderByListBuilder<OfflineStateTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_isd.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<OfflineState>(
      where: where?.call(OfflineState.t),
      orderBy: orderBy?.call(OfflineState.t),
      orderByList: orderByList?.call(OfflineState.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [OfflineState] matching the given query parameters.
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
  Future<OfflineState?> findFirstRow(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<OfflineStateTable>? where,
    int? offset,
    _isd.OrderByBuilder<OfflineStateTable>? orderBy,
    _isd.OrderByListBuilder<OfflineStateTable>? orderByList,
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<OfflineState>(
      where: where?.call(OfflineState.t),
      orderBy: orderBy?.call(OfflineState.t),
      orderByList: orderByList?.call(OfflineState.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [OfflineState] by its [id] or null if no such row exists.
  Future<OfflineState?> findById(
    _isd.DatabaseSession session,
    int id, {
    _isd.Transaction? transaction,
    _isd.LockMode? lockMode,
    _isd.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<OfflineState>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [OfflineState]s in the list and returns the inserted rows.
  ///
  /// The returned [OfflineState]s will have their `id` fields set.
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
  Future<List<OfflineState>> insert(
    _isd.DatabaseSession session,
    List<OfflineState> rows, {
    _isd.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<OfflineState>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [OfflineState] and returns the inserted row.
  ///
  /// The returned [OfflineState] will have its `id` field set.
  Future<OfflineState> insertRow(
    _isd.DatabaseSession session,
    OfflineState row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.insertRow<OfflineState>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [OfflineState]s in the list and returns the resulting rows.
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
  /// The returned [OfflineState]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OfflineState>> upsert(
    _isd.DatabaseSession session,
    List<OfflineState> rows, {
    required _isd.ColumnSelections<OfflineStateTable> conflictColumns,
    _isd.ColumnSelections<OfflineStateTable>? updateColumns,
    _isd.WhereExpressionBuilder<OfflineStateTable>? updateWhere,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<OfflineState>(
      rows,
      conflictColumns: conflictColumns(OfflineState.t),
      updateColumns: updateColumns?.call(OfflineState.t),
      updateWhere: updateWhere?.call(OfflineState.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [OfflineState] and returns the resulting row.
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
  /// The returned [OfflineState] will have its `id` field set.
  Future<OfflineState?> upsertRow(
    _isd.DatabaseSession session,
    OfflineState row, {
    required _isd.ColumnSelections<OfflineStateTable> conflictColumns,
    _isd.ColumnSelections<OfflineStateTable>? updateColumns,
    _isd.WhereExpressionBuilder<OfflineStateTable>? updateWhere,
    _isd.Transaction? transaction,
  }) async {
    return session.db.upsertRow<OfflineState>(
      row,
      conflictColumns: conflictColumns(OfflineState.t),
      updateColumns: updateColumns?.call(OfflineState.t),
      updateWhere: updateWhere?.call(OfflineState.t),
      transaction: transaction,
    );
  }

  /// Updates all [OfflineState]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OfflineState>> update(
    _isd.DatabaseSession session,
    List<OfflineState> rows, {
    _isd.ColumnSelections<OfflineStateTable>? columns,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<OfflineState>(
      rows,
      columns: columns?.call(OfflineState.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [OfflineState]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<OfflineState> updateRow(
    _isd.DatabaseSession session,
    OfflineState row, {
    _isd.ColumnSelections<OfflineStateTable>? columns,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateRow<OfflineState>(
      row,
      columns: columns?.call(OfflineState.t),
      transaction: transaction,
    );
  }

  /// Updates a single [OfflineState] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<OfflineState?> updateById(
    _isd.DatabaseSession session,
    int id, {
    required _isd.ColumnValueListBuilder<OfflineStateUpdateTable> columnValues,
    _isd.Transaction? transaction,
  }) async {
    return session.db.updateById<OfflineState>(
      id,
      columnValues: columnValues(OfflineState.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [OfflineState]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OfflineState>> updateWhere(
    _isd.DatabaseSession session, {
    required _isd.ColumnValueListBuilder<OfflineStateUpdateTable> columnValues,
    required _isd.WhereExpressionBuilder<OfflineStateTable> where,
    int? limit,
    int? offset,
    _isd.OrderByBuilder<OfflineStateTable>? orderBy,
    _isd.OrderByListBuilder<OfflineStateTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<OfflineState>(
      columnValues: columnValues(OfflineState.t.updateTable),
      where: where(OfflineState.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OfflineState.t),
      orderByList: orderByList?.call(OfflineState.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [OfflineState]s in the list and returns the deleted rows.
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
  Future<List<OfflineState>> delete(
    _isd.DatabaseSession session,
    List<OfflineState> rows, {
    _isd.OrderByBuilder<OfflineStateTable>? orderBy,
    _isd.OrderByListBuilder<OfflineStateTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<OfflineState>(
      rows,
      orderBy: orderBy?.call(OfflineState.t),
      orderByList: orderByList?.call(OfflineState.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [OfflineState].
  Future<OfflineState> deleteRow(
    _isd.DatabaseSession session,
    OfflineState row, {
    _isd.Transaction? transaction,
  }) async {
    return session.db.deleteRow<OfflineState>(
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
  Future<List<OfflineState>> deleteWhere(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<OfflineStateTable> where,
    _isd.OrderByBuilder<OfflineStateTable>? orderBy,
    _isd.OrderByListBuilder<OfflineStateTable>? orderByList,
    _isd.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<OfflineState>(
      where: where(OfflineState.t),
      orderBy: orderBy?.call(OfflineState.t),
      orderByList: orderByList?.call(OfflineState.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _isd.DatabaseSession session, {
    _isd.WhereExpressionBuilder<OfflineStateTable>? where,
    int? limit,
    _isd.Transaction? transaction,
  }) async {
    return session.db.count<OfflineState>(
      where: where?.call(OfflineState.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [OfflineState] rows matching the [where] expression.
  Future<void> lockRows(
    _isd.DatabaseSession session, {
    required _isd.WhereExpressionBuilder<OfflineStateTable> where,
    required _isd.LockMode lockMode,
    required _isd.Transaction transaction,
    _isd.LockBehavior lockBehavior = _isd.LockBehavior.wait,
  }) async {
    return session.db.lockRows<OfflineState>(
      where: where(OfflineState.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
