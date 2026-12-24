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

abstract class AiConsent
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  AiConsent._({
    this.id,
    required this.appUserId,
    this.appUser,
    required this.version,
    required this.consentedAt,
    this.revokedAt,
    String? recipientId,
  }) : recipientId = recipientId ?? 'gemini';

  factory AiConsent({
    _is.UuidValue? id,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    required int version,
    required DateTime consentedAt,
    DateTime? revokedAt,
    String? recipientId,
  }) = _AiConsentImpl;

  factory AiConsent.fromJson(Map<String, dynamic> jsonSerialization) {
    return AiConsent(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      appUserId: jsonSerialization['appUserId'] as int,
      appUser: jsonSerialization['appUser'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['appUser'],
            ),
      version: jsonSerialization['version'] as int,
      consentedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['consentedAt'],
      ),
      revokedAt: jsonSerialization['revokedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['revokedAt']),
      recipientId: jsonSerialization['recipientId'] as String?,
    );
  }

  static final t = AiConsentTable();

  static const db = AiConsentRepository._();

  @override
  _is.UuidValue? id;

  int appUserId;

  _i2j2xfrn.AppUser? appUser;

  int version;

  DateTime consentedAt;

  DateTime? revokedAt;

  String recipientId;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [AiConsent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AiConsent copyWith({
    _is.UuidValue? id,
    int? appUserId,
    _i2j2xfrn.AppUser? appUser,
    int? version,
    DateTime? consentedAt,
    DateTime? revokedAt,
    String? recipientId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AiConsent',
      if (id != null) 'id': id?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJson(),
      'version': version,
      'consentedAt': consentedAt.toJson(),
      if (revokedAt != null) 'revokedAt': revokedAt?.toJson(),
      'recipientId': recipientId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AiConsent',
      if (id != null) 'id': id?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJsonForProtocol(),
      'version': version,
      'consentedAt': consentedAt.toJson(),
      if (revokedAt != null) 'revokedAt': revokedAt?.toJson(),
      'recipientId': recipientId,
    };
  }

  static AiConsentInclude include({_i2j2xfrn.AppUserInclude? appUser}) {
    return AiConsentInclude._(appUser: appUser);
  }

  static AiConsentIncludeList includeList({
    _is.WhereExpressionBuilder<AiConsentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AiConsentTable>? orderBy,
    _is.OrderByListBuilder<AiConsentTable>? orderByList,
    AiConsentInclude? include,
  }) {
    return AiConsentIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AiConsent.t),
      orderByList: orderByList?.call(AiConsent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AiConsentImpl extends AiConsent {
  _AiConsentImpl({
    _is.UuidValue? id,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    required int version,
    required DateTime consentedAt,
    DateTime? revokedAt,
    String? recipientId,
  }) : super._(
         id: id,
         appUserId: appUserId,
         appUser: appUser,
         version: version,
         consentedAt: consentedAt,
         revokedAt: revokedAt,
         recipientId: recipientId,
       );

  /// Returns a shallow copy of this [AiConsent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AiConsent copyWith({
    Object? id = _Undefined,
    int? appUserId,
    Object? appUser = _Undefined,
    int? version,
    DateTime? consentedAt,
    Object? revokedAt = _Undefined,
    String? recipientId,
  }) {
    return AiConsent(
      id: id is _is.UuidValue? ? id : this.id,
      appUserId: appUserId ?? this.appUserId,
      appUser: appUser is _i2j2xfrn.AppUser?
          ? appUser
          : this.appUser?.copyWith(),
      version: version ?? this.version,
      consentedAt: consentedAt ?? this.consentedAt,
      revokedAt: revokedAt is DateTime? ? revokedAt : this.revokedAt,
      recipientId: recipientId ?? this.recipientId,
    );
  }
}

class AiConsentUpdateTable extends _is.UpdateTable<AiConsentTable> {
  AiConsentUpdateTable(super.table);

  _is.ColumnValue<int, int> appUserId(int value) => _is.ColumnValue(
    table.appUserId,
    value,
  );

