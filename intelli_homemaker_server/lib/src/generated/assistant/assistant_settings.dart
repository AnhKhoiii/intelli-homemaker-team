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
import '../app_user.dart' as _idvj5ju0;

/// Cài đặt trợ lý AI theo tài khoản.
abstract class AssistantSettings
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  AssistantSettings._({
    this.id,
    required this.appUserId,
    this.appUser,
    bool? allowUnsavedMealPlan,
    required this.updatedAt,
  }) : allowUnsavedMealPlan = allowUnsavedMealPlan ?? false;

  factory AssistantSettings({
    int? id,
    required int appUserId,
    _idvj5ju0.AppUser? appUser,
    bool? allowUnsavedMealPlan,
    required DateTime updatedAt,
  }) = _AssistantSettingsImpl;

  factory AssistantSettings.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantSettings(
      id: jsonSerialization['id'] as int?,
      appUserId: jsonSerialization['appUserId'] as int,
      appUser: jsonSerialization['appUser'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_idvj5ju0.AppUser>(
              jsonSerialization['appUser'],
            ),
      allowUnsavedMealPlan: jsonSerialization['allowUnsavedMealPlan'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(
              jsonSerialization['allowUnsavedMealPlan'],
            ),
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = AssistantSettingsTable();

  static const db = AssistantSettingsRepository._();

  @override
  int? id;

  int appUserId;

  _idvj5ju0.AppUser? appUser;

  bool allowUnsavedMealPlan;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [AssistantSettings]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AssistantSettings copyWith({
    int? id,
    int? appUserId,
    _idvj5ju0.AppUser? appUser,
    bool? allowUnsavedMealPlan,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantSettings',
      if (id != null) 'id': id,
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJson(),
      'allowUnsavedMealPlan': allowUnsavedMealPlan,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantSettings',
      if (id != null) 'id': id,
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJsonForProtocol(),
      'allowUnsavedMealPlan': allowUnsavedMealPlan,
      'updatedAt': updatedAt.toJson(),
    };
  }

  static AssistantSettingsInclude include({_idvj5ju0.AppUserInclude? appUser}) {
    return AssistantSettingsInclude._(appUser: appUser);
  }

  static AssistantSettingsIncludeList includeList({
    _is.WhereExpressionBuilder<AssistantSettingsTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantSettingsTable>? orderBy,
    _is.OrderByListBuilder<AssistantSettingsTable>? orderByList,
    AssistantSettingsInclude? include,
  }) {
    return AssistantSettingsIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AssistantSettings.t),
      orderByList: orderByList?.call(AssistantSettings.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantSettingsImpl extends AssistantSettings {
  _AssistantSettingsImpl({
    int? id,
    required int appUserId,
    _idvj5ju0.AppUser? appUser,
    bool? allowUnsavedMealPlan,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         appUserId: appUserId,
         appUser: appUser,
         allowUnsavedMealPlan: allowUnsavedMealPlan,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [AssistantSettings]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AssistantSettings copyWith({
    Object? id = _Undefined,
    int? appUserId,
    Object? appUser = _Undefined,
    bool? allowUnsavedMealPlan,
    DateTime? updatedAt,
  }) {
    return AssistantSettings(
      id: id is int? ? id : this.id,
      appUserId: appUserId ?? this.appUserId,
      appUser: appUser is _idvj5ju0.AppUser?
          ? appUser
          : this.appUser?.copyWith(),
      allowUnsavedMealPlan: allowUnsavedMealPlan ?? this.allowUnsavedMealPlan,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class AssistantSettingsUpdateTable
    extends _is.UpdateTable<AssistantSettingsTable> {
  AssistantSettingsUpdateTable(super.table);

  _is.ColumnValue<int, int> appUserId(int value) => _is.ColumnValue(
    table.appUserId,
    value,
  );

  _is.ColumnValue<bool, bool> allowUnsavedMealPlan(bool value) =>
      _is.ColumnValue(
        table.allowUnsavedMealPlan,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class AssistantSettingsTable extends _is.Table<int?> {
  AssistantSettingsTable({super.tableRelation})
    : super(tableName: 'assistant_settings') {
    updateTable = AssistantSettingsUpdateTable(this);
    appUserId = _is.ColumnInt(
      'appUserId',
      this,
    );
    allowUnsavedMealPlan = _is.ColumnBool(
      'allowUnsavedMealPlan',
      this,
      hasDefault: true,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final AssistantSettingsUpdateTable updateTable;

  late final _is.ColumnInt appUserId;

  _idvj5ju0.AppUserTable? _appUser;

  late final _is.ColumnBool allowUnsavedMealPlan;

  late final _is.ColumnDateTime updatedAt;

  _idvj5ju0.AppUserTable get appUser {
    if (_appUser != null) return _appUser!;
    _appUser = _is.createRelationTable(
      relationFieldName: 'appUser',
      field: AssistantSettings.t.appUserId,
      foreignField: _idvj5ju0.AppUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _idvj5ju0.AppUserTable(tableRelation: foreignTableRelation),
    );
    return _appUser!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    appUserId,
    allowUnsavedMealPlan,
    updatedAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'appUser') {
      return appUser;
    }
    return null;
  }
}

class AssistantSettingsInclude extends _is.IncludeObject {
  AssistantSettingsInclude._({_idvj5ju0.AppUserInclude? appUser}) {
    _appUser = appUser;
  }

  _idvj5ju0.AppUserInclude? _appUser;

  @override
  Map<String, _is.Include?> get includes => {'appUser': _appUser};

  @override
  _is.Table<int?> get table => AssistantSettings.t;
}

class AssistantSettingsIncludeList extends _is.IncludeList {
  AssistantSettingsIncludeList._({
    _is.WhereExpressionBuilder<AssistantSettingsTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AssistantSettings.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => AssistantSettings.t;
}

class AssistantSettingsRepository {
  const AssistantSettingsRepository._();

  final attachRow = const AssistantSettingsAttachRowRepository._();

  /// Returns a list of [AssistantSettings]s matching the given query parameters.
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
  Future<List<AssistantSettings>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantSettingsTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantSettingsTable>? orderBy,
    _is.OrderByListBuilder<AssistantSettingsTable>? orderByList,
    _is.Transaction? transaction,
    AssistantSettingsInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AssistantSettings>(
      where: where?.call(AssistantSettings.t),
      orderBy: orderBy?.call(AssistantSettings.t),
      orderByList: orderByList?.call(AssistantSettings.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [AssistantSettings] matching the given query parameters.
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
  Future<AssistantSettings?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantSettingsTable>? where,
    int? offset,
    _is.OrderByBuilder<AssistantSettingsTable>? orderBy,
    _is.OrderByListBuilder<AssistantSettingsTable>? orderByList,
    _is.Transaction? transaction,
    AssistantSettingsInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AssistantSettings>(
      where: where?.call(AssistantSettings.t),
      orderBy: orderBy?.call(AssistantSettings.t),
      orderByList: orderByList?.call(AssistantSettings.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AssistantSettings] by its [id] or null if no such row exists.
  Future<AssistantSettings?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    AssistantSettingsInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AssistantSettings>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AssistantSettings]s in the list and returns the inserted rows.
  ///
  /// The returned [AssistantSettings]s will have their `id` fields set.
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
  Future<List<AssistantSettings>> insert(
    _is.DatabaseSession session,
    List<AssistantSettings> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AssistantSettings>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AssistantSettings] and returns the inserted row.
  ///
  /// The returned [AssistantSettings] will have its `id` field set.
  Future<AssistantSettings> insertRow(
    _is.DatabaseSession session,
    AssistantSettings row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AssistantSettings>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AssistantSettings]s in the list and returns the resulting rows.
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
  /// The returned [AssistantSettings]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantSettings>> upsert(
    _is.DatabaseSession session,
    List<AssistantSettings> rows, {
    required _is.ColumnSelections<AssistantSettingsTable> conflictColumns,
    _is.ColumnSelections<AssistantSettingsTable>? updateColumns,
    _is.WhereExpressionBuilder<AssistantSettingsTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AssistantSettings>(
      rows,
      conflictColumns: conflictColumns(AssistantSettings.t),
      updateColumns: updateColumns?.call(AssistantSettings.t),
      updateWhere: updateWhere?.call(AssistantSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AssistantSettings] and returns the resulting row.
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
  /// The returned [AssistantSettings] will have its `id` field set.
  Future<AssistantSettings?> upsertRow(
    _is.DatabaseSession session,
    AssistantSettings row, {
    required _is.ColumnSelections<AssistantSettingsTable> conflictColumns,
    _is.ColumnSelections<AssistantSettingsTable>? updateColumns,
    _is.WhereExpressionBuilder<AssistantSettingsTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AssistantSettings>(
      row,
      conflictColumns: conflictColumns(AssistantSettings.t),
      updateColumns: updateColumns?.call(AssistantSettings.t),
      updateWhere: updateWhere?.call(AssistantSettings.t),
      transaction: transaction,
    );
  }

  /// Updates all [AssistantSettings]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantSettings>> update(
    _is.DatabaseSession session,
    List<AssistantSettings> rows, {
    _is.ColumnSelections<AssistantSettingsTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AssistantSettings>(
      rows,
      columns: columns?.call(AssistantSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AssistantSettings]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AssistantSettings> updateRow(
    _is.DatabaseSession session,
    AssistantSettings row, {
    _is.ColumnSelections<AssistantSettingsTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AssistantSettings>(
      row,
      columns: columns?.call(AssistantSettings.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AssistantSettings] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AssistantSettings?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<AssistantSettingsUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AssistantSettings>(
      id,
      columnValues: columnValues(AssistantSettings.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AssistantSettings]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AssistantSettings>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AssistantSettingsUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<AssistantSettingsTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AssistantSettingsTable>? orderBy,
    _is.OrderByListBuilder<AssistantSettingsTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AssistantSettings>(
      columnValues: columnValues(AssistantSettings.t.updateTable),
      where: where(AssistantSettings.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AssistantSettings.t),
      orderByList: orderByList?.call(AssistantSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AssistantSettings]s in the list and returns the deleted rows.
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
  Future<List<AssistantSettings>> delete(
    _is.DatabaseSession session,
    List<AssistantSettings> rows, {
    _is.OrderByBuilder<AssistantSettingsTable>? orderBy,
    _is.OrderByListBuilder<AssistantSettingsTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AssistantSettings>(
      rows,
      orderBy: orderBy?.call(AssistantSettings.t),
      orderByList: orderByList?.call(AssistantSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AssistantSettings].
  Future<AssistantSettings> deleteRow(
    _is.DatabaseSession session,
    AssistantSettings row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AssistantSettings>(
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
  Future<List<AssistantSettings>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AssistantSettingsTable> where,
    _is.OrderByBuilder<AssistantSettingsTable>? orderBy,
    _is.OrderByListBuilder<AssistantSettingsTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AssistantSettings>(
      where: where(AssistantSettings.t),
      orderBy: orderBy?.call(AssistantSettings.t),
      orderByList: orderByList?.call(AssistantSettings.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AssistantSettingsTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AssistantSettings>(
      where: where?.call(AssistantSettings.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AssistantSettings] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AssistantSettingsTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AssistantSettings>(
      where: where(AssistantSettings.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class AssistantSettingsAttachRowRepository {
  const AssistantSettingsAttachRowRepository._();

  /// Creates a relation between the given [AssistantSettings] and [AppUser]
  /// by setting the [AssistantSettings]'s foreign key `appUserId` to refer to the [AppUser].
  Future<void> appUser(
    _is.DatabaseSession session,
    AssistantSettings assistantSettings,
    _idvj5ju0.AppUser appUser, {
    _is.Transaction? transaction,
  }) async {
    if (assistantSettings.id == null) {
      throw ArgumentError.notNull('assistantSettings.id');
    }
    if (appUser.id == null) {
      throw ArgumentError.notNull('appUser.id');
    }

    var $assistantSettings = assistantSettings.copyWith(appUserId: appUser.id);
    await session.db.updateRow<AssistantSettings>(
      $assistantSettings,
      columns: [AssistantSettings.t.appUserId],
      transaction: transaction,
    );
  }
}
