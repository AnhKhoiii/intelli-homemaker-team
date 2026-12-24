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
import 'package:serverpod/serverpod.dart' as _is;

abstract class FoodItem
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  FoodItem._({
    this.id,
    required this.name,
    this.description,
    this.createdAt,
  });

  factory FoodItem({
    _is.UuidValue? id,
    required String name,
    String? description,
    DateTime? createdAt,
  }) = _FoodItemImpl;

  factory FoodItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return FoodItem(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = FoodItemTable();

  static const db = FoodItemRepository._();

  @override
  _is.UuidValue? id;

  String name;

  String? description;

  DateTime? createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [FoodItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  FoodItem copyWith({
    _is.UuidValue? id,
    String? name,
    String? description,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FoodItem',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      if (description != null) 'description': description,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FoodItem',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      if (description != null) 'description': description,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  static FoodItemInclude include() {
    return FoodItemInclude._();
  }

  static FoodItemIncludeList includeList({
    _is.WhereExpressionBuilder<FoodItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FoodItemTable>? orderBy,
    _is.OrderByListBuilder<FoodItemTable>? orderByList,
    FoodItemInclude? include,
  }) {
    return FoodItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FoodItem.t),
      orderByList: orderByList?.call(FoodItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FoodItemImpl extends FoodItem {
  _FoodItemImpl({
    _is.UuidValue? id,
    required String name,
    String? description,
    DateTime? createdAt,
  }) : super._(
         id: id,
         name: name,
         description: description,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [FoodItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  FoodItem copyWith({
    Object? id = _Undefined,
    String? name,
    Object? description = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return FoodItem(
      id: id is _is.UuidValue? ? id : this.id,
      name: name ?? this.name,
      description: description is String? ? description : this.description,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}

class FoodItemUpdateTable extends _is.UpdateTable<FoodItemTable> {
  FoodItemUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> description(String? value) => _is.ColumnValue(
    table.description,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime? value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class FoodItemTable extends _is.Table<_is.UuidValue?> {
  FoodItemTable({super.tableRelation}) : super(tableName: 'food_item') {
    updateTable = FoodItemUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
    );
    description = _is.ColumnString(
      'description',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final FoodItemUpdateTable updateTable;

  late final _is.ColumnString name;

  late final _is.ColumnString description;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    name,
    description,
    createdAt,
  ];
}

class FoodItemInclude extends _is.IncludeObject {
  FoodItemInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<_is.UuidValue?> get table => FoodItem.t;
}

class FoodItemIncludeList extends _is.IncludeList {
  FoodItemIncludeList._({
    _is.WhereExpressionBuilder<FoodItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(FoodItem.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => FoodItem.t;
}

class FoodItemRepository {
  const FoodItemRepository._();

  /// Returns a list of [FoodItem]s matching the given query parameters.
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
  Future<List<FoodItem>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FoodItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FoodItemTable>? orderBy,
    _is.OrderByListBuilder<FoodItemTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<FoodItem>(
      where: where?.call(FoodItem.t),
      orderBy: orderBy?.call(FoodItem.t),
      orderByList: orderByList?.call(FoodItem.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [FoodItem] matching the given query parameters.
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
  Future<FoodItem?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FoodItemTable>? where,
    int? offset,
    _is.OrderByBuilder<FoodItemTable>? orderBy,
    _is.OrderByListBuilder<FoodItemTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<FoodItem>(
      where: where?.call(FoodItem.t),
      orderBy: orderBy?.call(FoodItem.t),
      orderByList: orderByList?.call(FoodItem.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [FoodItem] by its [id] or null if no such row exists.
  Future<FoodItem?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<FoodItem>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [FoodItem]s in the list and returns the inserted rows.
  ///
  /// The returned [FoodItem]s will have their `id` fields set.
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
  Future<List<FoodItem>> insert(
    _is.DatabaseSession session,
    List<FoodItem> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<FoodItem>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [FoodItem] and returns the inserted row.
  ///
  /// The returned [FoodItem] will have its `id` field set.
  Future<FoodItem> insertRow(
    _is.DatabaseSession session,
    FoodItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<FoodItem>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [FoodItem]s in the list and returns the resulting rows.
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
  /// The returned [FoodItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FoodItem>> upsert(
    _is.DatabaseSession session,
    List<FoodItem> rows, {
    required _is.ColumnSelections<FoodItemTable> conflictColumns,
    _is.ColumnSelections<FoodItemTable>? updateColumns,
    _is.WhereExpressionBuilder<FoodItemTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<FoodItem>(
      rows,
      conflictColumns: conflictColumns(FoodItem.t),
      updateColumns: updateColumns?.call(FoodItem.t),
      updateWhere: updateWhere?.call(FoodItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [FoodItem] and returns the resulting row.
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
  /// The returned [FoodItem] will have its `id` field set.
  Future<FoodItem?> upsertRow(
    _is.DatabaseSession session,
    FoodItem row, {
    required _is.ColumnSelections<FoodItemTable> conflictColumns,
    _is.ColumnSelections<FoodItemTable>? updateColumns,
    _is.WhereExpressionBuilder<FoodItemTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<FoodItem>(
      row,
      conflictColumns: conflictColumns(FoodItem.t),
      updateColumns: updateColumns?.call(FoodItem.t),
      updateWhere: updateWhere?.call(FoodItem.t),
      transaction: transaction,
    );
  }

  /// Updates all [FoodItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FoodItem>> update(
    _is.DatabaseSession session,
    List<FoodItem> rows, {
    _is.ColumnSelections<FoodItemTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<FoodItem>(
      rows,
      columns: columns?.call(FoodItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [FoodItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<FoodItem> updateRow(
    _is.DatabaseSession session,
    FoodItem row, {
    _is.ColumnSelections<FoodItemTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<FoodItem>(
      row,
      columns: columns?.call(FoodItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [FoodItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<FoodItem?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<FoodItemUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<FoodItem>(
      id,
      columnValues: columnValues(FoodItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [FoodItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FoodItem>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<FoodItemUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<FoodItemTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FoodItemTable>? orderBy,
    _is.OrderByListBuilder<FoodItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<FoodItem>(
      columnValues: columnValues(FoodItem.t.updateTable),
      where: where(FoodItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FoodItem.t),
      orderByList: orderByList?.call(FoodItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [FoodItem]s in the list and returns the deleted rows.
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
  Future<List<FoodItem>> delete(
    _is.DatabaseSession session,
    List<FoodItem> rows, {
    _is.OrderByBuilder<FoodItemTable>? orderBy,
    _is.OrderByListBuilder<FoodItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<FoodItem>(
      rows,
      orderBy: orderBy?.call(FoodItem.t),
      orderByList: orderByList?.call(FoodItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [FoodItem].
  Future<FoodItem> deleteRow(
    _is.DatabaseSession session,
    FoodItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<FoodItem>(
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
  Future<List<FoodItem>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FoodItemTable> where,
    _is.OrderByBuilder<FoodItemTable>? orderBy,
    _is.OrderByListBuilder<FoodItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<FoodItem>(
      where: where(FoodItem.t),
      orderBy: orderBy?.call(FoodItem.t),
      orderByList: orderByList?.call(FoodItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FoodItemTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<FoodItem>(
      where: where?.call(FoodItem.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [FoodItem] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FoodItemTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<FoodItem>(
      where: where(FoodItem.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
