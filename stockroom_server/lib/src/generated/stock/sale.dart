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

abstract class Sale implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Sale._({
    this.id,
    required this.workspaceId,
    required this.requestId,
    required this.requestFingerprint,
    required this.createdByMembershipId,
    required this.soldAt,
    required this.currencyCode,
    required this.totalMinor,
    required this.lineCount,
  });

  factory Sale({
    int? id,
    required int workspaceId,
    required _is.UuidValue requestId,
    required String requestFingerprint,
    required int createdByMembershipId,
    required DateTime soldAt,
    required String currencyCode,
    required int totalMinor,
    required int lineCount,
  }) = _SaleImpl;

  factory Sale.fromJson(Map<String, dynamic> jsonSerialization) {
    return Sale(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      requestId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['requestId'],
      ),
      requestFingerprint: jsonSerialization['requestFingerprint'] as String,
      createdByMembershipId: jsonSerialization['createdByMembershipId'] as int,
      soldAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['soldAt']),
      currencyCode: jsonSerialization['currencyCode'] as String,
      totalMinor: jsonSerialization['totalMinor'] as int,
      lineCount: jsonSerialization['lineCount'] as int,
    );
  }

  static final t = SaleTable();

  static const db = SaleRepository._();

  @override
  int? id;

  int workspaceId;

  _is.UuidValue requestId;

  String requestFingerprint;

  int createdByMembershipId;

  DateTime soldAt;

  String currencyCode;

  int totalMinor;

  int lineCount;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Sale]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Sale copyWith({
    int? id,
    int? workspaceId,
    _is.UuidValue? requestId,
    String? requestFingerprint,
    int? createdByMembershipId,
    DateTime? soldAt,
    String? currencyCode,
    int? totalMinor,
    int? lineCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Sale',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'requestId': requestId.toJson(),
      'requestFingerprint': requestFingerprint,
      'createdByMembershipId': createdByMembershipId,
      'soldAt': soldAt.toJson(),
      'currencyCode': currencyCode,
      'totalMinor': totalMinor,
      'lineCount': lineCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static SaleInclude include() {
    return SaleInclude._();
  }

  static SaleIncludeList includeList({
    _is.WhereExpressionBuilder<SaleTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaleTable>? orderBy,
    _is.OrderByListBuilder<SaleTable>? orderByList,
    SaleInclude? include,
  }) {
    return SaleIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Sale.t),
      orderByList: orderByList?.call(Sale.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SaleImpl extends Sale {
  _SaleImpl({
    int? id,
    required int workspaceId,
    required _is.UuidValue requestId,
    required String requestFingerprint,
    required int createdByMembershipId,
    required DateTime soldAt,
    required String currencyCode,
    required int totalMinor,
    required int lineCount,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         requestId: requestId,
         requestFingerprint: requestFingerprint,
         createdByMembershipId: createdByMembershipId,
         soldAt: soldAt,
         currencyCode: currencyCode,
         totalMinor: totalMinor,
         lineCount: lineCount,
       );

  /// Returns a shallow copy of this [Sale]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Sale copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    _is.UuidValue? requestId,
    String? requestFingerprint,
    int? createdByMembershipId,
    DateTime? soldAt,
    String? currencyCode,
    int? totalMinor,
    int? lineCount,
  }) {
    return Sale(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      requestId: requestId ?? this.requestId,
      requestFingerprint: requestFingerprint ?? this.requestFingerprint,
      createdByMembershipId:
          createdByMembershipId ?? this.createdByMembershipId,
      soldAt: soldAt ?? this.soldAt,
      currencyCode: currencyCode ?? this.currencyCode,
      totalMinor: totalMinor ?? this.totalMinor,
      lineCount: lineCount ?? this.lineCount,
    );
  }
}

class SaleUpdateTable extends _is.UpdateTable<SaleTable> {
  SaleUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> requestId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.requestId,
    value,
  );

  _is.ColumnValue<String, String> requestFingerprint(String value) =>
      _is.ColumnValue(
        table.requestFingerprint,
        value,
      );

  _is.ColumnValue<int, int> createdByMembershipId(int value) => _is.ColumnValue(
    table.createdByMembershipId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> soldAt(DateTime value) => _is.ColumnValue(
    table.soldAt,
    value,
  );

  _is.ColumnValue<String, String> currencyCode(String value) => _is.ColumnValue(
    table.currencyCode,
    value,
  );

  _is.ColumnValue<int, int> totalMinor(int value) => _is.ColumnValue(
    table.totalMinor,
    value,
  );

  _is.ColumnValue<int, int> lineCount(int value) => _is.ColumnValue(
    table.lineCount,
    value,
  );
}

class SaleTable extends _is.Table<int?> {
  SaleTable({super.tableRelation}) : super(tableName: 'sale') {
    updateTable = SaleUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
    );
    requestId = _is.ColumnUuid(
      'requestId',
      this,
    );
    requestFingerprint = _is.ColumnString(
      'requestFingerprint',
      this,
    );
    createdByMembershipId = _is.ColumnInt(
      'createdByMembershipId',
      this,
    );
    soldAt = _is.ColumnDateTime(
      'soldAt',
      this,
    );
    currencyCode = _is.ColumnString(
      'currencyCode',
      this,
    );
    totalMinor = _is.ColumnInt(
      'totalMinor',
      this,
    );
    lineCount = _is.ColumnInt(
      'lineCount',
      this,
    );
  }

  late final SaleUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnUuid requestId;

  late final _is.ColumnString requestFingerprint;

  late final _is.ColumnInt createdByMembershipId;

  late final _is.ColumnDateTime soldAt;

  late final _is.ColumnString currencyCode;

  late final _is.ColumnInt totalMinor;

  late final _is.ColumnInt lineCount;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    requestId,
    requestFingerprint,
    createdByMembershipId,
    soldAt,
    currencyCode,
    totalMinor,
    lineCount,
  ];
}

