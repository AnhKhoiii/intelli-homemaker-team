/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:intelli_homemaker_server/src/generated/protocol.dart'
    as _i6dd99fd;
import 'package:serverpod/serverpod.dart' as _is;
import 'app_user.dart' as _i2j2xfrn;

abstract class ScheduledNotifyInstance
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  ScheduledNotifyInstance._({
    this.id,
    this.description,
    required this.targetId,
    this.target,
    this.scheduledAt,
    this.createdAt,
  });

  factory ScheduledNotifyInstance({
    _is.UuidValue? id,
    String? description,
    required int targetId,
    _i2j2xfrn.AppUser? target,
    DateTime? scheduledAt,
    DateTime? createdAt,
  }) = _ScheduledNotifyInstanceImpl;

  factory ScheduledNotifyInstance.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ScheduledNotifyInstance(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      description: jsonSerialization['description'] as String?,
      targetId: jsonSerialization['targetId'] as int,
      target: jsonSerialization['target'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['target'],
            ),
      scheduledAt: jsonSerialization['scheduledAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['scheduledAt'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = ScheduledNotifyInstanceTable();

  static const db = ScheduledNotifyInstanceRepository._();

  @override
  _is.UuidValue? id;

  String? description;

  int targetId;

  _i2j2xfrn.AppUser? target;

  DateTime? scheduledAt;

  DateTime? createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [ScheduledNotifyInstance]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ScheduledNotifyInstance copyWith({
    _is.UuidValue? id,
    String? description,
    int? targetId,
    _i2j2xfrn.AppUser? target,
    DateTime? scheduledAt,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScheduledNotifyInstance',
      if (id != null) 'id': id?.toJson(),
      if (description != null) 'description': description,
      'targetId': targetId,
      if (target != null) 'target': target?.toJson(),
      if (scheduledAt != null) 'scheduledAt': scheduledAt?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScheduledNotifyInstance',
      if (id != null) 'id': id?.toJson(),
      if (description != null) 'description': description,
      'targetId': targetId,
      if (target != null) 'target': target?.toJsonForProtocol(),
      if (scheduledAt != null) 'scheduledAt': scheduledAt?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  static ScheduledNotifyInstanceInclude include({
    _i2j2xfrn.AppUserInclude? target,
  }) {
    return ScheduledNotifyInstanceInclude._(target: target);
  }

  static ScheduledNotifyInstanceIncludeList includeList({
    _is.WhereExpressionBuilder<ScheduledNotifyInstanceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ScheduledNotifyInstanceTable>? orderBy,
    _is.OrderByListBuilder<ScheduledNotifyInstanceTable>? orderByList,
    ScheduledNotifyInstanceInclude? include,
  }) {
    return ScheduledNotifyInstanceIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ScheduledNotifyInstance.t),
      orderByList: orderByList?.call(ScheduledNotifyInstance.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ScheduledNotifyInstanceImpl extends ScheduledNotifyInstance {
  _ScheduledNotifyInstanceImpl({
    _is.UuidValue? id,
    String? description,
    required int targetId,
    _i2j2xfrn.AppUser? target,
    DateTime? scheduledAt,
    DateTime? createdAt,
  }) : super._(
         id: id,
         description: description,
         targetId: targetId,
         target: target,
         scheduledAt: scheduledAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ScheduledNotifyInstance]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ScheduledNotifyInstance copyWith({
    Object? id = _Undefined,
    Object? description = _Undefined,
    int? targetId,
    Object? target = _Undefined,
    Object? scheduledAt = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return ScheduledNotifyInstance(
      id: id is _is.UuidValue? ? id : this.id,
      description: description is String? ? description : this.description,
      targetId: targetId ?? this.targetId,
      target: target is _i2j2xfrn.AppUser? ? target : this.target?.copyWith(),
      scheduledAt: scheduledAt is DateTime? ? scheduledAt : this.scheduledAt,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}

class ScheduledNotifyInstanceUpdateTable
    extends _is.UpdateTable<ScheduledNotifyInstanceTable> {
  ScheduledNotifyInstanceUpdateTable(super.table);

  _is.ColumnValue<String, String> description(String? value) => _is.ColumnValue(
    table.description,
    value,
  );

  _is.ColumnValue<int, int> targetId(int value) => _is.ColumnValue(
    table.targetId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> scheduledAt(DateTime? value) =>
      _is.ColumnValue(
        table.scheduledAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime? value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class ScheduledNotifyInstanceTable extends _is.Table<_is.UuidValue?> {
  ScheduledNotifyInstanceTable({super.tableRelation})
    : super(tableName: 'scheduled_notify_instance') {
    updateTable = ScheduledNotifyInstanceUpdateTable(this);
    description = _is.ColumnString(
      'description',
      this,
      hasDefault: true,
    );
    targetId = _is.ColumnInt(
      'targetId',
      this,
    );
    scheduledAt = _is.ColumnDateTime(
      'scheduledAt',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final ScheduledNotifyInstanceUpdateTable updateTable;

  late final _is.ColumnString description;

  late final _is.ColumnInt targetId;

  _i2j2xfrn.AppUserTable? _target;

  late final _is.ColumnDateTime scheduledAt;

  late final _is.ColumnDateTime createdAt;

  _i2j2xfrn.AppUserTable get target {
    if (_target != null) return _target!;
    _target = _is.createRelationTable(
      relationFieldName: 'target',
      field: ScheduledNotifyInstance.t.targetId,
      foreignField: _i2j2xfrn.AppUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i2j2xfrn.AppUserTable(tableRelation: foreignTableRelation),
    );
    return _target!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    description,
    targetId,
    scheduledAt,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'target') {
      return target;
    }
    return null;
  }
}

class ScheduledNotifyInstanceInclude extends _is.IncludeObject {
  ScheduledNotifyInstanceInclude._({_i2j2xfrn.AppUserInclude? target}) {
    _target = target;
  }

  _i2j2xfrn.AppUserInclude? _target;

  @override
  Map<String, _is.Include?> get includes => {'target': _target};

  @override
  _is.Table<_is.UuidValue?> get table => ScheduledNotifyInstance.t;
}

class ScheduledNotifyInstanceIncludeList extends _is.IncludeList {
  ScheduledNotifyInstanceIncludeList._({
    _is.WhereExpressionBuilder<ScheduledNotifyInstanceTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ScheduledNotifyInstance.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => ScheduledNotifyInstance.t;
}

class ScheduledNotifyInstanceRepository {
  const ScheduledNotifyInstanceRepository._();

  final attachRow = const ScheduledNotifyInstanceAttachRowRepository._();

  /// Returns a list of [ScheduledNotifyInstance]s matching the given query parameters.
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
  Future<List<ScheduledNotifyInstance>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ScheduledNotifyInstanceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ScheduledNotifyInstanceTable>? orderBy,
    _is.OrderByListBuilder<ScheduledNotifyInstanceTable>? orderByList,
    _is.Transaction? transaction,
    ScheduledNotifyInstanceInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ScheduledNotifyInstance>(
      where: where?.call(ScheduledNotifyInstance.t),
      orderBy: orderBy?.call(ScheduledNotifyInstance.t),
      orderByList: orderByList?.call(ScheduledNotifyInstance.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [ScheduledNotifyInstance] matching the given query parameters.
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
  Future<ScheduledNotifyInstance?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ScheduledNotifyInstanceTable>? where,
    int? offset,
    _is.OrderByBuilder<ScheduledNotifyInstanceTable>? orderBy,
    _is.OrderByListBuilder<ScheduledNotifyInstanceTable>? orderByList,
    _is.Transaction? transaction,
    ScheduledNotifyInstanceInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ScheduledNotifyInstance>(
      where: where?.call(ScheduledNotifyInstance.t),
      orderBy: orderBy?.call(ScheduledNotifyInstance.t),
      orderByList: orderByList?.call(ScheduledNotifyInstance.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ScheduledNotifyInstance] by its [id] or null if no such row exists.
  Future<ScheduledNotifyInstance?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    ScheduledNotifyInstanceInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ScheduledNotifyInstance>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ScheduledNotifyInstance]s in the list and returns the inserted rows.
  ///
  /// The returned [ScheduledNotifyInstance]s will have their `id` fields set.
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
  Future<List<ScheduledNotifyInstance>> insert(
    _is.DatabaseSession session,
    List<ScheduledNotifyInstance> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ScheduledNotifyInstance>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ScheduledNotifyInstance] and returns the inserted row.
  ///
  /// The returned [ScheduledNotifyInstance] will have its `id` field set.
  Future<ScheduledNotifyInstance> insertRow(
    _is.DatabaseSession session,
    ScheduledNotifyInstance row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ScheduledNotifyInstance>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ScheduledNotifyInstance]s in the list and returns the resulting rows.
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
  /// The returned [ScheduledNotifyInstance]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ScheduledNotifyInstance>> upsert(
    _is.DatabaseSession session,
    List<ScheduledNotifyInstance> rows, {
    required _is.ColumnSelections<ScheduledNotifyInstanceTable> conflictColumns,
    _is.ColumnSelections<ScheduledNotifyInstanceTable>? updateColumns,
    _is.WhereExpressionBuilder<ScheduledNotifyInstanceTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ScheduledNotifyInstance>(
      rows,
      conflictColumns: conflictColumns(ScheduledNotifyInstance.t),
      updateColumns: updateColumns?.call(ScheduledNotifyInstance.t),
      updateWhere: updateWhere?.call(ScheduledNotifyInstance.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ScheduledNotifyInstance] and returns the resulting row.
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
  /// The returned [ScheduledNotifyInstance] will have its `id` field set.
  Future<ScheduledNotifyInstance?> upsertRow(
    _is.DatabaseSession session,
    ScheduledNotifyInstance row, {
    required _is.ColumnSelections<ScheduledNotifyInstanceTable> conflictColumns,
    _is.ColumnSelections<ScheduledNotifyInstanceTable>? updateColumns,
    _is.WhereExpressionBuilder<ScheduledNotifyInstanceTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ScheduledNotifyInstance>(
      row,
      conflictColumns: conflictColumns(ScheduledNotifyInstance.t),
      updateColumns: updateColumns?.call(ScheduledNotifyInstance.t),
      updateWhere: updateWhere?.call(ScheduledNotifyInstance.t),
      transaction: transaction,
    );
  }

  /// Updates all [ScheduledNotifyInstance]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ScheduledNotifyInstance>> update(
    _is.DatabaseSession session,
    List<ScheduledNotifyInstance> rows, {
    _is.ColumnSelections<ScheduledNotifyInstanceTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ScheduledNotifyInstance>(
      rows,
      columns: columns?.call(ScheduledNotifyInstance.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ScheduledNotifyInstance]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ScheduledNotifyInstance> updateRow(
    _is.DatabaseSession session,
    ScheduledNotifyInstance row, {
    _is.ColumnSelections<ScheduledNotifyInstanceTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ScheduledNotifyInstance>(
      row,
      columns: columns?.call(ScheduledNotifyInstance.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ScheduledNotifyInstance] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ScheduledNotifyInstance?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<ScheduledNotifyInstanceUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ScheduledNotifyInstance>(
      id,
      columnValues: columnValues(ScheduledNotifyInstance.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ScheduledNotifyInstance]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ScheduledNotifyInstance>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ScheduledNotifyInstanceUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<ScheduledNotifyInstanceTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ScheduledNotifyInstanceTable>? orderBy,
    _is.OrderByListBuilder<ScheduledNotifyInstanceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ScheduledNotifyInstance>(
      columnValues: columnValues(ScheduledNotifyInstance.t.updateTable),
      where: where(ScheduledNotifyInstance.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ScheduledNotifyInstance.t),
      orderByList: orderByList?.call(ScheduledNotifyInstance.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ScheduledNotifyInstance]s in the list and returns the deleted rows.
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
  Future<List<ScheduledNotifyInstance>> delete(
    _is.DatabaseSession session,
    List<ScheduledNotifyInstance> rows, {
    _is.OrderByBuilder<ScheduledNotifyInstanceTable>? orderBy,
    _is.OrderByListBuilder<ScheduledNotifyInstanceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ScheduledNotifyInstance>(
      rows,
      orderBy: orderBy?.call(ScheduledNotifyInstance.t),
      orderByList: orderByList?.call(ScheduledNotifyInstance.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ScheduledNotifyInstance].
  Future<ScheduledNotifyInstance> deleteRow(
    _is.DatabaseSession session,
    ScheduledNotifyInstance row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ScheduledNotifyInstance>(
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
  Future<List<ScheduledNotifyInstance>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ScheduledNotifyInstanceTable> where,
    _is.OrderByBuilder<ScheduledNotifyInstanceTable>? orderBy,
    _is.OrderByListBuilder<ScheduledNotifyInstanceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ScheduledNotifyInstance>(
      where: where(ScheduledNotifyInstance.t),
      orderBy: orderBy?.call(ScheduledNotifyInstance.t),
      orderByList: orderByList?.call(ScheduledNotifyInstance.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ScheduledNotifyInstanceTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ScheduledNotifyInstance>(
      where: where?.call(ScheduledNotifyInstance.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ScheduledNotifyInstance] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ScheduledNotifyInstanceTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ScheduledNotifyInstance>(
      where: where(ScheduledNotifyInstance.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class ScheduledNotifyInstanceAttachRowRepository {
  const ScheduledNotifyInstanceAttachRowRepository._();

  /// Creates a relation between the given [ScheduledNotifyInstance] and [AppUser]
  /// by setting the [ScheduledNotifyInstance]'s foreign key `targetId` to refer to the [AppUser].
  Future<void> target(
    _is.DatabaseSession session,
    ScheduledNotifyInstance scheduledNotifyInstance,
    _i2j2xfrn.AppUser target, {
    _is.Transaction? transaction,
  }) async {
    if (scheduledNotifyInstance.id == null) {
      throw ArgumentError.notNull('scheduledNotifyInstance.id');
    }
    if (target.id == null) {
      throw ArgumentError.notNull('target.id');
    }

    var $scheduledNotifyInstance = scheduledNotifyInstance.copyWith(
      targetId: target.id,
    );
    await session.db.updateRow<ScheduledNotifyInstance>(
      $scheduledNotifyInstance,
      columns: [ScheduledNotifyInstance.t.targetId],
      transaction: transaction,
    );
  }
}
