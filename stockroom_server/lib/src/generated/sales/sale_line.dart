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

abstract class SaleLine
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  SaleLine._({
    this.id,
    required this.workspaceId,
    required this.saleId,
    required this.productId,
    required this.skuSnapshot,
    required this.productNameSnapshot,
    required this.quantity,
    required this.unitPriceMinor,
    required this.lineTotalMinor,
  });

  factory SaleLine({
    int? id,
    required int workspaceId,
    required int saleId,
    required int productId,
    required String skuSnapshot,
    required String productNameSnapshot,
    required int quantity,
    required int unitPriceMinor,
    required int lineTotalMinor,
  }) = _SaleLineImpl;

  factory SaleLine.fromJson(Map<String, dynamic> jsonSerialization) {
    return SaleLine(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      saleId: jsonSerialization['saleId'] as int,
      productId: jsonSerialization['productId'] as int,
      skuSnapshot: jsonSerialization['skuSnapshot'] as String,
      productNameSnapshot: jsonSerialization['productNameSnapshot'] as String,
      quantity: jsonSerialization['quantity'] as int,
      unitPriceMinor: jsonSerialization['unitPriceMinor'] as int,
      lineTotalMinor: jsonSerialization['lineTotalMinor'] as int,
    );
  }

  static final t = SaleLineTable();

  static const db = SaleLineRepository._();

  @override
  int? id;

  int workspaceId;

  int saleId;

  int productId;

  String skuSnapshot;

  String productNameSnapshot;

  int quantity;

  int unitPriceMinor;

  int lineTotalMinor;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [SaleLine]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SaleLine copyWith({
    int? id,
    int? workspaceId,
    int? saleId,
    int? productId,
    String? skuSnapshot,
    String? productNameSnapshot,
    int? quantity,
    int? unitPriceMinor,
    int? lineTotalMinor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SaleLine',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'saleId': saleId,
      'productId': productId,
      'skuSnapshot': skuSnapshot,
      'productNameSnapshot': productNameSnapshot,
      'quantity': quantity,
      'unitPriceMinor': unitPriceMinor,
      'lineTotalMinor': lineTotalMinor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static SaleLineInclude include() {
    return SaleLineInclude._();
  }

  static SaleLineIncludeList includeList({
    _is.WhereExpressionBuilder<SaleLineTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaleLineTable>? orderBy,
    _is.OrderByListBuilder<SaleLineTable>? orderByList,
    SaleLineInclude? include,
  }) {
    return SaleLineIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SaleLine.t),
      orderByList: orderByList?.call(SaleLine.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SaleLineImpl extends SaleLine {
  _SaleLineImpl({
    int? id,
    required int workspaceId,
    required int saleId,
    required int productId,
    required String skuSnapshot,
    required String productNameSnapshot,
    required int quantity,
    required int unitPriceMinor,
    required int lineTotalMinor,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         saleId: saleId,
         productId: productId,
         skuSnapshot: skuSnapshot,
         productNameSnapshot: productNameSnapshot,
         quantity: quantity,
         unitPriceMinor: unitPriceMinor,
         lineTotalMinor: lineTotalMinor,
       );

  /// Returns a shallow copy of this [SaleLine]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SaleLine copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? saleId,
    int? productId,
    String? skuSnapshot,
    String? productNameSnapshot,
    int? quantity,
    int? unitPriceMinor,
    int? lineTotalMinor,
  }) {
    return SaleLine(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      saleId: saleId ?? this.saleId,
      productId: productId ?? this.productId,
      skuSnapshot: skuSnapshot ?? this.skuSnapshot,
      productNameSnapshot: productNameSnapshot ?? this.productNameSnapshot,
      quantity: quantity ?? this.quantity,
      unitPriceMinor: unitPriceMinor ?? this.unitPriceMinor,
      lineTotalMinor: lineTotalMinor ?? this.lineTotalMinor,
    );
  }
}

class SaleLineUpdateTable extends _is.UpdateTable<SaleLineTable> {
  SaleLineUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<int, int> saleId(int value) => _is.ColumnValue(
    table.saleId,
    value,
  );

  _is.ColumnValue<int, int> productId(int value) => _is.ColumnValue(
    table.productId,
    value,
  );

  _is.ColumnValue<String, String> skuSnapshot(String value) => _is.ColumnValue(
    table.skuSnapshot,
    value,
  );

  _is.ColumnValue<String, String> productNameSnapshot(String value) =>
      _is.ColumnValue(
        table.productNameSnapshot,
        value,
      );

  _is.ColumnValue<int, int> quantity(int value) => _is.ColumnValue(
    table.quantity,
    value,
  );

  _is.ColumnValue<int, int> unitPriceMinor(int value) => _is.ColumnValue(
    table.unitPriceMinor,
    value,
  );

  _is.ColumnValue<int, int> lineTotalMinor(int value) => _is.ColumnValue(
    table.lineTotalMinor,
    value,
  );
}

class SaleLineTable extends _is.Table<int?> {
  SaleLineTable({super.tableRelation}) : super(tableName: 'sale_line') {
    updateTable = SaleLineUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
    );
    saleId = _is.ColumnInt(
      'saleId',
      this,
    );
    productId = _is.ColumnInt(
      'productId',
      this,
    );
    skuSnapshot = _is.ColumnString(
      'skuSnapshot',
      this,
    );
    productNameSnapshot = _is.ColumnString(
      'productNameSnapshot',
      this,
    );
    quantity = _is.ColumnInt(
      'quantity',
      this,
    );
    unitPriceMinor = _is.ColumnInt(
      'unitPriceMinor',
      this,
    );
    lineTotalMinor = _is.ColumnInt(
      'lineTotalMinor',
      this,
    );
  }

  late final SaleLineUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnInt saleId;

  late final _is.ColumnInt productId;

  late final _is.ColumnString skuSnapshot;

  late final _is.ColumnString productNameSnapshot;

  late final _is.ColumnInt quantity;

  late final _is.ColumnInt unitPriceMinor;

  late final _is.ColumnInt lineTotalMinor;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    saleId,
    productId,
    skuSnapshot,
    productNameSnapshot,
    quantity,
    unitPriceMinor,
    lineTotalMinor,
  ];
}