class SaleInclude extends _is.IncludeObject {
  SaleInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Sale.t;
}

class SaleIncludeList extends _is.IncludeList {
  SaleIncludeList._({
    _is.WhereExpressionBuilder<SaleTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Sale.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Sale.t;
}

class SaleRepository {
  const SaleRepository._();

  /// Returns a list of [Sale]s matching the given query parameters.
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
  Future<List<Sale>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaleTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaleTable>? orderBy,
    _is.OrderByListBuilder<SaleTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Sale>(
      where: where?.call(Sale.t),
      orderBy: orderBy?.call(Sale.t),
      orderByList: orderByList?.call(Sale.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Sale]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Sale.t`.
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
  _ida.Stream<List<Sale>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaleTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaleTable>? orderBy,
    _is.OrderByListBuilder<SaleTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Sale>(
      where: where?.call(Sale.t),
      orderBy: orderBy?.call(Sale.t),
      orderByList: orderByList?.call(Sale.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Sale] matching the given query parameters.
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
  Future<Sale?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaleTable>? where,
    int? offset,
    _is.OrderByBuilder<SaleTable>? orderBy,
    _is.OrderByListBuilder<SaleTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Sale>(
      where: where?.call(Sale.t),
      orderBy: orderBy?.call(Sale.t),
      orderByList: orderByList?.call(Sale.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Sale] by its [id] or null if no such row exists.
  Future<Sale?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Sale>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Sale]s in the list and returns the inserted rows.
  ///
  /// The returned [Sale]s will have their `id` fields set.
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
  Future<List<Sale>> insert(
    _is.DatabaseSession session,
    List<Sale> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Sale>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Sale] and returns the inserted row.
  ///
  /// The returned [Sale] will have its `id` field set.
  Future<Sale> insertRow(
    _is.DatabaseSession session,
    Sale row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Sale>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Sale]s in the list and returns the resulting rows.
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
  /// The returned [Sale]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Sale>> upsert(
    _is.DatabaseSession session,
    List<Sale> rows, {
    required _is.ColumnSelections<SaleTable> conflictColumns,
    _is.ColumnSelections<SaleTable>? updateColumns,
    _is.WhereExpressionBuilder<SaleTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Sale>(
      rows,
      conflictColumns: conflictColumns(Sale.t),
      updateColumns: updateColumns?.call(Sale.t),
      updateWhere: updateWhere?.call(Sale.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Sale] and returns the resulting row.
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
  /// The returned [Sale] will have its `id` field set.
  Future<Sale?> upsertRow(
    _is.DatabaseSession session,
    Sale row, {
    required _is.ColumnSelections<SaleTable> conflictColumns,
    _is.ColumnSelections<SaleTable>? updateColumns,
    _is.WhereExpressionBuilder<SaleTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Sale>(
      row,
      conflictColumns: conflictColumns(Sale.t),
      updateColumns: updateColumns?.call(Sale.t),
      updateWhere: updateWhere?.call(Sale.t),
      transaction: transaction,
    );
  }

  /// Updates all [Sale]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Sale>> update(
    _is.DatabaseSession session,
    List<Sale> rows, {
    _is.ColumnSelections<SaleTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Sale>(
      rows,
      columns: columns?.call(Sale.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Sale]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Sale> updateRow(
    _is.DatabaseSession session,
    Sale row, {
    _is.ColumnSelections<SaleTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Sale>(
      row,
      columns: columns?.call(Sale.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Sale] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Sale?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SaleUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Sale>(
      id,
      columnValues: columnValues(Sale.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Sale]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Sale>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SaleUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SaleTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaleTable>? orderBy,
    _is.OrderByListBuilder<SaleTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Sale>(
      columnValues: columnValues(Sale.t.updateTable),
      where: where(Sale.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Sale.t),
      orderByList: orderByList?.call(Sale.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Sale]s in the list and returns the deleted rows.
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
  Future<List<Sale>> delete(
    _is.DatabaseSession session,
    List<Sale> rows, {
    _is.OrderByBuilder<SaleTable>? orderBy,
    _is.OrderByListBuilder<SaleTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Sale>(
      rows,
      orderBy: orderBy?.call(Sale.t),
      orderByList: orderByList?.call(Sale.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Sale].
  Future<Sale> deleteRow(
    _is.DatabaseSession session,
    Sale row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Sale>(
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
  Future<List<Sale>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SaleTable> where,
    _is.OrderByBuilder<SaleTable>? orderBy,
    _is.OrderByListBuilder<SaleTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Sale>(
      where: where(Sale.t),
      orderBy: orderBy?.call(Sale.t),
      orderByList: orderByList?.call(Sale.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaleTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Sale>(
      where: where?.call(Sale.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Sale] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SaleTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Sale>(
      where: where(Sale.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
