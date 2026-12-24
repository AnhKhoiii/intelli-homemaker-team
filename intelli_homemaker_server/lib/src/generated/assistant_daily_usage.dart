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

/// Số lượt hỏi trợ lý của một người trong một ngày. Không lưu nội dung.
abstract class AssistantDailyUsage
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  AssistantDailyUsage._({
    this.id,
    required this.appUserId,
    this.appUser,
    required this.usageDate,
    required this.usedCount,
  });

  factory AssistantDailyUsage({
    _is.UuidValue? id,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    required String usageDate,
    required int usedCount,
  }) = _AssistantDailyUsageImpl;

  factory AssistantDailyUsage.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantDailyUsage(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      appUserId: jsonSerialization['appUserId'] as int,
      appUser: jsonSerialization['appUser'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['appUser'],
            ),
      usageDate: jsonSerialization['usageDate'] as String,
      usedCount: jsonSerialization['usedCount'] as int,
    );
  }

  static final t = AssistantDailyUsageTable();

  static const db = AssistantDailyUsageRepository._();

  @override
  _is.UuidValue? id;

  int appUserId;

  _i2j2xfrn.AppUser? appUser;

  /// Ngày theo giờ Việt Nam, dạng yyyy-MM-dd.
  String usageDate;

  /// Số lượt đang giữ chỗ hoặc đã dùng. Tên count bị Serverpod giữ riêng.
  int usedCount;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [AssistantDailyUsage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AssistantDailyUsage copyWith({
    _is.UuidValue? id,
    int? appUserId,
    _i2j2xfrn.AppUser? appUser,
    String? usageDate,
    int? usedCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantDailyUsage',
      if (id != null) 'id': id?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJson(),
      'usageDate': usageDate,
      'usedCount': usedCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantDailyUsage',
      if (id != null) 'id': id?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJsonForProtocol(),
      'usageDate': usageDate,
      'usedCount': usedCount,
    };
  }

  static AssistantDailyUsageInclude include({
    _i2j2xfrn.AppUserInclude? appUser,
  }) {
    return AssistantDailyUsageInclude._(appUser: appUser);
  }

  static AssistantDailyUsageIncludeList includeList({
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    AssistantDailyUsageInclude? include,
  }) {
    return AssistantDailyUsageIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantDailyUsageImpl extends AssistantDailyUsage {
  _AssistantDailyUsageImpl({
    _is.UuidValue? id,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    required String usageDate,
    required int usedCount,
  }) : super._(
         id: id,
         appUserId: appUserId,
         appUser: appUser,
         usageDate: usageDate,
         usedCount: usedCount,
       );

  /// Returns a shallow copy of this [AssistantDailyUsage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AssistantDailyUsage copyWith({
    Object? id = _Undefined,
    int? appUserId,
    Object? appUser = _Undefined,
    String? usageDate,
    int? usedCount,
  }) {
    return AssistantDailyUsage(
      id: id is _is.UuidValue? ? id : this.id,
      appUserId: appUserId ?? this.appUserId,
      appUser: appUser is _i2j2xfrn.AppUser?
          ? appUser
          : this.appUser?.copyWith(),
      usageDate: usageDate ?? this.usageDate,
      usedCount: usedCount ?? this.usedCount,
    );
  }
}

class AssistantDailyUsageUpdateTable
    extends _is.UpdateTable<AssistantDailyUsageTable> {
  AssistantDailyUsageUpdateTable(super.table);

  _is.ColumnValue<int, int> appUserId(int value) => _is.ColumnValue(
    table.appUserId,
    value,
  );

  _is.ColumnValue<String, String> usageDate(String value) => _is.ColumnValue(
    table.usageDate,
    value,
  );

  _is.ColumnValue<int, int> usedCount(int value) => _is.ColumnValue(
    table.usedCount,
    value,
  );
}

