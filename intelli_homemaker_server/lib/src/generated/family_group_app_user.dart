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
import 'family_group.dart' as _i7t9z3g1;

abstract class FamilyGroupAppUser
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  FamilyGroupAppUser._({
    this.id,
    required this.familyGroupId,
    this.familyGroup,
    required this.appUserId,
    this.appUser,
    this.createdAt,
    this.displayName,
    this.userName,
    this.email,
  });

  factory FamilyGroupAppUser({
    _is.UuidValue? id,
    required _is.UuidValue familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    DateTime? createdAt,
    String? displayName,
    String? userName,
    String? email,
  }) = _FamilyGroupAppUserImpl;

  factory FamilyGroupAppUser.fromJson(Map<String, dynamic> jsonSerialization) {
    return FamilyGroupAppUser(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      familyGroupId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['familyGroupId'],
      ),
      familyGroup: jsonSerialization['familyGroup'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_i7t9z3g1.FamilyGroup>(
              jsonSerialization['familyGroup'],
            ),
      appUserId: jsonSerialization['appUserId'] as int,
      appUser: jsonSerialization['appUser'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['appUser'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      displayName: jsonSerialization['displayName'] as String?,
      userName: jsonSerialization['userName'] as String?,
      email: jsonSerialization['email'] as String?,
    );
  }

  static final t = FamilyGroupAppUserTable();

  static const db = FamilyGroupAppUserRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue familyGroupId;

  _i7t9z3g1.FamilyGroup? familyGroup;

  int appUserId;

  _i2j2xfrn.AppUser? appUser;

  DateTime? createdAt;

  String? displayName;

  String? userName;

  String? email;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [FamilyGroupAppUser]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  FamilyGroupAppUser copyWith({
    _is.UuidValue? id,
    _is.UuidValue? familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    int? appUserId,
    _i2j2xfrn.AppUser? appUser,
    DateTime? createdAt,
    String? displayName,
    String? userName,
    String? email,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FamilyGroupAppUser',
      if (id != null) 'id': id?.toJson(),
      'familyGroupId': familyGroupId.toJson(),
      if (familyGroup != null) 'familyGroup': familyGroup?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
      if (displayName != null) 'displayName': displayName,
      if (userName != null) 'userName': userName,
      if (email != null) 'email': email,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FamilyGroupAppUser',
      if (id != null) 'id': id?.toJson(),
      'familyGroupId': familyGroupId.toJson(),
      if (familyGroup != null) 'familyGroup': familyGroup?.toJsonForProtocol(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJsonForProtocol(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
      if (displayName != null) 'displayName': displayName,
      if (userName != null) 'userName': userName,
      if (email != null) 'email': email,
    };
  }

  static FamilyGroupAppUserInclude include({
    _i7t9z3g1.FamilyGroupInclude? familyGroup,
    _i2j2xfrn.AppUserInclude? appUser,
  }) {
    return FamilyGroupAppUserInclude._(
      familyGroup: familyGroup,
      appUser: appUser,
    );
  }

  static FamilyGroupAppUserIncludeList includeList({
    _is.WhereExpressionBuilder<FamilyGroupAppUserTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FamilyGroupAppUserTable>? orderBy,
    _is.OrderByListBuilder<FamilyGroupAppUserTable>? orderByList,
    FamilyGroupAppUserInclude? include,
  }) {
    return FamilyGroupAppUserIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FamilyGroupAppUser.t),
      orderByList: orderByList?.call(FamilyGroupAppUser.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FamilyGroupAppUserImpl extends FamilyGroupAppUser {
  _FamilyGroupAppUserImpl({
    _is.UuidValue? id,
    required _is.UuidValue familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    DateTime? createdAt,
    String? displayName,
    String? userName,
    String? email,
  }) : super._(
         id: id,
         familyGroupId: familyGroupId,
         familyGroup: familyGroup,
         appUserId: appUserId,
         appUser: appUser,
         createdAt: createdAt,
         displayName: displayName,
         userName: userName,
         email: email,
       );

  /// Returns a shallow copy of this [FamilyGroupAppUser]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  FamilyGroupAppUser copyWith({
    Object? id = _Undefined,
    _is.UuidValue? familyGroupId,
    Object? familyGroup = _Undefined,
    int? appUserId,
    Object? appUser = _Undefined,
    Object? createdAt = _Undefined,
    Object? displayName = _Undefined,
    Object? userName = _Undefined,
    Object? email = _Undefined,
  }) {
    return FamilyGroupAppUser(
      id: id is _is.UuidValue? ? id : this.id,
      familyGroupId: familyGroupId ?? this.familyGroupId,
      familyGroup: familyGroup is _i7t9z3g1.FamilyGroup?
          ? familyGroup
          : this.familyGroup?.copyWith(),
      appUserId: appUserId ?? this.appUserId,
      appUser: appUser is _i2j2xfrn.AppUser?
          ? appUser
          : this.appUser?.copyWith(),
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
      displayName: displayName is String? ? displayName : this.displayName,
      userName: userName is String? ? userName : this.userName,
      email: email is String? ? email : this.email,
    );
  }
}

class FamilyGroupAppUserUpdateTable
    extends _is.UpdateTable<FamilyGroupAppUserTable> {
  FamilyGroupAppUserUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> familyGroupId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.familyGroupId,
    value,
  );

  _is.ColumnValue<int, int> appUserId(int value) => _is.ColumnValue(
    table.appUserId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime? value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class FamilyGroupAppUserTable extends _is.Table<_is.UuidValue?> {
  FamilyGroupAppUserTable({super.tableRelation})
    : super(tableName: 'family_group_app_user') {
    updateTable = FamilyGroupAppUserUpdateTable(this);
    familyGroupId = _is.ColumnUuid(
      'familyGroupId',
      this,
    );
    appUserId = _is.ColumnInt(
      'appUserId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final FamilyGroupAppUserUpdateTable updateTable;

  late final _is.ColumnUuid familyGroupId;

  _i7t9z3g1.FamilyGroupTable? _familyGroup;

  late final _is.ColumnInt appUserId;

  _i2j2xfrn.AppUserTable? _appUser;

  late final _is.ColumnDateTime createdAt;

  _i7t9z3g1.FamilyGroupTable get familyGroup {
    if (_familyGroup != null) return _familyGroup!;
    _familyGroup = _is.createRelationTable(
      relationFieldName: 'familyGroup',
      field: FamilyGroupAppUser.t.familyGroupId,
      foreignField: _i7t9z3g1.FamilyGroup.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i7t9z3g1.FamilyGroupTable(tableRelation: foreignTableRelation),
    );
    return _familyGroup!;
  }

  _i2j2xfrn.AppUserTable get appUser {
    if (_appUser != null) return _appUser!;
    _appUser = _is.createRelationTable(
      relationFieldName: 'appUser',
      field: FamilyGroupAppUser.t.appUserId,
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
    familyGroupId,
    appUserId,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'familyGroup') {
      return familyGroup;
    }
    if (relationField == 'appUser') {
      return appUser;
    }
    return null;
  }
}

class FamilyGroupAppUserInclude extends _is.IncludeObject {
  FamilyGroupAppUserInclude._({
    _i7t9z3g1.FamilyGroupInclude? familyGroup,
    _i2j2xfrn.AppUserInclude? appUser,
  }) {
    _familyGroup = familyGroup;
    _appUser = appUser;
  }

  _i7t9z3g1.FamilyGroupInclude? _familyGroup;

  _i2j2xfrn.AppUserInclude? _appUser;

  @override
  Map<String, _is.Include?> get includes => {
    'familyGroup': _familyGroup,
    'appUser': _appUser,
  };

  @override
  _is.Table<_is.UuidValue?> get table => FamilyGroupAppUser.t;
}

class FamilyGroupAppUserIncludeList extends _is.IncludeList {
  FamilyGroupAppUserIncludeList._({
    _is.WhereExpressionBuilder<FamilyGroupAppUserTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(FamilyGroupAppUser.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => FamilyGroupAppUser.t;
}

class FamilyGroupAppUserRepository {
  const FamilyGroupAppUserRepository._();

  final attachRow = const FamilyGroupAppUserAttachRowRepository._();

  /// Returns a list of [FamilyGroupAppUser]s matching the given query parameters.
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
  Future<List<FamilyGroupAppUser>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FamilyGroupAppUserTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FamilyGroupAppUserTable>? orderBy,
    _is.OrderByListBuilder<FamilyGroupAppUserTable>? orderByList,
    _is.Transaction? transaction,
    FamilyGroupAppUserInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<FamilyGroupAppUser>(
      where: where?.call(FamilyGroupAppUser.t),
      orderBy: orderBy?.call(FamilyGroupAppUser.t),
      orderByList: orderByList?.call(FamilyGroupAppUser.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [FamilyGroupAppUser] matching the given query parameters.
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
  Future<FamilyGroupAppUser?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FamilyGroupAppUserTable>? where,
    int? offset,
    _is.OrderByBuilder<FamilyGroupAppUserTable>? orderBy,
    _is.OrderByListBuilder<FamilyGroupAppUserTable>? orderByList,
    _is.Transaction? transaction,
    FamilyGroupAppUserInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<FamilyGroupAppUser>(
      where: where?.call(FamilyGroupAppUser.t),
      orderBy: orderBy?.call(FamilyGroupAppUser.t),
      orderByList: orderByList?.call(FamilyGroupAppUser.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [FamilyGroupAppUser] by its [id] or null if no such row exists.
  Future<FamilyGroupAppUser?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    FamilyGroupAppUserInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<FamilyGroupAppUser>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [FamilyGroupAppUser]s in the list and returns the inserted rows.
  ///
  /// The returned [FamilyGroupAppUser]s will have their `id` fields set.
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
  Future<List<FamilyGroupAppUser>> insert(
    _is.DatabaseSession session,
    List<FamilyGroupAppUser> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<FamilyGroupAppUser>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [FamilyGroupAppUser] and returns the inserted row.
  ///
  /// The returned [FamilyGroupAppUser] will have its `id` field set.
  Future<FamilyGroupAppUser> insertRow(
    _is.DatabaseSession session,
    FamilyGroupAppUser row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<FamilyGroupAppUser>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [FamilyGroupAppUser]s in the list and returns the resulting rows.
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
  /// The returned [FamilyGroupAppUser]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FamilyGroupAppUser>> upsert(
    _is.DatabaseSession session,
    List<FamilyGroupAppUser> rows, {
    required _is.ColumnSelections<FamilyGroupAppUserTable> conflictColumns,
    _is.ColumnSelections<FamilyGroupAppUserTable>? updateColumns,
    _is.WhereExpressionBuilder<FamilyGroupAppUserTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<FamilyGroupAppUser>(
      rows,
      conflictColumns: conflictColumns(FamilyGroupAppUser.t),
      updateColumns: updateColumns?.call(FamilyGroupAppUser.t),
      updateWhere: updateWhere?.call(FamilyGroupAppUser.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [FamilyGroupAppUser] and returns the resulting row.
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
  /// The returned [FamilyGroupAppUser] will have its `id` field set.
  Future<FamilyGroupAppUser?> upsertRow(
    _is.DatabaseSession session,
    FamilyGroupAppUser row, {
    required _is.ColumnSelections<FamilyGroupAppUserTable> conflictColumns,
    _is.ColumnSelections<FamilyGroupAppUserTable>? updateColumns,
    _is.WhereExpressionBuilder<FamilyGroupAppUserTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<FamilyGroupAppUser>(
      row,
      conflictColumns: conflictColumns(FamilyGroupAppUser.t),
      updateColumns: updateColumns?.call(FamilyGroupAppUser.t),
      updateWhere: updateWhere?.call(FamilyGroupAppUser.t),
      transaction: transaction,
    );
  }

  /// Updates all [FamilyGroupAppUser]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FamilyGroupAppUser>> update(
    _is.DatabaseSession session,
    List<FamilyGroupAppUser> rows, {
    _is.ColumnSelections<FamilyGroupAppUserTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<FamilyGroupAppUser>(
      rows,
      columns: columns?.call(FamilyGroupAppUser.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [FamilyGroupAppUser]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<FamilyGroupAppUser> updateRow(
    _is.DatabaseSession session,
    FamilyGroupAppUser row, {
    _is.ColumnSelections<FamilyGroupAppUserTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<FamilyGroupAppUser>(
      row,
      columns: columns?.call(FamilyGroupAppUser.t),
      transaction: transaction,
    );
  }

  /// Updates a single [FamilyGroupAppUser] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<FamilyGroupAppUser?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<FamilyGroupAppUserUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<FamilyGroupAppUser>(
      id,
      columnValues: columnValues(FamilyGroupAppUser.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [FamilyGroupAppUser]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FamilyGroupAppUser>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<FamilyGroupAppUserUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<FamilyGroupAppUserTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FamilyGroupAppUserTable>? orderBy,
    _is.OrderByListBuilder<FamilyGroupAppUserTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<FamilyGroupAppUser>(
      columnValues: columnValues(FamilyGroupAppUser.t.updateTable),
      where: where(FamilyGroupAppUser.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FamilyGroupAppUser.t),
      orderByList: orderByList?.call(FamilyGroupAppUser.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [FamilyGroupAppUser]s in the list and returns the deleted rows.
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
  Future<List<FamilyGroupAppUser>> delete(
    _is.DatabaseSession session,
    List<FamilyGroupAppUser> rows, {
    _is.OrderByBuilder<FamilyGroupAppUserTable>? orderBy,
    _is.OrderByListBuilder<FamilyGroupAppUserTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<FamilyGroupAppUser>(
      rows,
      orderBy: orderBy?.call(FamilyGroupAppUser.t),
      orderByList: orderByList?.call(FamilyGroupAppUser.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [FamilyGroupAppUser].
  Future<FamilyGroupAppUser> deleteRow(
    _is.DatabaseSession session,
    FamilyGroupAppUser row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<FamilyGroupAppUser>(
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
  Future<List<FamilyGroupAppUser>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FamilyGroupAppUserTable> where,
    _is.OrderByBuilder<FamilyGroupAppUserTable>? orderBy,
    _is.OrderByListBuilder<FamilyGroupAppUserTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<FamilyGroupAppUser>(
      where: where(FamilyGroupAppUser.t),
      orderBy: orderBy?.call(FamilyGroupAppUser.t),
      orderByList: orderByList?.call(FamilyGroupAppUser.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FamilyGroupAppUserTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<FamilyGroupAppUser>(
      where: where?.call(FamilyGroupAppUser.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [FamilyGroupAppUser] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FamilyGroupAppUserTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<FamilyGroupAppUser>(
      where: where(FamilyGroupAppUser.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class FamilyGroupAppUserAttachRowRepository {
  const FamilyGroupAppUserAttachRowRepository._();

  /// Creates a relation between the given [FamilyGroupAppUser] and [FamilyGroup]
  /// by setting the [FamilyGroupAppUser]'s foreign key `familyGroupId` to refer to the [FamilyGroup].
  Future<void> familyGroup(
    _is.DatabaseSession session,
    FamilyGroupAppUser familyGroupAppUser,
    _i7t9z3g1.FamilyGroup familyGroup, {
    _is.Transaction? transaction,
  }) async {
    if (familyGroupAppUser.id == null) {
      throw ArgumentError.notNull('familyGroupAppUser.id');
    }
    if (familyGroup.id == null) {
      throw ArgumentError.notNull('familyGroup.id');
    }

    var $familyGroupAppUser = familyGroupAppUser.copyWith(
      familyGroupId: familyGroup.id,
    );
    await session.db.updateRow<FamilyGroupAppUser>(
      $familyGroupAppUser,
      columns: [FamilyGroupAppUser.t.familyGroupId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [FamilyGroupAppUser] and [AppUser]
  /// by setting the [FamilyGroupAppUser]'s foreign key `appUserId` to refer to the [AppUser].
  Future<void> appUser(
    _is.DatabaseSession session,
    FamilyGroupAppUser familyGroupAppUser,
    _i2j2xfrn.AppUser appUser, {
    _is.Transaction? transaction,
  }) async {
    if (familyGroupAppUser.id == null) {
      throw ArgumentError.notNull('familyGroupAppUser.id');
    }
    if (appUser.id == null) {
      throw ArgumentError.notNull('appUser.id');
    }

    var $familyGroupAppUser = familyGroupAppUser.copyWith(
      appUserId: appUser.id,
    );
    await session.db.updateRow<FamilyGroupAppUser>(
      $familyGroupAppUser,
      columns: [FamilyGroupAppUser.t.appUserId],
      transaction: transaction,
    );
  }
}
