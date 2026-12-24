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
import 'family_group.dart' as _i7t9z3g1;
import 'meal_recipe.dart' as _i4hta2am;

abstract class MealPlanEntry
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  MealPlanEntry._({
    this.id,
    required this.familyGroupId,
    this.familyGroup,
    this.meals,
    this.description,
    this.scheduledAt,
    this.createdAt,
  });

  factory MealPlanEntry({
    _is.UuidValue? id,
    required _is.UuidValue familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    List<_i4hta2am.MealRecipe>? meals,
    String? description,
    DateTime? scheduledAt,
    DateTime? createdAt,
  }) = _MealPlanEntryImpl;

  factory MealPlanEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return MealPlanEntry(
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
      meals: jsonSerialization['meals'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<List<_i4hta2am.MealRecipe>>(
              jsonSerialization['meals'],
            ),
      description: jsonSerialization['description'] as String?,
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

  static final t = MealPlanEntryTable();

  static const db = MealPlanEntryRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue familyGroupId;

  _i7t9z3g1.FamilyGroup? familyGroup;

  List<_i4hta2am.MealRecipe>? meals;

  String? description;

  DateTime? scheduledAt;

  DateTime? createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [MealPlanEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MealPlanEntry copyWith({
    _is.UuidValue? id,
    _is.UuidValue? familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    List<_i4hta2am.MealRecipe>? meals,
    String? description,
    DateTime? scheduledAt,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MealPlanEntry',
      if (id != null) 'id': id?.toJson(),
      'familyGroupId': familyGroupId.toJson(),
      if (familyGroup != null) 'familyGroup': familyGroup?.toJson(),
      if (meals != null) 'meals': meals?.toJson(valueToJson: (v) => v.toJson()),
      if (description != null) 'description': description,
      if (scheduledAt != null) 'scheduledAt': scheduledAt?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MealPlanEntry',
      if (id != null) 'id': id?.toJson(),
      'familyGroupId': familyGroupId.toJson(),
      if (familyGroup != null) 'familyGroup': familyGroup?.toJsonForProtocol(),
      if (meals != null)
        'meals': meals?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (description != null) 'description': description,
      if (scheduledAt != null) 'scheduledAt': scheduledAt?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  static MealPlanEntryInclude include({
    _i7t9z3g1.FamilyGroupInclude? familyGroup,
  }) {
    return MealPlanEntryInclude._(familyGroup: familyGroup);
  }

  static MealPlanEntryIncludeList includeList({
    _is.WhereExpressionBuilder<MealPlanEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MealPlanEntryTable>? orderBy,
    _is.OrderByListBuilder<MealPlanEntryTable>? orderByList,
    MealPlanEntryInclude? include,
  }) {
    return MealPlanEntryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MealPlanEntry.t),
      orderByList: orderByList?.call(MealPlanEntry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MealPlanEntryImpl extends MealPlanEntry {
  _MealPlanEntryImpl({
    _is.UuidValue? id,
    required _is.UuidValue familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    List<_i4hta2am.MealRecipe>? meals,
    String? description,
    DateTime? scheduledAt,
    DateTime? createdAt,
  }) : super._(
         id: id,
         familyGroupId: familyGroupId,
         familyGroup: familyGroup,
         meals: meals,
         description: description,
         scheduledAt: scheduledAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [MealPlanEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MealPlanEntry copyWith({
    Object? id = _Undefined,
    _is.UuidValue? familyGroupId,
    Object? familyGroup = _Undefined,
    Object? meals = _Undefined,
    Object? description = _Undefined,
    Object? scheduledAt = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return MealPlanEntry(
      id: id is _is.UuidValue? ? id : this.id,
      familyGroupId: familyGroupId ?? this.familyGroupId,
      familyGroup: familyGroup is _i7t9z3g1.FamilyGroup?
          ? familyGroup
          : this.familyGroup?.copyWith(),
      meals: meals is List<_i4hta2am.MealRecipe>?
          ? meals
          : this.meals?.map((e0) => e0.copyWith()).toList(),
      description: description is String? ? description : this.description,
      scheduledAt: scheduledAt is DateTime? ? scheduledAt : this.scheduledAt,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}

class MealPlanEntryUpdateTable extends _is.UpdateTable<MealPlanEntryTable> {
  MealPlanEntryUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> familyGroupId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.familyGroupId,
    value,
  );

  _is.ColumnValue<List<_i4hta2am.MealRecipe>, List<_i4hta2am.MealRecipe>> meals(
    List<_i4hta2am.MealRecipe>? value,
  ) => _is.ColumnValue(
    table.meals,
    value,
  );

  _is.ColumnValue<String, String> description(String? value) => _is.ColumnValue(
    table.description,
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

class MealPlanEntryTable extends _is.Table<_is.UuidValue?> {
  MealPlanEntryTable({super.tableRelation})
    : super(tableName: 'meal_plan_entry') {
    updateTable = MealPlanEntryUpdateTable(this);
    familyGroupId = _is.ColumnUuid(
      'familyGroupId',
      this,
    );
    meals = _is.ColumnSerializable<List<_i4hta2am.MealRecipe>>(
      'meals',
      this,
    );
    description = _is.ColumnString(
      'description',
      this,
      hasDefault: true,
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

  late final MealPlanEntryUpdateTable updateTable;

  late final _is.ColumnUuid familyGroupId;

  _i7t9z3g1.FamilyGroupTable? _familyGroup;

  late final _is.ColumnSerializable<List<_i4hta2am.MealRecipe>> meals;

  late final _is.ColumnString description;

  late final _is.ColumnDateTime scheduledAt;

  late final _is.ColumnDateTime createdAt;

  _i7t9z3g1.FamilyGroupTable get familyGroup {
    if (_familyGroup != null) return _familyGroup!;
    _familyGroup = _is.createRelationTable(
      relationFieldName: 'familyGroup',
      field: MealPlanEntry.t.familyGroupId,
      foreignField: _i7t9z3g1.FamilyGroup.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i7t9z3g1.FamilyGroupTable(tableRelation: foreignTableRelation),
    );
    return _familyGroup!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    familyGroupId,
    meals,
    description,
    scheduledAt,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'familyGroup') {
      return familyGroup;
    }
    return null;
  }
}

class MealPlanEntryInclude extends _is.IncludeObject {
  MealPlanEntryInclude._({_i7t9z3g1.FamilyGroupInclude? familyGroup}) {
    _familyGroup = familyGroup;
  }

  _i7t9z3g1.FamilyGroupInclude? _familyGroup;

  @override
  Map<String, _is.Include?> get includes => {'familyGroup': _familyGroup};

  @override
  _is.Table<_is.UuidValue?> get table => MealPlanEntry.t;
}

class MealPlanEntryIncludeList extends _is.IncludeList {
  MealPlanEntryIncludeList._({
    _is.WhereExpressionBuilder<MealPlanEntryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MealPlanEntry.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => MealPlanEntry.t;
}

class MealPlanEntryRepository {
  const MealPlanEntryRepository._();

  final attachRow = const MealPlanEntryAttachRowRepository._();

  /// Returns a list of [MealPlanEntry]s matching the given query parameters.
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
  Future<List<MealPlanEntry>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MealPlanEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MealPlanEntryTable>? orderBy,
    _is.OrderByListBuilder<MealPlanEntryTable>? orderByList,
    _is.Transaction? transaction,
    MealPlanEntryInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MealPlanEntry>(
      where: where?.call(MealPlanEntry.t),
      orderBy: orderBy?.call(MealPlanEntry.t),
      orderByList: orderByList?.call(MealPlanEntry.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [MealPlanEntry] matching the given query parameters.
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
  Future<MealPlanEntry?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MealPlanEntryTable>? where,
    int? offset,
    _is.OrderByBuilder<MealPlanEntryTable>? orderBy,
    _is.OrderByListBuilder<MealPlanEntryTable>? orderByList,
    _is.Transaction? transaction,
    MealPlanEntryInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MealPlanEntry>(
      where: where?.call(MealPlanEntry.t),
      orderBy: orderBy?.call(MealPlanEntry.t),
      orderByList: orderByList?.call(MealPlanEntry.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MealPlanEntry] by its [id] or null if no such row exists.
  Future<MealPlanEntry?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    MealPlanEntryInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MealPlanEntry>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MealPlanEntry]s in the list and returns the inserted rows.
  ///
  /// The returned [MealPlanEntry]s will have their `id` fields set.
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
  Future<List<MealPlanEntry>> insert(
    _is.DatabaseSession session,
    List<MealPlanEntry> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MealPlanEntry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MealPlanEntry] and returns the inserted row.
  ///
  /// The returned [MealPlanEntry] will have its `id` field set.
  Future<MealPlanEntry> insertRow(
    _is.DatabaseSession session,
    MealPlanEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<MealPlanEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [MealPlanEntry]s in the list and returns the resulting rows.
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
  /// The returned [MealPlanEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MealPlanEntry>> upsert(
    _is.DatabaseSession session,
    List<MealPlanEntry> rows, {
    required _is.ColumnSelections<MealPlanEntryTable> conflictColumns,
    _is.ColumnSelections<MealPlanEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<MealPlanEntryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MealPlanEntry>(
      rows,
      conflictColumns: conflictColumns(MealPlanEntry.t),
      updateColumns: updateColumns?.call(MealPlanEntry.t),
      updateWhere: updateWhere?.call(MealPlanEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MealPlanEntry] and returns the resulting row.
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
  /// The returned [MealPlanEntry] will have its `id` field set.
  Future<MealPlanEntry?> upsertRow(
    _is.DatabaseSession session,
    MealPlanEntry row, {
    required _is.ColumnSelections<MealPlanEntryTable> conflictColumns,
    _is.ColumnSelections<MealPlanEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<MealPlanEntryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MealPlanEntry>(
      row,
      conflictColumns: conflictColumns(MealPlanEntry.t),
      updateColumns: updateColumns?.call(MealPlanEntry.t),
      updateWhere: updateWhere?.call(MealPlanEntry.t),
      transaction: transaction,
    );
  }

  /// Updates all [MealPlanEntry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MealPlanEntry>> update(
    _is.DatabaseSession session,
    List<MealPlanEntry> rows, {
    _is.ColumnSelections<MealPlanEntryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MealPlanEntry>(
      rows,
      columns: columns?.call(MealPlanEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MealPlanEntry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MealPlanEntry> updateRow(
    _is.DatabaseSession session,
    MealPlanEntry row, {
    _is.ColumnSelections<MealPlanEntryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<MealPlanEntry>(
      row,
      columns: columns?.call(MealPlanEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MealPlanEntry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MealPlanEntry?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<MealPlanEntryUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<MealPlanEntry>(
      id,
      columnValues: columnValues(MealPlanEntry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MealPlanEntry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MealPlanEntry>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<MealPlanEntryUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<MealPlanEntryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MealPlanEntryTable>? orderBy,
    _is.OrderByListBuilder<MealPlanEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MealPlanEntry>(
      columnValues: columnValues(MealPlanEntry.t.updateTable),
      where: where(MealPlanEntry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MealPlanEntry.t),
      orderByList: orderByList?.call(MealPlanEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MealPlanEntry]s in the list and returns the deleted rows.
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
  Future<List<MealPlanEntry>> delete(
    _is.DatabaseSession session,
    List<MealPlanEntry> rows, {
    _is.OrderByBuilder<MealPlanEntryTable>? orderBy,
    _is.OrderByListBuilder<MealPlanEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MealPlanEntry>(
      rows,
      orderBy: orderBy?.call(MealPlanEntry.t),
      orderByList: orderByList?.call(MealPlanEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MealPlanEntry].
  Future<MealPlanEntry> deleteRow(
    _is.DatabaseSession session,
    MealPlanEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MealPlanEntry>(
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
  Future<List<MealPlanEntry>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MealPlanEntryTable> where,
    _is.OrderByBuilder<MealPlanEntryTable>? orderBy,
    _is.OrderByListBuilder<MealPlanEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MealPlanEntry>(
      where: where(MealPlanEntry.t),
      orderBy: orderBy?.call(MealPlanEntry.t),
      orderByList: orderByList?.call(MealPlanEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MealPlanEntryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<MealPlanEntry>(
      where: where?.call(MealPlanEntry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MealPlanEntry] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MealPlanEntryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MealPlanEntry>(
      where: where(MealPlanEntry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class MealPlanEntryAttachRowRepository {
  const MealPlanEntryAttachRowRepository._();

  /// Creates a relation between the given [MealPlanEntry] and [FamilyGroup]
  /// by setting the [MealPlanEntry]'s foreign key `familyGroupId` to refer to the [FamilyGroup].
  Future<void> familyGroup(
    _is.DatabaseSession session,
    MealPlanEntry mealPlanEntry,
    _i7t9z3g1.FamilyGroup familyGroup, {
    _is.Transaction? transaction,
  }) async {
    if (mealPlanEntry.id == null) {
      throw ArgumentError.notNull('mealPlanEntry.id');
    }
    if (familyGroup.id == null) {
      throw ArgumentError.notNull('familyGroup.id');
    }

    var $mealPlanEntry = mealPlanEntry.copyWith(familyGroupId: familyGroup.id);
    await session.db.updateRow<MealPlanEntry>(
      $mealPlanEntry,
      columns: [MealPlanEntry.t.familyGroupId],
      transaction: transaction,
    );
  }
}
