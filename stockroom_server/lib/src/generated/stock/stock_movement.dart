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
import '../stock/movement_type.dart' as _i5r1t5hy;

abstract class StockMovement
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  StockMovement._({
    this.id,
    required this.workspaceId,
    required this.productId,
    required this.actorMembershipId,
    required this.type,
    required this.quantityDelta,
    required this.quantityBefore,
    required this.quantityAfter,
    this.reason,
    this.saleId,
    this.manualRequestId,
    this.requestFingerprint,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory StockMovement({
    int? id,
    required int workspaceId,
    required int productId,
    required int actorMembershipId,
    required _i5r1t5hy.MovementType type,
    required int quantityDelta,
    required int quantityBefore,
    required int quantityAfter,
    String? reason,
    int? saleId,
    _is.UuidValue? manualRequestId,
    String? requestFingerprint,
    DateTime? createdAt,
  }) = _StockMovementImpl;

  factory StockMovement.fromJson(Map<String, dynamic> jsonSerialization) {
    return StockMovement(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      productId: jsonSerialization['productId'] as int,
      actorMembershipId: jsonSerialization['actorMembershipId'] as int,
      type: _i5r1t5hy.MovementType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      quantityDelta: jsonSerialization['quantityDelta'] as int,
      quantityBefore: jsonSerialization['quantityBefore'] as int,
      quantityAfter: jsonSerialization['quantityAfter'] as int,
      reason: jsonSerialization['reason'] as String?,
      saleId: jsonSerialization['saleId'] as int?,
      manualRequestId: jsonSerialization['manualRequestId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['manualRequestId'],
            ),
      requestFingerprint: jsonSerialization['requestFingerprint'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = StockMovementTable();

  static const db = StockMovementRepository._();

  @override
  int? id;

  int workspaceId;

  int productId;

  int actorMembershipId;

  _i5r1t5hy.MovementType type;

  int quantityDelta;

  int quantityBefore;

  int quantityAfter;

  String? reason;

  int? saleId;

  _is.UuidValue? manualRequestId;

  String? requestFingerprint;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [StockMovement]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  StockMovement copyWith({
    int? id,
    int? workspaceId,
    int? productId,
    int? actorMembershipId,
    _i5r1t5hy.MovementType? type,
    int? quantityDelta,
    int? quantityBefore,
    int? quantityAfter,
    String? reason,
    int? saleId,
    _is.UuidValue? manualRequestId = const _is.$UndefinedUuidValue(),
    String? requestFingerprint,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StockMovement',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'productId': productId,
      'actorMembershipId': actorMembershipId,
      'type': type.toJson(),
      'quantityDelta': quantityDelta,
      'quantityBefore': quantityBefore,
      'quantityAfter': quantityAfter,
      if (reason != null) 'reason': reason,
      if (saleId != null) 'saleId': saleId,
      if (manualRequestId != null) 'manualRequestId': manualRequestId?.toJson(),
      if (requestFingerprint != null) 'requestFingerprint': requestFingerprint,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static StockMovementInclude include() {
    return StockMovementInclude._();
  }

  static StockMovementIncludeList includeList({
    _is.WhereExpressionBuilder<StockMovementTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StockMovementTable>? orderBy,
    _is.OrderByListBuilder<StockMovementTable>? orderByList,
    StockMovementInclude? include,
  }) {
    return StockMovementIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StockMovement.t),
      orderByList: orderByList?.call(StockMovement.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StockMovementImpl extends StockMovement {
  _StockMovementImpl({
    int? id,
    required int workspaceId,
    required int productId,
    required int actorMembershipId,
    required _i5r1t5hy.MovementType type,
    required int quantityDelta,
    required int quantityBefore,
    required int quantityAfter,
    String? reason,
    int? saleId,
    _is.UuidValue? manualRequestId,
    String? requestFingerprint,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         productId: productId,
         actorMembershipId: actorMembershipId,
         type: type,
         quantityDelta: quantityDelta,
         quantityBefore: quantityBefore,
         quantityAfter: quantityAfter,
         reason: reason,
         saleId: saleId,
         manualRequestId: manualRequestId,
         requestFingerprint: requestFingerprint,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [StockMovement]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  StockMovement copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? productId,
    int? actorMembershipId,
    _i5r1t5hy.MovementType? type,
    int? quantityDelta,
    int? quantityBefore,
    int? quantityAfter,
    Object? reason = _Undefined,
    Object? saleId = _Undefined,
    _is.UuidValue? manualRequestId = const _is.$UndefinedUuidValue(),
    Object? requestFingerprint = _Undefined,
    DateTime? createdAt,
  }) {
    return StockMovement(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      productId: productId ?? this.productId,
      actorMembershipId: actorMembershipId ?? this.actorMembershipId,
      type: type ?? this.type,
      quantityDelta: quantityDelta ?? this.quantityDelta,
      quantityBefore: quantityBefore ?? this.quantityBefore,
      quantityAfter: quantityAfter ?? this.quantityAfter,
      reason: reason is String? ? reason : this.reason,
      saleId: saleId is int? ? saleId : this.saleId,
      manualRequestId: manualRequestId is _is.UndefinedSentinel
          ? this.manualRequestId
          : manualRequestId,
      requestFingerprint: requestFingerprint is String?
          ? requestFingerprint
          : this.requestFingerprint,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class StockMovementUpdateTable extends _is.UpdateTable<StockMovementTable> {
  StockMovementUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<int, int> productId(int value) => _is.ColumnValue(
    table.productId,
    value,
  );

  _is.ColumnValue<int, int> actorMembershipId(int value) => _is.ColumnValue(
    table.actorMembershipId,
    value,
  );

  _is.ColumnValue<_i5r1t5hy.MovementType, _i5r1t5hy.MovementType> type(
    _i5r1t5hy.MovementType value,
  ) => _is.ColumnValue(
    table.type,
    value,
  );

  _is.ColumnValue<int, int> quantityDelta(int value) => _is.ColumnValue(
    table.quantityDelta,
    value,
  );

  _is.ColumnValue<int, int> quantityBefore(int value) => _is.ColumnValue(
    table.quantityBefore,
    value,
  );

  _is.ColumnValue<int, int> quantityAfter(int value) => _is.ColumnValue(
    table.quantityAfter,
    value,
  );

  _is.ColumnValue<String, String> reason(String? value) => _is.ColumnValue(
    table.reason,
    value,
  );

  _is.ColumnValue<int, int> saleId(int? value) => _is.ColumnValue(
    table.saleId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> manualRequestId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.manualRequestId,
    value,
  );

  _is.ColumnValue<String, String> requestFingerprint(String? value) =>
      _is.ColumnValue(
        table.requestFingerprint,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class StockMovementTable extends _is.Table<int?> {
  StockMovementTable({super.tableRelation})
    : super(tableName: 'stock_movement') {
    updateTable = StockMovementUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
    );
    productId = _is.ColumnInt(
      'productId',
      this,
    );
    actorMembershipId = _is.ColumnInt(
      'actorMembershipId',
      this,
    );
    type = _is.ColumnEnum(
      'type',
      this,
      _is.EnumSerialization.byName,
    );
    quantityDelta = _is.ColumnInt(
      'quantityDelta',
      this,
    );
    quantityBefore = _is.ColumnInt(
      'quantityBefore',
      this,
    );
    quantityAfter = _is.ColumnInt(
      'quantityAfter',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
    saleId = _is.ColumnInt(
      'saleId',
      this,
    );
    manualRequestId = _is.ColumnUuid(
      'manualRequestId',
      this,
    );
    requestFingerprint = _is.ColumnString(
      'requestFingerprint',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final StockMovementUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnInt productId;

  late final _is.ColumnInt actorMembershipId;

  late final _is.ColumnEnum<_i5r1t5hy.MovementType> type;

  late final _is.ColumnInt quantityDelta;

  late final _is.ColumnInt quantityBefore;

  late final _is.ColumnInt quantityAfter;

  late final _is.ColumnString reason;

  late final _is.ColumnInt saleId;

  late final _is.ColumnUuid manualRequestId;

  late final _is.ColumnString requestFingerprint;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    productId,
    actorMembershipId,
    type,
    quantityDelta,
    quantityBefore,
    quantityAfter,
    reason,
    saleId,
    manualRequestId,
    requestFingerprint,
    createdAt,
  ];
}

class StockMovementInclude extends _is.IncludeObject {
  StockMovementInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => StockMovement.t;
}

class StockMovementIncludeList extends _is.IncludeList {
  StockMovementIncludeList._({
    _is.WhereExpressionBuilder<StockMovementTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(StockMovement.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => StockMovement.t;
}

class StockMovementRepository {
  const StockMovementRepository._();

  /// Returns a list of [StockMovement]s matching the given query parameters.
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
  Future<List<StockMovement>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StockMovementTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StockMovementTable>? orderBy,
    _is.OrderByListBuilder<StockMovementTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<StockMovement>(
      where: where?.call(StockMovement.t),
      orderBy: orderBy?.call(StockMovement.t),
      orderByList: orderByList?.call(StockMovement.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [StockMovement]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `StockMovement.t`.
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
  _ida.Stream<List<StockMovement>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StockMovementTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StockMovementTable>? orderBy,
    _is.OrderByListBuilder<StockMovementTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<StockMovement>(
      where: where?.call(StockMovement.t),
      orderBy: orderBy?.call(StockMovement.t),
      orderByList: orderByList?.call(StockMovement.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [StockMovement] matching the given query parameters.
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
  Future<StockMovement?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StockMovementTable>? where,
    int? offset,
    _is.OrderByBuilder<StockMovementTable>? orderBy,
    _is.OrderByListBuilder<StockMovementTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<StockMovement>(
      where: where?.call(StockMovement.t),
      orderBy: orderBy?.call(StockMovement.t),
      orderByList: orderByList?.call(StockMovement.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [StockMovement] by its [id] or null if no such row exists.
  Future<StockMovement?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<StockMovement>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [StockMovement]s in the list and returns the inserted rows.
  ///
  /// The returned [StockMovement]s will have their `id` fields set.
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
  Future<List<StockMovement>> insert(
    _is.DatabaseSession session,
    List<StockMovement> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<StockMovement>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [StockMovement] and returns the inserted row.
  ///
  /// The returned [StockMovement] will have its `id` field set.
  Future<StockMovement> insertRow(
    _is.DatabaseSession session,
    StockMovement row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<StockMovement>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [StockMovement]s in the list and returns the resulting rows.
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
  /// The returned [StockMovement]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StockMovement>> upsert(
    _is.DatabaseSession session,
    List<StockMovement> rows, {
    required _is.ColumnSelections<StockMovementTable> conflictColumns,
    _is.ColumnSelections<StockMovementTable>? updateColumns,
    _is.WhereExpressionBuilder<StockMovementTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<StockMovement>(
      rows,
      conflictColumns: conflictColumns(StockMovement.t),
      updateColumns: updateColumns?.call(StockMovement.t),
      updateWhere: updateWhere?.call(StockMovement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [StockMovement] and returns the resulting row.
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
  /// The returned [StockMovement] will have its `id` field set.
  Future<StockMovement?> upsertRow(
    _is.DatabaseSession session,
    StockMovement row, {
    required _is.ColumnSelections<StockMovementTable> conflictColumns,
    _is.ColumnSelections<StockMovementTable>? updateColumns,
    _is.WhereExpressionBuilder<StockMovementTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<StockMovement>(
      row,
      conflictColumns: conflictColumns(StockMovement.t),
      updateColumns: updateColumns?.call(StockMovement.t),
      updateWhere: updateWhere?.call(StockMovement.t),
      transaction: transaction,
    );
  }

  /// Updates all [StockMovement]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StockMovement>> update(
    _is.DatabaseSession session,
    List<StockMovement> rows, {
    _is.ColumnSelections<StockMovementTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<StockMovement>(
      rows,
      columns: columns?.call(StockMovement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [StockMovement]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<StockMovement> updateRow(
    _is.DatabaseSession session,
    StockMovement row, {
    _is.ColumnSelections<StockMovementTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<StockMovement>(
      row,
      columns: columns?.call(StockMovement.t),
      transaction: transaction,
    );
  }

  /// Updates a single [StockMovement] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<StockMovement?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<StockMovementUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<StockMovement>(
      id,
      columnValues: columnValues(StockMovement.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [StockMovement]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StockMovement>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<StockMovementUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<StockMovementTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StockMovementTable>? orderBy,
    _is.OrderByListBuilder<StockMovementTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<StockMovement>(
      columnValues: columnValues(StockMovement.t.updateTable),
      where: where(StockMovement.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StockMovement.t),
      orderByList: orderByList?.call(StockMovement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [StockMovement]s in the list and returns the deleted rows.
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
  Future<List<StockMovement>> delete(
    _is.DatabaseSession session,
    List<StockMovement> rows, {
    _is.OrderByBuilder<StockMovementTable>? orderBy,
    _is.OrderByListBuilder<StockMovementTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<StockMovement>(
      rows,
      orderBy: orderBy?.call(StockMovement.t),
      orderByList: orderByList?.call(StockMovement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [StockMovement].
  Future<StockMovement> deleteRow(
    _is.DatabaseSession session,
    StockMovement row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<StockMovement>(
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
  Future<List<StockMovement>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StockMovementTable> where,
    _is.OrderByBuilder<StockMovementTable>? orderBy,
    _is.OrderByListBuilder<StockMovementTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<StockMovement>(
      where: where(StockMovement.t),
      orderBy: orderBy?.call(StockMovement.t),
      orderByList: orderByList?.call(StockMovement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StockMovementTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<StockMovement>(
      where: where?.call(StockMovement.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [StockMovement] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StockMovementTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<StockMovement>(
      where: where(StockMovement.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