class AssistantDailyUsageTable extends _is.Table<_is.UuidValue?> {
  AssistantDailyUsageTable({super.tableRelation})
    : super(tableName: 'assistant_daily_usage') {
    updateTable = AssistantDailyUsageUpdateTable(this);
    appUserId = _is.ColumnInt(
      'appUserId',
      this,
    );
    usageDate = _is.ColumnString(
      'usageDate',
      this,
    );
    usedCount = _is.ColumnInt(
      'count',
      this,
      fieldName: 'usedCount',
    );
  }

  late final AssistantDailyUsageUpdateTable updateTable;

  late final _is.ColumnInt appUserId;

  _i2j2xfrn.AppUserTable? _appUser;

  /// Ngày theo giờ Việt Nam, dạng yyyy-MM-dd.
  late final _is.ColumnString usageDate;

  /// Số lượt đang giữ chỗ hoặc đã dùng. Tên count bị Serverpod giữ riêng.
  late final _is.ColumnInt usedCount;

  _i2j2xfrn.AppUserTable get appUser {
    if (_appUser != null) return _appUser!;
    _appUser = _is.createRelationTable(
      relationFieldName: 'appUser',
      field: AssistantDailyUsage.t.appUserId,
      foreignField: _i2j2xfrn.AppUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i2j2xfrn.AppUserTable(tableRelation: foreignTableRelation),
    );
    return _appUser!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    appUserId,
    usageDate,
    usedCount,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'appUser') {
      return appUser;
    }
    return null;
  }
}

class AssistantDailyUsageInclude extends _is.IncludeObject {
  AssistantDailyUsageInclude._({_i2j2xfrn.AppUserInclude? appUser}) {
    _appUser = appUser;
  }

  _i2j2xfrn.AppUserInclude? _appUser;

  @override
  Map<String, _is.Include?> get includes => {'appUser': _appUser};

  @override
  _is.Table<_is.UuidValue?> get table => AssistantDailyUsage.t;
}