class SaleLineInclude extends _is.IncludeObject {
  SaleLineInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => SaleLine.t;
}

class SaleLineIncludeList extends _is.IncludeList {
  SaleLineIncludeList._({
    _is.WhereExpressionBuilder<SaleLineTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SaleLine.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => SaleLine.t;
}

class SaleLineRepository {
  const SaleLineRepository._();

  /// Returns a list of [SaleLine]s matching the given query parameters.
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
  Future<List<SaleLine>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaleLineTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaleLineTable>? orderBy,
    _is.OrderByListBuilder<SaleLineTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SaleLine>(
      where: where?.call(SaleLine.t),
      orderBy: orderBy?.call(SaleLine.t),
      orderByList: orderByList?.call(SaleLine.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SaleLine]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SaleLine.t`.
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
  _ida.Stream<List<SaleLine>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaleLineTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaleLineTable>? orderBy,
    _is.OrderByListBuilder<SaleLineTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SaleLine>(
      where: where?.call(SaleLine.t),
      orderBy: orderBy?.call(SaleLine.t),
      orderByList: orderByList?.call(SaleLine.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SaleLine] matching the given query parameters.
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
  Future<SaleLine?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaleLineTable>? where,
    int? offset,
    _is.OrderByBuilder<SaleLineTable>? orderBy,
    _is.OrderByListBuilder<SaleLineTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SaleLine>(
      where: where?.call(SaleLine.t),
      orderBy: orderBy?.call(SaleLine.t),
      orderByList: orderByList?.call(SaleLine.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SaleLine] by its [id] or null if no such row exists.
  Future<SaleLine?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SaleLine>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SaleLine]s in the list and returns the inserted rows.
  ///
  /// The returned [SaleLine]s will have their `id` fields set.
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
  Future<List<SaleLine>> insert(
    _is.DatabaseSession session,
    List<SaleLine> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SaleLine>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SaleLine] and returns the inserted row.
  ///
  /// The returned [SaleLine] will have its `id` field set.
  Future<SaleLine> insertRow(
    _is.DatabaseSession session,
    SaleLine row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SaleLine>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SaleLine]s in the list and returns the resulting rows.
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
  /// The returned [SaleLine]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SaleLine>> upsert(
    _is.DatabaseSession session,
    List<SaleLine> rows, {
    required _is.ColumnSelections<SaleLineTable> conflictColumns,
    _is.ColumnSelections<SaleLineTable>? updateColumns,
    _is.WhereExpressionBuilder<SaleLineTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SaleLine>(
      rows,
      conflictColumns: conflictColumns(SaleLine.t),
      updateColumns: updateColumns?.call(SaleLine.t),
      updateWhere: updateWhere?.call(SaleLine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SaleLine] and returns the resulting row.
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
  /// The returned [SaleLine] will have its `id` field set.
  Future<SaleLine?> upsertRow(
    _is.DatabaseSession session,
    SaleLine row, {
    required _is.ColumnSelections<SaleLineTable> conflictColumns,
    _is.ColumnSelections<SaleLineTable>? updateColumns,
    _is.WhereExpressionBuilder<SaleLineTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SaleLine>(
      row,
      conflictColumns: conflictColumns(SaleLine.t),
      updateColumns: updateColumns?.call(SaleLine.t),
      updateWhere: updateWhere?.call(SaleLine.t),
      transaction: transaction,
    );
  }

  /// Updates all [SaleLine]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SaleLine>> update(
    _is.DatabaseSession session,
    List<SaleLine> rows, {
    _is.ColumnSelections<SaleLineTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SaleLine>(
      rows,
      columns: columns?.call(SaleLine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SaleLine]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SaleLine> updateRow(
    _is.DatabaseSession session,
    SaleLine row, {
    _is.ColumnSelections<SaleLineTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SaleLine>(
      row,
      columns: columns?.call(SaleLine.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SaleLine] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SaleLine?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SaleLineUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SaleLine>(
      id,
      columnValues: columnValues(SaleLine.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SaleLine]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SaleLine>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SaleLineUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SaleLineTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaleLineTable>? orderBy,
    _is.OrderByListBuilder<SaleLineTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SaleLine>(
      columnValues: columnValues(SaleLine.t.updateTable),
      where: where(SaleLine.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SaleLine.t),
      orderByList: orderByList?.call(SaleLine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SaleLine]s in the list and returns the deleted rows.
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
  Future<List<SaleLine>> delete(
    _is.DatabaseSession session,
    List<SaleLine> rows, {
    _is.OrderByBuilder<SaleLineTable>? orderBy,
    _is.OrderByListBuilder<SaleLineTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SaleLine>(
      rows,
      orderBy: orderBy?.call(SaleLine.t),
      orderByList: orderByList?.call(SaleLine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SaleLine].
  Future<SaleLine> deleteRow(
    _is.DatabaseSession session,
    SaleLine row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SaleLine>(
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
  Future<List<SaleLine>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SaleLineTable> where,
    _is.OrderByBuilder<SaleLineTable>? orderBy,
    _is.OrderByListBuilder<SaleLineTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SaleLine>(
      where: where(SaleLine.t),
      orderBy: orderBy?.call(SaleLine.t),
      orderByList: orderByList?.call(SaleLine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaleLineTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SaleLine>(
      where: where?.call(SaleLine.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SaleLine] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SaleLineTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SaleLine>(
      where: where(SaleLine.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
