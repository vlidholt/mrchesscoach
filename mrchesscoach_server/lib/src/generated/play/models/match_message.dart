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

/// Something said in a game: a reaction, or text between friends.
abstract class MatchMessage
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  MatchMessage._({
    this.id,
    required this.matchId,
    this.senderId,
    this.reaction,
    this.text,
    this.mine,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory MatchMessage({
    int? id,
    required int matchId,
    _is.UuidValue? senderId,
    String? reaction,
    String? text,
    bool? mine,
    DateTime? createdAt,
  }) = _MatchMessageImpl;

  factory MatchMessage.fromJson(Map<String, dynamic> jsonSerialization) {
    return MatchMessage(
      id: jsonSerialization['id'] as int?,
      matchId: jsonSerialization['matchId'] as int,
      senderId: jsonSerialization['senderId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['senderId']),
      reaction: jsonSerialization['reaction'] as String?,
      text: jsonSerialization['text'] as String?,
      mine: jsonSerialization['mine'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['mine']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = MatchMessageTable();

  static const db = MatchMessageRepository._();

  @override
  int? id;

  int matchId;

  _is.UuidValue? senderId;

  /// The key of a reaction, or null for text.
  String? reaction;

  String? text;

  /// Whether the player who asks wrote it. Filled in by the server.
  bool? mine;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [MatchMessage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MatchMessage copyWith({
    int? id,
    int? matchId,
    _is.UuidValue? senderId = const _is.$UndefinedUuidValue(),
    String? reaction,
    String? text,
    bool? mine,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MatchMessage',
      if (id != null) 'id': id,
      'matchId': matchId,
      if (senderId != null) 'senderId': senderId?.toJson(),
      if (reaction != null) 'reaction': reaction,
      if (text != null) 'text': text,
      if (mine != null) 'mine': mine,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MatchMessage',
      if (id != null) 'id': id,
      'matchId': matchId,
      if (reaction != null) 'reaction': reaction,
      if (text != null) 'text': text,
      if (mine != null) 'mine': mine,
      'createdAt': createdAt.toJson(),
    };
  }

  static MatchMessageInclude include() {
    return MatchMessageInclude._();
  }

  static MatchMessageIncludeList includeList({
    _is.WhereExpressionBuilder<MatchMessageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MatchMessageTable>? orderBy,
    _is.OrderByListBuilder<MatchMessageTable>? orderByList,
    MatchMessageInclude? include,
  }) {
    return MatchMessageIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MatchMessage.t),
      orderByList: orderByList?.call(MatchMessage.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MatchMessageImpl extends MatchMessage {
  _MatchMessageImpl({
    int? id,
    required int matchId,
    _is.UuidValue? senderId,
    String? reaction,
    String? text,
    bool? mine,
    DateTime? createdAt,
  }) : super._(
         id: id,
         matchId: matchId,
         senderId: senderId,
         reaction: reaction,
         text: text,
         mine: mine,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [MatchMessage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MatchMessage copyWith({
    Object? id = _Undefined,
    int? matchId,
    _is.UuidValue? senderId = const _is.$UndefinedUuidValue(),
    Object? reaction = _Undefined,
    Object? text = _Undefined,
    Object? mine = _Undefined,
    DateTime? createdAt,
  }) {
    return MatchMessage(
      id: id is int? ? id : this.id,
      matchId: matchId ?? this.matchId,
      senderId: senderId is _is.UndefinedSentinel ? this.senderId : senderId,
      reaction: reaction is String? ? reaction : this.reaction,
      text: text is String? ? text : this.text,
      mine: mine is bool? ? mine : this.mine,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class MatchMessageUpdateTable extends _is.UpdateTable<MatchMessageTable> {
  MatchMessageUpdateTable(super.table);

  _is.ColumnValue<int, int> matchId(int value) => _is.ColumnValue(
    table.matchId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> senderId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.senderId,
    value,
  );

  _is.ColumnValue<String, String> reaction(String? value) => _is.ColumnValue(
    table.reaction,
    value,
  );

  _is.ColumnValue<String, String> text(String? value) => _is.ColumnValue(
    table.text,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class MatchMessageTable extends _is.Table<int?> {
  MatchMessageTable({super.tableRelation}) : super(tableName: 'match_message') {
    updateTable = MatchMessageUpdateTable(this);
    matchId = _is.ColumnInt(
      'matchId',
      this,
    );
    senderId = _is.ColumnUuid(
      'senderId',
      this,
    );
    reaction = _is.ColumnString(
      'reaction',
      this,
    );
    text = _is.ColumnString(
      'text',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final MatchMessageUpdateTable updateTable;

  late final _is.ColumnInt matchId;

  late final _is.ColumnUuid senderId;

  /// The key of a reaction, or null for text.
  late final _is.ColumnString reaction;

  late final _is.ColumnString text;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    matchId,
    senderId,
    reaction,
    text,
    createdAt,
  ];
}

class MatchMessageInclude extends _is.IncludeObject {
  MatchMessageInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => MatchMessage.t;
}

class MatchMessageIncludeList extends _is.IncludeList {
  MatchMessageIncludeList._({
    _is.WhereExpressionBuilder<MatchMessageTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MatchMessage.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => MatchMessage.t;
}

class MatchMessageRepository {
  const MatchMessageRepository._();

  /// Returns a list of [MatchMessage]s matching the given query parameters.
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
  Future<List<MatchMessage>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MatchMessageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MatchMessageTable>? orderBy,
    _is.OrderByListBuilder<MatchMessageTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MatchMessage>(
      where: where?.call(MatchMessage.t),
      orderBy: orderBy?.call(MatchMessage.t),
      orderByList: orderByList?.call(MatchMessage.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [MatchMessage]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `MatchMessage.t`.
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
  _ida.Stream<List<MatchMessage>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MatchMessageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MatchMessageTable>? orderBy,
    _is.OrderByListBuilder<MatchMessageTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<MatchMessage>(
      where: where?.call(MatchMessage.t),
      orderBy: orderBy?.call(MatchMessage.t),
      orderByList: orderByList?.call(MatchMessage.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [MatchMessage] matching the given query parameters.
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
  Future<MatchMessage?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MatchMessageTable>? where,
    int? offset,
    _is.OrderByBuilder<MatchMessageTable>? orderBy,
    _is.OrderByListBuilder<MatchMessageTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MatchMessage>(
      where: where?.call(MatchMessage.t),
      orderBy: orderBy?.call(MatchMessage.t),
      orderByList: orderByList?.call(MatchMessage.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MatchMessage] by its [id] or null if no such row exists.
  Future<MatchMessage?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MatchMessage>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MatchMessage]s in the list and returns the inserted rows.
  ///
  /// The returned [MatchMessage]s will have their `id` fields set.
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
  Future<List<MatchMessage>> insert(
    _is.DatabaseSession session,
    List<MatchMessage> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MatchMessage>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MatchMessage] and returns the inserted row.
  ///
  /// The returned [MatchMessage] will have its `id` field set.
  Future<MatchMessage> insertRow(
    _is.DatabaseSession session,
    MatchMessage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<MatchMessage>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [MatchMessage]s in the list and returns the resulting rows.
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
  /// The returned [MatchMessage]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MatchMessage>> upsert(
    _is.DatabaseSession session,
    List<MatchMessage> rows, {
    required _is.ColumnSelections<MatchMessageTable> conflictColumns,
    _is.ColumnSelections<MatchMessageTable>? updateColumns,
    _is.WhereExpressionBuilder<MatchMessageTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MatchMessage>(
      rows,
      conflictColumns: conflictColumns(MatchMessage.t),
      updateColumns: updateColumns?.call(MatchMessage.t),
      updateWhere: updateWhere?.call(MatchMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MatchMessage] and returns the resulting row.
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
  /// The returned [MatchMessage] will have its `id` field set.
  Future<MatchMessage?> upsertRow(
    _is.DatabaseSession session,
    MatchMessage row, {
    required _is.ColumnSelections<MatchMessageTable> conflictColumns,
    _is.ColumnSelections<MatchMessageTable>? updateColumns,
    _is.WhereExpressionBuilder<MatchMessageTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MatchMessage>(
      row,
      conflictColumns: conflictColumns(MatchMessage.t),
      updateColumns: updateColumns?.call(MatchMessage.t),
      updateWhere: updateWhere?.call(MatchMessage.t),
      transaction: transaction,
    );
  }

  /// Updates all [MatchMessage]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MatchMessage>> update(
    _is.DatabaseSession session,
    List<MatchMessage> rows, {
    _is.ColumnSelections<MatchMessageTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MatchMessage>(
      rows,
      columns: columns?.call(MatchMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MatchMessage]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MatchMessage> updateRow(
    _is.DatabaseSession session,
    MatchMessage row, {
    _is.ColumnSelections<MatchMessageTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<MatchMessage>(
      row,
      columns: columns?.call(MatchMessage.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MatchMessage] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MatchMessage?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<MatchMessageUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<MatchMessage>(
      id,
      columnValues: columnValues(MatchMessage.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MatchMessage]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MatchMessage>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<MatchMessageUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<MatchMessageTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MatchMessageTable>? orderBy,
    _is.OrderByListBuilder<MatchMessageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MatchMessage>(
      columnValues: columnValues(MatchMessage.t.updateTable),
      where: where(MatchMessage.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MatchMessage.t),
      orderByList: orderByList?.call(MatchMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MatchMessage]s in the list and returns the deleted rows.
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
  Future<List<MatchMessage>> delete(
    _is.DatabaseSession session,
    List<MatchMessage> rows, {
    _is.OrderByBuilder<MatchMessageTable>? orderBy,
    _is.OrderByListBuilder<MatchMessageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MatchMessage>(
      rows,
      orderBy: orderBy?.call(MatchMessage.t),
      orderByList: orderByList?.call(MatchMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MatchMessage].
  Future<MatchMessage> deleteRow(
    _is.DatabaseSession session,
    MatchMessage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MatchMessage>(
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
  Future<List<MatchMessage>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MatchMessageTable> where,
    _is.OrderByBuilder<MatchMessageTable>? orderBy,
    _is.OrderByListBuilder<MatchMessageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MatchMessage>(
      where: where(MatchMessage.t),
      orderBy: orderBy?.call(MatchMessage.t),
      orderByList: orderByList?.call(MatchMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MatchMessageTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<MatchMessage>(
      where: where?.call(MatchMessage.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MatchMessage] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MatchMessageTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MatchMessage>(
      where: where(MatchMessage.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
