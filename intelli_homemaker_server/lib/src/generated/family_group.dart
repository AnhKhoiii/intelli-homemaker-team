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

abstract class FamilyGroup
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  FamilyGroup._({
    this.id,
    this.name,
    required this.createById,
    this.createBy,
    this.createdAt,
  });

  factory FamilyGroup({
    _is.UuidValue? id,
    String? name,
    required int createById,
    _i2j2xfrn.AppUser? createBy,
    DateTime? createdAt,
  }) = _FamilyGroupImpl;

  factory FamilyGroup.fromJson(Map<String, dynamic> jsonSerialization) {
    return FamilyGroup(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String?,
      createById: jsonSerialization['createById'] as int,
      createBy: jsonSerialization['createBy'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['createBy'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = FamilyGroupTable();

  static const db = FamilyGroupRepository._();

  @override
  _is.UuidValue? id;

  String? name;

  int createById;

  _i2j2xfrn.AppUser? createBy;

  DateTime? createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [FamilyGroup]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  FamilyGroup copyWith({
    _is.UuidValue? id,
    String? name,
    int? createById,
    _i2j2xfrn.AppUser? createBy,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FamilyGroup',
      if (id != null) 'id': id?.toJson(),
      if (name != null) 'name': name,
      'createById': createById,
      if (createBy != null) 'createBy': createBy?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FamilyGroup',
      if (id != null) 'id': id?.toJson(),
      if (name != null) 'name': name,
      'createById': createById,
      if (createBy != null) 'createBy': createBy?.toJsonForProtocol(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  static FamilyGroupInclude include({_i2j2xfrn.AppUserInclude? createBy}) {
    return FamilyGroupInclude._(createBy: createBy);
  }

  static FamilyGroupIncludeList includeList({
    _is.WhereExpressionBuilder<FamilyGroupTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FamilyGroupTable>? orderBy,
    _is.OrderByListBuilder<FamilyGroupTable>? orderByList,
    FamilyGroupInclude? include,
  }) {
    return FamilyGroupIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FamilyGroup.t),
      orderByList: orderByList?.call(FamilyGroup.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FamilyGroupImpl extends FamilyGroup {
  _FamilyGroupImpl({
    _is.UuidValue? id,
    String? name,
    required int createById,
    _i2j2xfrn.AppUser? createBy,
    DateTime? createdAt,
  }) : super._(
         id: id,
         name: name,
         createById: createById,
         createBy: createBy,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [FamilyGroup]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  FamilyGroup copyWith({
    Object? id = _Undefined,
    Object? name = _Undefined,
    int? createById,
    Object? createBy = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return FamilyGroup(
      id: id is _is.UuidValue? ? id : this.id,
      name: name is String? ? name : this.name,
      createById: createById ?? this.createById,
      createBy: createBy is _i2j2xfrn.AppUser?
          ? createBy
          : this.createBy?.copyWith(),
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}

class FamilyGroupUpdateTable extends _is.UpdateTable<FamilyGroupTable> {
  FamilyGroupUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String? value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<int, int> createById(int value) => _is.ColumnValue(
    table.createById,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime? value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class FamilyGroupTable extends _is.Table<_is.UuidValue?> {
  FamilyGroupTable({super.tableRelation}) : super(tableName: 'family_group') {
    updateTable = FamilyGroupUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
      hasDefault: true,
    );
    createById = _is.ColumnInt(
      'createById',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final FamilyGroupUpdateTable updateTable;

  late final _is.ColumnString name;

  late final _is.ColumnInt createById;

  _i2j2xfrn.AppUserTable? _createBy;

  late final _is.ColumnDateTime createdAt;

  _i2j2xfrn.AppUserTable get createBy {
    if (_createBy != null) return _createBy!;
    _createBy = _is.createRelationTable(
      relationFieldName: 'createBy',
      field: FamilyGroup.t.createById,
      foreignField: _i2j2xfrn.AppUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i2j2xfrn.AppUserTable(tableRelation: foreignTableRelation),
    );
    return _createBy!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    name,
    createById,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'createBy') {
      return createBy;
    }
    return null;
  }
}

class FamilyGroupInclude extends _is.IncludeObject {
  FamilyGroupInclude._({_i2j2xfrn.AppUserInclude? createBy}) {
    _createBy = createBy;
  }

  _i2j2xfrn.AppUserInclude? _createBy;

  @override
  Map<String, _is.Include?> get includes => {'createBy': _createBy};

  @override
  _is.Table<_is.UuidValue?> get table => FamilyGroup.t;
}

class FamilyGroupIncludeList extends _is.IncludeList {
  FamilyGroupIncludeList._({
    _is.WhereExpressionBuilder<FamilyGroupTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(FamilyGroup.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => FamilyGroup.t;
}

class FamilyGroupRepository {
  const FamilyGroupRepository._();

  final attachRow = const FamilyGroupAttachRowRepository._();

  /// Returns a list of [FamilyGroup]s matching the given query parameters.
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
  Future<List<FamilyGroup>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FamilyGroupTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FamilyGroupTable>? orderBy,
    _is.OrderByListBuilder<FamilyGroupTable>? orderByList,
    _is.Transaction? transaction,
    FamilyGroupInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<FamilyGroup>(
      where: where?.call(FamilyGroup.t),
      orderBy: orderBy?.call(FamilyGroup.t),
      orderByList: orderByList?.call(FamilyGroup.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [FamilyGroup] matching the given query parameters.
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
  Future<FamilyGroup?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FamilyGroupTable>? where,
    int? offset,
    _is.OrderByBuilder<FamilyGroupTable>? orderBy,
    _is.OrderByListBuilder<FamilyGroupTable>? orderByList,
    _is.Transaction? transaction,
    FamilyGroupInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<FamilyGroup>(
      where: where?.call(FamilyGroup.t),
      orderBy: orderBy?.call(FamilyGroup.t),
      orderByList: orderByList?.call(FamilyGroup.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [FamilyGroup] by its [id] or null if no such row exists.
  Future<FamilyGroup?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    FamilyGroupInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<FamilyGroup>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [FamilyGroup]s in the list and returns the inserted rows.
  ///
  /// The returned [FamilyGroup]s will have their `id` fields set.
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
  Future<List<FamilyGroup>> insert(
    _is.DatabaseSession session,
    List<FamilyGroup> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<FamilyGroup>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [FamilyGroup] and returns the inserted row.
  ///
  /// The returned [FamilyGroup] will have its `id` field set.
  Future<FamilyGroup> insertRow(
    _is.DatabaseSession session,
    FamilyGroup row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<FamilyGroup>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [FamilyGroup]s in the list and returns the resulting rows.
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
  /// The returned [FamilyGroup]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FamilyGroup>> upsert(
    _is.DatabaseSession session,
    List<FamilyGroup> rows, {
    required _is.ColumnSelections<FamilyGroupTable> conflictColumns,
    _is.ColumnSelections<FamilyGroupTable>? updateColumns,
    _is.WhereExpressionBuilder<FamilyGroupTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<FamilyGroup>(
      rows,
      conflictColumns: conflictColumns(FamilyGroup.t),
      updateColumns: updateColumns?.call(FamilyGroup.t),
      updateWhere: updateWhere?.call(FamilyGroup.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [FamilyGroup] and returns the resulting row.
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
  /// The returned [FamilyGroup] will have its `id` field set.
  Future<FamilyGroup?> upsertRow(
    _is.DatabaseSession session,
    FamilyGroup row, {
    required _is.ColumnSelections<FamilyGroupTable> conflictColumns,
    _is.ColumnSelections<FamilyGroupTable>? updateColumns,
    _is.WhereExpressionBuilder<FamilyGroupTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<FamilyGroup>(
      row,
      conflictColumns: conflictColumns(FamilyGroup.t),
      updateColumns: updateColumns?.call(FamilyGroup.t),
      updateWhere: updateWhere?.call(FamilyGroup.t),
      transaction: transaction,
    );
  }

  /// Updates all [FamilyGroup]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FamilyGroup>> update(
    _is.DatabaseSession session,
    List<FamilyGroup> rows, {
    _is.ColumnSelections<FamilyGroupTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<FamilyGroup>(
      rows,
      columns: columns?.call(FamilyGroup.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [FamilyGroup]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<FamilyGroup> updateRow(
    _is.DatabaseSession session,
    FamilyGroup row, {
    _is.ColumnSelections<FamilyGroupTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<FamilyGroup>(
      row,
      columns: columns?.call(FamilyGroup.t),
      transaction: transaction,
    );
  }

  /// Updates a single [FamilyGroup] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<FamilyGroup?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<FamilyGroupUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<FamilyGroup>(
      id,
      columnValues: columnValues(FamilyGroup.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [FamilyGroup]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FamilyGroup>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<FamilyGroupUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<FamilyGroupTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FamilyGroupTable>? orderBy,
    _is.OrderByListBuilder<FamilyGroupTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<FamilyGroup>(
      columnValues: columnValues(FamilyGroup.t.updateTable),
      where: where(FamilyGroup.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FamilyGroup.t),
      orderByList: orderByList?.call(FamilyGroup.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [FamilyGroup]s in the list and returns the deleted rows.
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
  Future<List<FamilyGroup>> delete(
    _is.DatabaseSession session,
    List<FamilyGroup> rows, {
    _is.OrderByBuilder<FamilyGroupTable>? orderBy,
    _is.OrderByListBuilder<FamilyGroupTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<FamilyGroup>(
      rows,
      orderBy: orderBy?.call(FamilyGroup.t),
      orderByList: orderByList?.call(FamilyGroup.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [FamilyGroup].
  Future<FamilyGroup> deleteRow(
    _is.DatabaseSession session,
    FamilyGroup row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<FamilyGroup>(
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
  Future<List<FamilyGroup>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FamilyGroupTable> where,
    _is.OrderByBuilder<FamilyGroupTable>? orderBy,
    _is.OrderByListBuilder<FamilyGroupTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<FamilyGroup>(
      where: where(FamilyGroup.t),
      orderBy: orderBy?.call(FamilyGroup.t),
      orderByList: orderByList?.call(FamilyGroup.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FamilyGroupTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<FamilyGroup>(
      where: where?.call(FamilyGroup.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [FamilyGroup] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FamilyGroupTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<FamilyGroup>(
      where: where(FamilyGroup.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class FamilyGroupAttachRowRepository {
  const FamilyGroupAttachRowRepository._();

  /// Creates a relation between the given [FamilyGroup] and [AppUser]
  /// by setting the [FamilyGroup]'s foreign key `createById` to refer to the [AppUser].
  Future<void> createBy(
    _is.DatabaseSession session,
    FamilyGroup familyGroup,
    _i2j2xfrn.AppUser createBy, {
    _is.Transaction? transaction,
  }) async {
    if (familyGroup.id == null) {
      throw ArgumentError.notNull('familyGroup.id');
    }
    if (createBy.id == null) {
      throw ArgumentError.notNull('createBy.id');
    }

    var $familyGroup = familyGroup.copyWith(createById: createBy.id);
    await session.db.updateRow<FamilyGroup>(
      $familyGroup,
      columns: [FamilyGroup.t.createById],
      transaction: transaction,
    );
  }
}
