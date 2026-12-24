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
import 'meal_recipe.dart' as _i4hta2am;

abstract class MealRecipeBookmark
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  MealRecipeBookmark._({
    this.id,
    required this.recipeId,
    this.recipe,
    required this.appUserId,
    this.appUser,
    this.createdAt,
  });

  factory MealRecipeBookmark({
    _is.UuidValue? id,
    required _is.UuidValue recipeId,
    _i4hta2am.MealRecipe? recipe,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    DateTime? createdAt,
  }) = _MealRecipeBookmarkImpl;

  factory MealRecipeBookmark.fromJson(Map<String, dynamic> jsonSerialization) {
    return MealRecipeBookmark(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      recipeId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['recipeId'],
      ),
      recipe: jsonSerialization['recipe'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_i4hta2am.MealRecipe>(
              jsonSerialization['recipe'],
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
    );
  }

  static final t = MealRecipeBookmarkTable();

  static const db = MealRecipeBookmarkRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue recipeId;

  _i4hta2am.MealRecipe? recipe;

  int appUserId;

  _i2j2xfrn.AppUser? appUser;

  DateTime? createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [MealRecipeBookmark]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MealRecipeBookmark copyWith({
    _is.UuidValue? id,
    _is.UuidValue? recipeId,
    _i4hta2am.MealRecipe? recipe,
    int? appUserId,
    _i2j2xfrn.AppUser? appUser,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MealRecipeBookmark',
      if (id != null) 'id': id?.toJson(),
      'recipeId': recipeId.toJson(),
      if (recipe != null) 'recipe': recipe?.toJson(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MealRecipeBookmark',
      if (id != null) 'id': id?.toJson(),
      'recipeId': recipeId.toJson(),
      if (recipe != null) 'recipe': recipe?.toJsonForProtocol(),
      'appUserId': appUserId,
      if (appUser != null) 'appUser': appUser?.toJsonForProtocol(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  static MealRecipeBookmarkInclude include({
    _i4hta2am.MealRecipeInclude? recipe,
    _i2j2xfrn.AppUserInclude? appUser,
  }) {
    return MealRecipeBookmarkInclude._(
      recipe: recipe,
      appUser: appUser,
    );
  }

  static MealRecipeBookmarkIncludeList includeList({
    _is.WhereExpressionBuilder<MealRecipeBookmarkTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MealRecipeBookmarkTable>? orderBy,
    _is.OrderByListBuilder<MealRecipeBookmarkTable>? orderByList,
    MealRecipeBookmarkInclude? include,
  }) {
    return MealRecipeBookmarkIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MealRecipeBookmark.t),
      orderByList: orderByList?.call(MealRecipeBookmark.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MealRecipeBookmarkImpl extends MealRecipeBookmark {
  _MealRecipeBookmarkImpl({
    _is.UuidValue? id,
    required _is.UuidValue recipeId,
    _i4hta2am.MealRecipe? recipe,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    DateTime? createdAt,
  }) : super._(
         id: id,
         recipeId: recipeId,
         recipe: recipe,
         appUserId: appUserId,
         appUser: appUser,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [MealRecipeBookmark]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MealRecipeBookmark copyWith({
    Object? id = _Undefined,
    _is.UuidValue? recipeId,
    Object? recipe = _Undefined,
    int? appUserId,
    Object? appUser = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return MealRecipeBookmark(
      id: id is _is.UuidValue? ? id : this.id,
      recipeId: recipeId ?? this.recipeId,
      recipe: recipe is _i4hta2am.MealRecipe?
          ? recipe
          : this.recipe?.copyWith(),
      appUserId: appUserId ?? this.appUserId,
      appUser: appUser is _i2j2xfrn.AppUser?
          ? appUser
          : this.appUser?.copyWith(),
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}

class MealRecipeBookmarkUpdateTable
    extends _is.UpdateTable<MealRecipeBookmarkTable> {
  MealRecipeBookmarkUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> recipeId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.recipeId,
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

class MealRecipeBookmarkTable extends _is.Table<_is.UuidValue?> {
  MealRecipeBookmarkTable({super.tableRelation})
    : super(tableName: 'meal_recipe_bookmark') {
    updateTable = MealRecipeBookmarkUpdateTable(this);
    recipeId = _is.ColumnUuid(
      'recipeId',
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

  late final MealRecipeBookmarkUpdateTable updateTable;

  late final _is.ColumnUuid recipeId;

  _i4hta2am.MealRecipeTable? _recipe;

  late final _is.ColumnInt appUserId;

  _i2j2xfrn.AppUserTable? _appUser;

  late final _is.ColumnDateTime createdAt;

  _i4hta2am.MealRecipeTable get recipe {
    if (_recipe != null) return _recipe!;
    _recipe = _is.createRelationTable(
      relationFieldName: 'recipe',
      field: MealRecipeBookmark.t.recipeId,
      foreignField: _i4hta2am.MealRecipe.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i4hta2am.MealRecipeTable(tableRelation: foreignTableRelation),
    );
    return _recipe!;
  }

  _i2j2xfrn.AppUserTable get appUser {
    if (_appUser != null) return _appUser!;
    _appUser = _is.createRelationTable(
      relationFieldName: 'appUser',
      field: MealRecipeBookmark.t.appUserId,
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
    recipeId,
    appUserId,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'recipe') {
      return recipe;
    }
    if (relationField == 'appUser') {
      return appUser;
    }
    return null;
  }
}

class MealRecipeBookmarkInclude extends _is.IncludeObject {
  MealRecipeBookmarkInclude._({
    _i4hta2am.MealRecipeInclude? recipe,
    _i2j2xfrn.AppUserInclude? appUser,
  }) {
    _recipe = recipe;
    _appUser = appUser;
  }

  _i4hta2am.MealRecipeInclude? _recipe;

  _i2j2xfrn.AppUserInclude? _appUser;

  @override
  Map<String, _is.Include?> get includes => {
    'recipe': _recipe,
    'appUser': _appUser,
  };

  @override
  _is.Table<_is.UuidValue?> get table => MealRecipeBookmark.t;
}

class MealRecipeBookmarkIncludeList extends _is.IncludeList {
  MealRecipeBookmarkIncludeList._({
    _is.WhereExpressionBuilder<MealRecipeBookmarkTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MealRecipeBookmark.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => MealRecipeBookmark.t;
}

class MealRecipeBookmarkRepository {
  const MealRecipeBookmarkRepository._();

  final attachRow = const MealRecipeBookmarkAttachRowRepository._();

  /// Returns a list of [MealRecipeBookmark]s matching the given query parameters.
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
  Future<List<MealRecipeBookmark>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MealRecipeBookmarkTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MealRecipeBookmarkTable>? orderBy,
    _is.OrderByListBuilder<MealRecipeBookmarkTable>? orderByList,
    _is.Transaction? transaction,
    MealRecipeBookmarkInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MealRecipeBookmark>(
      where: where?.call(MealRecipeBookmark.t),
      orderBy: orderBy?.call(MealRecipeBookmark.t),
      orderByList: orderByList?.call(MealRecipeBookmark.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [MealRecipeBookmark] matching the given query parameters.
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
  Future<MealRecipeBookmark?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MealRecipeBookmarkTable>? where,
    int? offset,
    _is.OrderByBuilder<MealRecipeBookmarkTable>? orderBy,
    _is.OrderByListBuilder<MealRecipeBookmarkTable>? orderByList,
    _is.Transaction? transaction,
    MealRecipeBookmarkInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MealRecipeBookmark>(
      where: where?.call(MealRecipeBookmark.t),
      orderBy: orderBy?.call(MealRecipeBookmark.t),
      orderByList: orderByList?.call(MealRecipeBookmark.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MealRecipeBookmark] by its [id] or null if no such row exists.
  Future<MealRecipeBookmark?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    MealRecipeBookmarkInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MealRecipeBookmark>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MealRecipeBookmark]s in the list and returns the inserted rows.
  ///
  /// The returned [MealRecipeBookmark]s will have their `id` fields set.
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
  Future<List<MealRecipeBookmark>> insert(
    _is.DatabaseSession session,
    List<MealRecipeBookmark> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MealRecipeBookmark>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MealRecipeBookmark] and returns the inserted row.
  ///
  /// The returned [MealRecipeBookmark] will have its `id` field set.
  Future<MealRecipeBookmark> insertRow(
    _is.DatabaseSession session,
    MealRecipeBookmark row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<MealRecipeBookmark>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [MealRecipeBookmark]s in the list and returns the resulting rows.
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
  /// The returned [MealRecipeBookmark]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MealRecipeBookmark>> upsert(
    _is.DatabaseSession session,
    List<MealRecipeBookmark> rows, {
    required _is.ColumnSelections<MealRecipeBookmarkTable> conflictColumns,
    _is.ColumnSelections<MealRecipeBookmarkTable>? updateColumns,
    _is.WhereExpressionBuilder<MealRecipeBookmarkTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MealRecipeBookmark>(
      rows,
      conflictColumns: conflictColumns(MealRecipeBookmark.t),
      updateColumns: updateColumns?.call(MealRecipeBookmark.t),
      updateWhere: updateWhere?.call(MealRecipeBookmark.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MealRecipeBookmark] and returns the resulting row.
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
  /// The returned [MealRecipeBookmark] will have its `id` field set.
  Future<MealRecipeBookmark?> upsertRow(
    _is.DatabaseSession session,
    MealRecipeBookmark row, {
    required _is.ColumnSelections<MealRecipeBookmarkTable> conflictColumns,
    _is.ColumnSelections<MealRecipeBookmarkTable>? updateColumns,
    _is.WhereExpressionBuilder<MealRecipeBookmarkTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MealRecipeBookmark>(
      row,
      conflictColumns: conflictColumns(MealRecipeBookmark.t),
      updateColumns: updateColumns?.call(MealRecipeBookmark.t),
      updateWhere: updateWhere?.call(MealRecipeBookmark.t),
      transaction: transaction,
    );
  }

  /// Updates all [MealRecipeBookmark]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MealRecipeBookmark>> update(
    _is.DatabaseSession session,
    List<MealRecipeBookmark> rows, {
    _is.ColumnSelections<MealRecipeBookmarkTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MealRecipeBookmark>(
      rows,
      columns: columns?.call(MealRecipeBookmark.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MealRecipeBookmark]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MealRecipeBookmark> updateRow(
    _is.DatabaseSession session,
    MealRecipeBookmark row, {
    _is.ColumnSelections<MealRecipeBookmarkTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<MealRecipeBookmark>(
      row,
      columns: columns?.call(MealRecipeBookmark.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MealRecipeBookmark] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MealRecipeBookmark?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<MealRecipeBookmarkUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<MealRecipeBookmark>(
      id,
      columnValues: columnValues(MealRecipeBookmark.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MealRecipeBookmark]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MealRecipeBookmark>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<MealRecipeBookmarkUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<MealRecipeBookmarkTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MealRecipeBookmarkTable>? orderBy,
    _is.OrderByListBuilder<MealRecipeBookmarkTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MealRecipeBookmark>(
      columnValues: columnValues(MealRecipeBookmark.t.updateTable),
      where: where(MealRecipeBookmark.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MealRecipeBookmark.t),
      orderByList: orderByList?.call(MealRecipeBookmark.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MealRecipeBookmark]s in the list and returns the deleted rows.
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
  Future<List<MealRecipeBookmark>> delete(
    _is.DatabaseSession session,
    List<MealRecipeBookmark> rows, {
    _is.OrderByBuilder<MealRecipeBookmarkTable>? orderBy,
    _is.OrderByListBuilder<MealRecipeBookmarkTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MealRecipeBookmark>(
      rows,
      orderBy: orderBy?.call(MealRecipeBookmark.t),
      orderByList: orderByList?.call(MealRecipeBookmark.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MealRecipeBookmark].
  Future<MealRecipeBookmark> deleteRow(
    _is.DatabaseSession session,
    MealRecipeBookmark row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MealRecipeBookmark>(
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
  Future<List<MealRecipeBookmark>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MealRecipeBookmarkTable> where,
    _is.OrderByBuilder<MealRecipeBookmarkTable>? orderBy,
    _is.OrderByListBuilder<MealRecipeBookmarkTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MealRecipeBookmark>(
      where: where(MealRecipeBookmark.t),
      orderBy: orderBy?.call(MealRecipeBookmark.t),
      orderByList: orderByList?.call(MealRecipeBookmark.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MealRecipeBookmarkTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<MealRecipeBookmark>(
      where: where?.call(MealRecipeBookmark.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MealRecipeBookmark] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MealRecipeBookmarkTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MealRecipeBookmark>(
      where: where(MealRecipeBookmark.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class MealRecipeBookmarkAttachRowRepository {
  const MealRecipeBookmarkAttachRowRepository._();

  /// Creates a relation between the given [MealRecipeBookmark] and [MealRecipe]
  /// by setting the [MealRecipeBookmark]'s foreign key `recipeId` to refer to the [MealRecipe].
  Future<void> recipe(
    _is.DatabaseSession session,
    MealRecipeBookmark mealRecipeBookmark,
    _i4hta2am.MealRecipe recipe, {
    _is.Transaction? transaction,
  }) async {
    if (mealRecipeBookmark.id == null) {
      throw ArgumentError.notNull('mealRecipeBookmark.id');
    }
    if (recipe.id == null) {
      throw ArgumentError.notNull('recipe.id');
    }

    var $mealRecipeBookmark = mealRecipeBookmark.copyWith(recipeId: recipe.id);
    await session.db.updateRow<MealRecipeBookmark>(
      $mealRecipeBookmark,
      columns: [MealRecipeBookmark.t.recipeId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [MealRecipeBookmark] and [AppUser]
  /// by setting the [MealRecipeBookmark]'s foreign key `appUserId` to refer to the [AppUser].
  Future<void> appUser(
    _is.DatabaseSession session,
    MealRecipeBookmark mealRecipeBookmark,
    _i2j2xfrn.AppUser appUser, {
    _is.Transaction? transaction,
  }) async {
    if (mealRecipeBookmark.id == null) {
      throw ArgumentError.notNull('mealRecipeBookmark.id');
    }
    if (appUser.id == null) {
      throw ArgumentError.notNull('appUser.id');
    }

    var $mealRecipeBookmark = mealRecipeBookmark.copyWith(
      appUserId: appUser.id,
    );
    await session.db.updateRow<MealRecipeBookmark>(
      $mealRecipeBookmark,
      columns: [MealRecipeBookmark.t.appUserId],
      transaction: transaction,
    );
  }
}