  _is.ColumnValue<int, int> version(int value) => _is.ColumnValue(
    table.version,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> consentedAt(DateTime value) =>
      _is.ColumnValue(
        table.consentedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> revokedAt(DateTime? value) =>
      _is.ColumnValue(
        table.revokedAt,
        value,
      );

  _is.ColumnValue<String, String> recipientId(String value) => _is.ColumnValue(
    table.recipientId,
    value,
  );
}

class AiConsentTable extends _is.Table<_is.UuidValue?> {
  AiConsentTable({super.tableRelation}) : super(tableName: 'ai_consent') {
    updateTable = AiConsentUpdateTable(this);
    appUserId = _is.ColumnInt(
      'appUserId',
      this,
    );
    version = _is.ColumnInt(
      'version',
      this,
    );
    consentedAt = _is.ColumnDateTime(
      'consentedAt',
      this,
    );
    revokedAt = _is.ColumnDateTime(
      'revokedAt',
      this,
    );
    recipientId = _is.ColumnString(
      'recipientId',
      this,
      hasDefault: true,
    );
  }

  late final AiConsentUpdateTable updateTable;

  late final _is.ColumnInt appUserId;

  _i2j2xfrn.AppUserTable? _appUser;

  late final _is.ColumnInt version;

  late final _is.ColumnDateTime consentedAt;

  late final _is.ColumnDateTime revokedAt;

  late final _is.ColumnString recipientId;

  _i2j2xfrn.AppUserTable get appUser {
    if (_appUser != null) return _appUser!;
    _appUser = _is.createRelationTable(
      relationFieldName: 'appUser',
      field: AiConsent.t.appUserId,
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
    version,
    consentedAt,
    revokedAt,
    recipientId,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'appUser') {
      return appUser;
    }
    return null;
  }
}

class AiConsentInclude extends _is.IncludeObject {
  AiConsentInclude._({_i2j2xfrn.AppUserInclude? appUser}) {
    _appUser = appUser;
  }

  _i2j2xfrn.AppUserInclude? _appUser;

  @override
  Map<String, _is.Include?> get includes => {'appUser': _appUser};

  @override
  _is.Table<_is.UuidValue?> get table => AiConsent.t;
}

class AiConsentIncludeList extends _is.IncludeList {
  AiConsentIncludeList._({
    _is.WhereExpressionBuilder<AiConsentTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AiConsent.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => AiConsent.t;
}

class AiConsentRepository {
  const AiConsentRepository._();

  final attachRow = const AiConsentAttachRowRepository._();

  /// Returns a list of [AiConsent]s matching the given query parameters.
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
  Future<List<AiConsent>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AiConsentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AiConsentTable>? orderBy,
    _is.OrderByListBuilder<AiConsentTable>? orderByList,
    _is.Transaction? transaction,
    AiConsentInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AiConsent>(
      where: where?.call(AiConsent.t),
      orderBy: orderBy?.call(AiConsent.t),
      orderByList: orderByList?.call(AiConsent.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [AiConsent] matching the given query parameters.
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
  Future<AiConsent?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AiConsentTable>? where,
    int? offset,
    _is.OrderByBuilder<AiConsentTable>? orderBy,
    _is.OrderByListBuilder<AiConsentTable>? orderByList,
    _is.Transaction? transaction,
    AiConsentInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AiConsent>(
      where: where?.call(AiConsent.t),
      orderBy: orderBy?.call(AiConsent.t),
      orderByList: orderByList?.call(AiConsent.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AiConsent] by its [id] or null if no such row exists.
  Future<AiConsent?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    AiConsentInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AiConsent>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AiConsent]s in the list and returns the inserted rows.
  ///
  /// The returned [AiConsent]s will have their `id` fields set.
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
  Future<List<AiConsent>> insert(
    _is.DatabaseSession session,
    List<AiConsent> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AiConsent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AiConsent] and returns the inserted row.
  ///
  /// The returned [AiConsent] will have its `id` field set.
  Future<AiConsent> insertRow(
    _is.DatabaseSession session,
    AiConsent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AiConsent>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AiConsent]s in the list and returns the resulting rows.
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
  /// The returned [AiConsent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AiConsent>> upsert(
    _is.DatabaseSession session,
    List<AiConsent> rows, {
    required _is.ColumnSelections<AiConsentTable> conflictColumns,
    _is.ColumnSelections<AiConsentTable>? updateColumns,
    _is.WhereExpressionBuilder<AiConsentTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AiConsent>(
      rows,
      conflictColumns: conflictColumns(AiConsent.t),
      updateColumns: updateColumns?.call(AiConsent.t),
      updateWhere: updateWhere?.call(AiConsent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AiConsent] and returns the resulting row.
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
  /// The returned [AiConsent] will have its `id` field set.
  Future<AiConsent?> upsertRow(
    _is.DatabaseSession session,
    AiConsent row, {
    required _is.ColumnSelections<AiConsentTable> conflictColumns,
    _is.ColumnSelections<AiConsentTable>? updateColumns,
    _is.WhereExpressionBuilder<AiConsentTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AiConsent>(
      row,
      conflictColumns: conflictColumns(AiConsent.t),
      updateColumns: updateColumns?.call(AiConsent.t),
      updateWhere: updateWhere?.call(AiConsent.t),
      transaction: transaction,
    );
  }

  /// Updates all [AiConsent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AiConsent>> update(
    _is.DatabaseSession session,
    List<AiConsent> rows, {
    _is.ColumnSelections<AiConsentTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AiConsent>(
      rows,
      columns: columns?.call(AiConsent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AiConsent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AiConsent> updateRow(
    _is.DatabaseSession session,
    AiConsent row, {
    _is.ColumnSelections<AiConsentTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AiConsent>(
      row,
      columns: columns?.call(AiConsent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AiConsent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AiConsent?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<AiConsentUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AiConsent>(
      id,
      columnValues: columnValues(AiConsent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AiConsent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AiConsent>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AiConsentUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<AiConsentTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AiConsentTable>? orderBy,
    _is.OrderByListBuilder<AiConsentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AiConsent>(
      columnValues: columnValues(AiConsent.t.updateTable),
      where: where(AiConsent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AiConsent.t),
      orderByList: orderByList?.call(AiConsent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AiConsent]s in the list and returns the deleted rows.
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
  Future<List<AiConsent>> delete(
    _is.DatabaseSession session,
    List<AiConsent> rows, {
    _is.OrderByBuilder<AiConsentTable>? orderBy,
    _is.OrderByListBuilder<AiConsentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AiConsent>(
      rows,
      orderBy: orderBy?.call(AiConsent.t),
      orderByList: orderByList?.call(AiConsent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AiConsent].
  Future<AiConsent> deleteRow(
    _is.DatabaseSession session,
    AiConsent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AiConsent>(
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
  Future<List<AiConsent>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AiConsentTable> where,
    _is.OrderByBuilder<AiConsentTable>? orderBy,
    _is.OrderByListBuilder<AiConsentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AiConsent>(
      where: where(AiConsent.t),
      orderBy: orderBy?.call(AiConsent.t),
      orderByList: orderByList?.call(AiConsent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AiConsentTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AiConsent>(
      where: where?.call(AiConsent.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AiConsent] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AiConsentTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AiConsent>(
      where: where(AiConsent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class AiConsentAttachRowRepository {
  const AiConsentAttachRowRepository._();

  /// Creates a relation between the given [AiConsent] and [AppUser]
  /// by setting the [AiConsent]'s foreign key `appUserId` to refer to the [AppUser].
  Future<void> appUser(
    _is.DatabaseSession session,
    AiConsent aiConsent,
    _i2j2xfrn.AppUser appUser, {
    _is.Transaction? transaction,
  }) async {
    if (aiConsent.id == null) {
      throw ArgumentError.notNull('aiConsent.id');
    }
    if (appUser.id == null) {
      throw ArgumentError.notNull('appUser.id');
    }

    var $aiConsent = aiConsent.copyWith(appUserId: appUser.id);
    await session.db.updateRow<AiConsent>(
      $aiConsent,
      columns: [AiConsent.t.appUserId],
      transaction: transaction,
    );
  }
}
