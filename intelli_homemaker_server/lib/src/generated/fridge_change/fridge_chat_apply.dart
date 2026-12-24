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
import '../family_group.dart' as _iysz9p84;

/// Mỗi dòng là một lần xác nhận thay đổi tủ từ chat, dùng để chống ghi trùng.
/// `id` chính là `applyKey` do app tạo. Không lưu tên món hay nội dung chat.
abstract class FridgeChatApply
    implements _is.TableRow<_is.UuidValue>, _is.ProtocolSerialization {
  FridgeChatApply._({
    _is.UuidValue? id,
    required this.appUserId,
    this.appUser,
    required this.familyId,
    this.family,
    required this.addedCount,
    required this.deductedCount,
    required this.removedCount,
    int? updatedCount,
    this.createdAt,
  }) : id = id ?? const _is.Uuid().v7obj(),
       updatedCount = updatedCount ?? 0;

  factory FridgeChatApply({
    _is.UuidValue? id,
    required int appUserId,
    _idvj5ju0.AppUser? appUser,
    required _is.UuidValue familyId,
    _iysz9p84.FamilyGroup? family,
    required int addedCount,
    required int deductedCount,
    required int removedCount,
    int? updatedCount,
    DateTime? createdAt,
  }) = _FridgeChatApplyImpl;

  factory FridgeChatApply.fromJson(Map<String, dynamic> jsonSerialization) {
    return FridgeChatApply(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      appUserId: jsonSerialization['appUserId'] as int,
      appUser: jsonSerialization['appUser'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_idvj5ju0.AppUser>(
              jsonSerialization['appUser'],
            ),
      familyId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['familyId'],
      ),
      family: jsonSerialization['family'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_iysz9p84.FamilyGroup>(
              jsonSerialization['family'],
            ),
      addedCount: jsonSerialization['addedCount'] as int,
      deductedCount: jsonSerialization['deductedCount'] as int,
      removedCount: jsonSerialization['removedCount'] as int,
      updatedCount: jsonSerialization['updatedCount'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = FridgeChatApplyTable();

  static const db = FridgeChatApplyRepository._();

  @override
  _is.UuidValue id;

  int appUserId;

  _idvj5ju0.AppUser? appUser;

  _is.UuidValue familyId;

  _iysz9p84.FamilyGroup? family;

  int addedCount;

  int deductedCount;

  int removedCount;

  int updatedCount;

  DateTime? createdAt;

  @override
  _is.Table<_is.UuidValue> get table => t;

  /// Returns a shallow copy of this [FridgeChatApply]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  FridgeChatApply copyWith({
    _is.UuidValue? id,
    int? appUserId,
    _idvj5ju0.AppUser? appUser,
    _is.UuidValue? familyId,
    _iysz9p84.FamilyGroup? family,
    int? addedCount,
    int? deductedCount,
    int? removedCount,
    int? updatedCount,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FridgeChatApply',
      'id': id.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJson(),
      'familyId': familyId.toJson(),
      if (family != null) 'family': family?.toJson(),
      'addedCount': addedCount,
      'deductedCount': deductedCount,
      'removedCount': removedCount,
      'updatedCount': updatedCount,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FridgeChatApply',
      'id': id.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJsonForProtocol(),
      'familyId': familyId.toJson(),
      if (family != null) 'family': family?.toJsonForProtocol(),
      'addedCount': addedCount,
      'deductedCount': deductedCount,
      'removedCount': removedCount,
      'updatedCount': updatedCount,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  static FridgeChatApplyInclude include({
    _idvj5ju0.AppUserInclude? appUser,
    _iysz9p84.FamilyGroupInclude? family,
  }) {
    return FridgeChatApplyInclude._(
      appUser: appUser,
      family: family,
    );
  }

  static FridgeChatApplyIncludeList includeList({
    _is.WhereExpressionBuilder<FridgeChatApplyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FridgeChatApplyTable>? orderBy,
    _is.OrderByListBuilder<FridgeChatApplyTable>? orderByList,
    FridgeChatApplyInclude? include,
  }) {
    return FridgeChatApplyIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FridgeChatApply.t),
      orderByList: orderByList?.call(FridgeChatApply.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FridgeChatApplyImpl extends FridgeChatApply {
  _FridgeChatApplyImpl({
    _is.UuidValue? id,
    required int appUserId,
    _idvj5ju0.AppUser? appUser,
    required _is.UuidValue familyId,
    _iysz9p84.FamilyGroup? family,
    required int addedCount,
    required int deductedCount,
    required int removedCount,
    int? updatedCount,
    DateTime? createdAt,
  }) : super._(
         id: id,
         appUserId: appUserId,
         appUser: appUser,
         familyId: familyId,
         family: family,
         addedCount: addedCount,
         deductedCount: deductedCount,
         removedCount: removedCount,
         updatedCount: updatedCount,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [FridgeChatApply]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  FridgeChatApply copyWith({
    _is.UuidValue? id,
    int? appUserId,
    Object? appUser = _Undefined,
    _is.UuidValue? familyId,
    Object? family = _Undefined,
    int? addedCount,
    int? deductedCount,
    int? removedCount,
    int? updatedCount,
    Object? createdAt = _Undefined,
  }) {
    return FridgeChatApply(
      id: id ?? this.id,
      appUserId: appUserId ?? this.appUserId,
      appUser: appUser is _idvj5ju0.AppUser?
          ? appUser
          : this.appUser?.copyWith(),
      familyId: familyId ?? this.familyId,
      family: family is _iysz9p84.FamilyGroup?
          ? family
          : this.family?.copyWith(),
      addedCount: addedCount ?? this.addedCount,
      deductedCount: deductedCount ?? this.deductedCount,
      removedCount: removedCount ?? this.removedCount,
      updatedCount: updatedCount ?? this.updatedCount,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}

class FridgeChatApplyUpdateTable extends _is.UpdateTable<FridgeChatApplyTable> {
  FridgeChatApplyUpdateTable(super.table);

  _is.ColumnValue<int, int> appUserId(int value) => _is.ColumnValue(
    table.appUserId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> familyId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.familyId,
        value,
      );

  _is.ColumnValue<int, int> addedCount(int value) => _is.ColumnValue(
    table.addedCount,
    value,
  );

  _is.ColumnValue<int, int> deductedCount(int value) => _is.ColumnValue(
    table.deductedCount,
    value,
  );

  _is.ColumnValue<int, int> removedCount(int value) => _is.ColumnValue(
    table.removedCount,
    value,
  );

  _is.ColumnValue<int, int> updatedCount(int value) => _is.ColumnValue(
    table.updatedCount,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime? value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class FridgeChatApplyTable extends _is.Table<_is.UuidValue> {
  FridgeChatApplyTable({super.tableRelation})
    : super(tableName: 'fridge_chat_apply') {
    updateTable = FridgeChatApplyUpdateTable(this);
    appUserId = _is.ColumnInt(
      'appUserId',
      this,
    );
    familyId = _is.ColumnUuid(
      'familyId',
      this,
    );
    addedCount = _is.ColumnInt(
      'addedCount',
      this,
    );
    deductedCount = _is.ColumnInt(
      'deductedCount',
      this,
    );
    removedCount = _is.ColumnInt(
      'removedCount',
      this,
    );
    updatedCount = _is.ColumnInt(
      'updatedCount',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final FridgeChatApplyUpdateTable updateTable;

  late final _is.ColumnInt appUserId;

  _idvj5ju0.AppUserTable? _appUser;

  late final _is.ColumnUuid familyId;

  _iysz9p84.FamilyGroupTable? _family;

  late final _is.ColumnInt addedCount;

  late final _is.ColumnInt deductedCount;

  late final _is.ColumnInt removedCount;

  late final _is.ColumnInt updatedCount;

  late final _is.ColumnDateTime createdAt;

  _idvj5ju0.AppUserTable get appUser {
    if (_appUser != null) return _appUser!;
    _appUser = _is.createRelationTable(
      relationFieldName: 'appUser',
      field: FridgeChatApply.t.appUserId,
      foreignField: _idvj5ju0.AppUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _idvj5ju0.AppUserTable(tableRelation: foreignTableRelation),
    );
    return _appUser!;
  }

  _iysz9p84.FamilyGroupTable get family {
    if (_family != null) return _family!;
    _family = _is.createRelationTable(
      relationFieldName: 'family',
      field: FridgeChatApply.t.familyId,
      foreignField: _iysz9p84.FamilyGroup.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iysz9p84.FamilyGroupTable(tableRelation: foreignTableRelation),
    );
    return _family!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    appUserId,
    familyId,
    addedCount,
    deductedCount,
    removedCount,
    updatedCount,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'appUser') {
      return appUser;
    }
    if (relationField == 'family') {
      return family;
    }
    return null;
  }
}

class FridgeChatApplyInclude extends _is.IncludeObject {
  FridgeChatApplyInclude._({
    _idvj5ju0.AppUserInclude? appUser,
    _iysz9p84.FamilyGroupInclude? family,
  }) {
    _appUser = appUser;
    _family = family;
  }

  _idvj5ju0.AppUserInclude? _appUser;

  _iysz9p84.FamilyGroupInclude? _family;

  @override
  Map<String, _is.Include?> get includes => {
    'appUser': _appUser,
    'family': _family,
  };

  @override
  _is.Table<_is.UuidValue> get table => FridgeChatApply.t;
}

class FridgeChatApplyIncludeList extends _is.IncludeList {
  FridgeChatApplyIncludeList._({
    _is.WhereExpressionBuilder<FridgeChatApplyTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(FridgeChatApply.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue> get table => FridgeChatApply.t;
}

class FridgeChatApplyRepository {
  const FridgeChatApplyRepository._();

  final attachRow = const FridgeChatApplyAttachRowRepository._();

  /// Returns a list of [FridgeChatApply]s matching the given query parameters.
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
  Future<List<FridgeChatApply>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FridgeChatApplyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FridgeChatApplyTable>? orderBy,
    _is.OrderByListBuilder<FridgeChatApplyTable>? orderByList,
    _is.Transaction? transaction,
    FridgeChatApplyInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<FridgeChatApply>(
      where: where?.call(FridgeChatApply.t),
      orderBy: orderBy?.call(FridgeChatApply.t),
      orderByList: orderByList?.call(FridgeChatApply.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [FridgeChatApply] matching the given query parameters.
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
  Future<FridgeChatApply?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FridgeChatApplyTable>? where,
    int? offset,
    _is.OrderByBuilder<FridgeChatApplyTable>? orderBy,
    _is.OrderByListBuilder<FridgeChatApplyTable>? orderByList,
    _is.Transaction? transaction,
    FridgeChatApplyInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<FridgeChatApply>(
      where: where?.call(FridgeChatApply.t),
      orderBy: orderBy?.call(FridgeChatApply.t),
      orderByList: orderByList?.call(FridgeChatApply.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [FridgeChatApply] by its [id] or null if no such row exists.
  Future<FridgeChatApply?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    FridgeChatApplyInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<FridgeChatApply>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [FridgeChatApply]s in the list and returns the inserted rows.
  ///
  /// The returned [FridgeChatApply]s will have their `id` fields set.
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
  Future<List<FridgeChatApply>> insert(
    _is.DatabaseSession session,
    List<FridgeChatApply> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<FridgeChatApply>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [FridgeChatApply] and returns the inserted row.
  ///
  /// The returned [FridgeChatApply] will have its `id` field set.
  Future<FridgeChatApply> insertRow(
    _is.DatabaseSession session,
    FridgeChatApply row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<FridgeChatApply>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [FridgeChatApply]s in the list and returns the resulting rows.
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
  /// The returned [FridgeChatApply]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FridgeChatApply>> upsert(
    _is.DatabaseSession session,
    List<FridgeChatApply> rows, {
    required _is.ColumnSelections<FridgeChatApplyTable> conflictColumns,
    _is.ColumnSelections<FridgeChatApplyTable>? updateColumns,
    _is.WhereExpressionBuilder<FridgeChatApplyTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<FridgeChatApply>(
      rows,
      conflictColumns: conflictColumns(FridgeChatApply.t),
      updateColumns: updateColumns?.call(FridgeChatApply.t),
      updateWhere: updateWhere?.call(FridgeChatApply.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [FridgeChatApply] and returns the resulting row.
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
  /// The returned [FridgeChatApply] will have its `id` field set.
  Future<FridgeChatApply?> upsertRow(
    _is.DatabaseSession session,
    FridgeChatApply row, {
    required _is.ColumnSelections<FridgeChatApplyTable> conflictColumns,
    _is.ColumnSelections<FridgeChatApplyTable>? updateColumns,
    _is.WhereExpressionBuilder<FridgeChatApplyTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<FridgeChatApply>(
      row,
      conflictColumns: conflictColumns(FridgeChatApply.t),
      updateColumns: updateColumns?.call(FridgeChatApply.t),
      updateWhere: updateWhere?.call(FridgeChatApply.t),
      transaction: transaction,
    );
  }

  /// Updates all [FridgeChatApply]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FridgeChatApply>> update(
    _is.DatabaseSession session,
    List<FridgeChatApply> rows, {
    _is.ColumnSelections<FridgeChatApplyTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<FridgeChatApply>(
      rows,
      columns: columns?.call(FridgeChatApply.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [FridgeChatApply]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<FridgeChatApply> updateRow(
    _is.DatabaseSession session,
    FridgeChatApply row, {
    _is.ColumnSelections<FridgeChatApplyTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<FridgeChatApply>(
      row,
      columns: columns?.call(FridgeChatApply.t),
      transaction: transaction,
    );
  }

  /// Updates a single [FridgeChatApply] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<FridgeChatApply?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<FridgeChatApplyUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<FridgeChatApply>(
      id,
      columnValues: columnValues(FridgeChatApply.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [FridgeChatApply]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FridgeChatApply>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<FridgeChatApplyUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<FridgeChatApplyTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FridgeChatApplyTable>? orderBy,
    _is.OrderByListBuilder<FridgeChatApplyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<FridgeChatApply>(
      columnValues: columnValues(FridgeChatApply.t.updateTable),
      where: where(FridgeChatApply.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FridgeChatApply.t),
      orderByList: orderByList?.call(FridgeChatApply.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [FridgeChatApply]s in the list and returns the deleted rows.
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
  Future<List<FridgeChatApply>> delete(
    _is.DatabaseSession session,
    List<FridgeChatApply> rows, {
    _is.OrderByBuilder<FridgeChatApplyTable>? orderBy,
    _is.OrderByListBuilder<FridgeChatApplyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<FridgeChatApply>(
      rows,
      orderBy: orderBy?.call(FridgeChatApply.t),
      orderByList: orderByList?.call(FridgeChatApply.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [FridgeChatApply].
  Future<FridgeChatApply> deleteRow(
    _is.DatabaseSession session,
    FridgeChatApply row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<FridgeChatApply>(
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
  Future<List<FridgeChatApply>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FridgeChatApplyTable> where,
    _is.OrderByBuilder<FridgeChatApplyTable>? orderBy,
    _is.OrderByListBuilder<FridgeChatApplyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<FridgeChatApply>(
      where: where(FridgeChatApply.t),
      orderBy: orderBy?.call(FridgeChatApply.t),
      orderByList: orderByList?.call(FridgeChatApply.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FridgeChatApplyTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<FridgeChatApply>(
      where: where?.call(FridgeChatApply.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [FridgeChatApply] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FridgeChatApplyTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<FridgeChatApply>(
      where: where(FridgeChatApply.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class FridgeChatApplyAttachRowRepository {
  const FridgeChatApplyAttachRowRepository._();

  /// Creates a relation between the given [FridgeChatApply] and [AppUser]
  /// by setting the [FridgeChatApply]'s foreign key `appUserId` to refer to the [AppUser].
  Future<void> appUser(
    _is.DatabaseSession session,
    FridgeChatApply fridgeChatApply,
    _idvj5ju0.AppUser appUser, {
    _is.Transaction? transaction,
  }) async {
    if (fridgeChatApply.id == null) {
      throw ArgumentError.notNull('fridgeChatApply.id');
    }
    if (appUser.id == null) {
      throw ArgumentError.notNull('appUser.id');
    }

    var $fridgeChatApply = fridgeChatApply.copyWith(appUserId: appUser.id);
    await session.db.updateRow<FridgeChatApply>(
      $fridgeChatApply,
      columns: [FridgeChatApply.t.appUserId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [FridgeChatApply] and [FamilyGroup]
  /// by setting the [FridgeChatApply]'s foreign key `familyId` to refer to the [FamilyGroup].
  Future<void> family(
    _is.DatabaseSession session,
    FridgeChatApply fridgeChatApply,
    _iysz9p84.FamilyGroup family, {
    _is.Transaction? transaction,
  }) async {
    if (fridgeChatApply.id == null) {
      throw ArgumentError.notNull('fridgeChatApply.id');
    }
    if (family.id == null) {
      throw ArgumentError.notNull('family.id');
    }

    var $fridgeChatApply = fridgeChatApply.copyWith(familyId: family.id);
    await session.db.updateRow<FridgeChatApply>(
      $fridgeChatApply,
      columns: [FridgeChatApply.t.familyId],
      transaction: transaction,
    );
  }
}