class AssistantDailyUsageIncludeList extends _is.IncludeList {
  AssistantDailyUsageIncludeList._({
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AssistantDailyUsage.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => AssistantDailyUsage.t;
}

class AssistantDailyUsageRepository {
  const AssistantDailyUsageRepository._();

  final attachRow = const AssistantDailyUsageAttachRowRepository._();

  /// Returns a list of [AssistantDailyUsage]s matching the given query parameters.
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
  Future<List<AssistantDailyUsage>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    _is.Transaction? transaction,
    AssistantDailyUsageInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AssistantDailyUsage>(
      where: where?.call(AssistantDailyUsage.t),
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [AssistantDailyUsage] matching the given query parameters.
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
  Future<AssistantDailyUsage?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? where,
    int? offset,
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    _is.Transaction? transaction,
    AssistantDailyUsageInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AssistantDailyUsage>(
      where: where?.call(AssistantDailyUsage.t),
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AssistantDailyUsage] by its [id] or null if no such row exists.
  Future<AssistantDailyUsage?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    AssistantDailyUsageInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AssistantDailyUsage>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AssistantDailyUsage]s in the list and returns the inserted rows.
  ///
  /// The returned [AssistantDailyUsage]s will have their `id` fields set.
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
  Future<List<AssistantDailyUsage>> insert(
    _is.DatabaseSession session,
    List<AssistantDailyUsage> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AssistantDailyUsage>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AssistantDailyUsage] and returns the inserted row.
  ///
  /// The returned [AssistantDailyUsage] will have its `id` field set.
  Future<AssistantDailyUsage> insertRow(
    _is.DatabaseSession session,
    AssistantDailyUsage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AssistantDailyUsage>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AssistantDailyUsage]s in the list and returns the resulting rows.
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
  /// The returned [AssistantDailyUsage]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantDailyUsage>> upsert(
    _is.DatabaseSession session,
    List<AssistantDailyUsage> rows, {
    required _is.ColumnSelections<AssistantDailyUsageTable> conflictColumns,
    _is.ColumnSelections<AssistantDailyUsageTable>? updateColumns,
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AssistantDailyUsage>(
      rows,
      conflictColumns: conflictColumns(AssistantDailyUsage.t),
      updateColumns: updateColumns?.call(AssistantDailyUsage.t),
      updateWhere: updateWhere?.call(AssistantDailyUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AssistantDailyUsage] and returns the resulting row.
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
  /// The returned [AssistantDailyUsage] will have its `id` field set.
  Future<AssistantDailyUsage?> upsertRow(
    _is.DatabaseSession session,
    AssistantDailyUsage row, {
    required _is.ColumnSelections<AssistantDailyUsageTable> conflictColumns,
    _is.ColumnSelections<AssistantDailyUsageTable>? updateColumns,
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AssistantDailyUsage>(
      row,
      conflictColumns: conflictColumns(AssistantDailyUsage.t),
      updateColumns: updateColumns?.call(AssistantDailyUsage.t),
      updateWhere: updateWhere?.call(AssistantDailyUsage.t),
      transaction: transaction,
    );
  }

  /// Updates all [AssistantDailyUsage]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantDailyUsage>> update(
    _is.DatabaseSession session,
    List<AssistantDailyUsage> rows, {
    _is.ColumnSelections<AssistantDailyUsageTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AssistantDailyUsage>(
      rows,
      columns: columns?.call(AssistantDailyUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AssistantDailyUsage]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AssistantDailyUsage> updateRow(
    _is.DatabaseSession session,
    AssistantDailyUsage row, {
    _is.ColumnSelections<AssistantDailyUsageTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AssistantDailyUsage>(
      row,
      columns: columns?.call(AssistantDailyUsage.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AssistantDailyUsage] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AssistantDailyUsage?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<AssistantDailyUsageUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AssistantDailyUsage>(
      id,
      columnValues: columnValues(AssistantDailyUsage.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AssistantDailyUsage]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantDailyUsage>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AssistantDailyUsageUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<AssistantDailyUsageTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AssistantDailyUsage>(
      columnValues: columnValues(AssistantDailyUsage.t.updateTable),
      where: where(AssistantDailyUsage.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AssistantDailyUsage]s in the list and returns the deleted rows.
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
  Future<List<AssistantDailyUsage>> delete(
    _is.DatabaseSession session,
    List<AssistantDailyUsage> rows, {
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AssistantDailyUsage>(
      rows,
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AssistantDailyUsage].
  Future<AssistantDailyUsage> deleteRow(
    _is.DatabaseSession session,
    AssistantDailyUsage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AssistantDailyUsage>(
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
  Future<List<AssistantDailyUsage>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AssistantDailyUsageTable> where,
    _is.OrderByBuilder<AssistantDailyUsageTable>? orderBy,
    _is.OrderByListBuilder<AssistantDailyUsageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AssistantDailyUsage>(
      where: where(AssistantDailyUsage.t),
      orderBy: orderBy?.call(AssistantDailyUsage.t),
      orderByList: orderByList?.call(AssistantDailyUsage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantDailyUsageTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AssistantDailyUsage>(
      where: where?.call(AssistantDailyUsage.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AssistantDailyUsage] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AssistantDailyUsageTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AssistantDailyUsage>(
      where: where(AssistantDailyUsage.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class AssistantDailyUsageAttachRowRepository {
  const AssistantDailyUsageAttachRowRepository._();

  /// Creates a relation between the given [AssistantDailyUsage] and [AppUser]
  /// by setting the [AssistantDailyUsage]'s foreign key `appUserId` to refer to the [AppUser].
  Future<void> appUser(
    _is.DatabaseSession session,
    AssistantDailyUsage assistantDailyUsage,
    _i2j2xfrn.AppUser appUser, {
    _is.Transaction? transaction,
  }) async {
    if (assistantDailyUsage.id == null) {
      throw ArgumentError.notNull('assistantDailyUsage.id');
    }
    if (appUser.id == null) {
      throw ArgumentError.notNull('appUser.id');
    }

    var $assistantDailyUsage = assistantDailyUsage.copyWith(
      appUserId: appUser.id,
    );
    await session.db.updateRow<AssistantDailyUsage>(
      $assistantDailyUsage,
      columns: [AssistantDailyUsage.t.appUserId],
      transaction: transaction,
    );
  }
}
