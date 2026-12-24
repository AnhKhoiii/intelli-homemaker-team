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
import 'category.dart' as _issw2w8j;
import 'food_item.dart' as _iqti4kgg;

abstract class CategoryFoodItem
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  CategoryFoodItem._({
    this.id,
    required this.categoryId,
    this.category,
    required this.foodItemId,
    this.foodItem,
    this.createdAt,
  });

  factory CategoryFoodItem({
    _is.UuidValue? id,
    required _is.UuidValue categoryId,
    _issw2w8j.Category? category,
    required _is.UuidValue foodItemId,
    _iqti4kgg.FoodItem? foodItem,
    DateTime? createdAt,
  }) = _CategoryFoodItemImpl;

  factory CategoryFoodItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return CategoryFoodItem(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      categoryId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['categoryId'],
      ),
      category: jsonSerialization['category'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_issw2w8j.Category>(
              jsonSerialization['category'],
            ),
      foodItemId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['foodItemId'],
      ),
      foodItem: jsonSerialization['foodItem'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_iqti4kgg.FoodItem>(
              jsonSerialization['foodItem'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = CategoryFoodItemTable();

  static const db = CategoryFoodItemRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue categoryId;

  _issw2w8j.Category? category;

  _is.UuidValue foodItemId;

  _iqti4kgg.FoodItem? foodItem;

  DateTime? createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [CategoryFoodItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CategoryFoodItem copyWith({
    _is.UuidValue? id,
    _is.UuidValue? categoryId,
    _issw2w8j.Category? category,
    _is.UuidValue? foodItemId,
    _iqti4kgg.FoodItem? foodItem,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CategoryFoodItem',
      if (id != null) 'id': id?.toJson(),
      'categoryId': categoryId.toJson(),
      if (category != null) 'category': category?.toJson(),
      'foodItemId': foodItemId.toJson(),
      if (foodItem != null) 'foodItem': foodItem?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CategoryFoodItem',
      if (id != null) 'id': id?.toJson(),
      'categoryId': categoryId.toJson(),
      if (category != null) 'category': category?.toJsonForProtocol(),
      'foodItemId': foodItemId.toJson(),
      if (foodItem != null) 'foodItem': foodItem?.toJsonForProtocol(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  static CategoryFoodItemInclude include({
    _issw2w8j.CategoryInclude? category,
    _iqti4kgg.FoodItemInclude? foodItem,
  }) {
    return CategoryFoodItemInclude._(
      category: category,
      foodItem: foodItem,
    );
  }

  static CategoryFoodItemIncludeList includeList({
    _is.WhereExpressionBuilder<CategoryFoodItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CategoryFoodItemTable>? orderBy,
    _is.OrderByListBuilder<CategoryFoodItemTable>? orderByList,
    CategoryFoodItemInclude? include,
  }) {
    return CategoryFoodItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CategoryFoodItem.t),
      orderByList: orderByList?.call(CategoryFoodItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CategoryFoodItemImpl extends CategoryFoodItem {
  _CategoryFoodItemImpl({
    _is.UuidValue? id,
    required _is.UuidValue categoryId,
    _issw2w8j.Category? category,
    required _is.UuidValue foodItemId,
    _iqti4kgg.FoodItem? foodItem,
    DateTime? createdAt,
  }) : super._(
         id: id,
         categoryId: categoryId,
         category: category,
         foodItemId: foodItemId,
         foodItem: foodItem,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CategoryFoodItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CategoryFoodItem copyWith({
    Object? id = _Undefined,
    _is.UuidValue? categoryId,
    Object? category = _Undefined,
    _is.UuidValue? foodItemId,
    Object? foodItem = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return CategoryFoodItem(
      id: id is _is.UuidValue? ? id : this.id,
      categoryId: categoryId ?? this.categoryId,
      category: category is _issw2w8j.Category?
          ? category
          : this.category?.copyWith(),
      foodItemId: foodItemId ?? this.foodItemId,
      foodItem: foodItem is _iqti4kgg.FoodItem?
          ? foodItem
          : this.foodItem?.copyWith(),
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}

class CategoryFoodItemUpdateTable
    extends _is.UpdateTable<CategoryFoodItemTable> {
  CategoryFoodItemUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> categoryId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.categoryId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> foodItemId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.foodItemId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime? value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class CategoryFoodItemTable extends _is.Table<_is.UuidValue?> {
  CategoryFoodItemTable({super.tableRelation})
    : super(tableName: 'category_food_item') {
    updateTable = CategoryFoodItemUpdateTable(this);
    categoryId = _is.ColumnUuid(
      'categoryId',
      this,
    );
    foodItemId = _is.ColumnUuid(
      'foodItemId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final CategoryFoodItemUpdateTable updateTable;

  late final _is.ColumnUuid categoryId;

  _issw2w8j.CategoryTable? _category;

  late final _is.ColumnUuid foodItemId;

  _iqti4kgg.FoodItemTable? _foodItem;

  late final _is.ColumnDateTime createdAt;

  _issw2w8j.CategoryTable get category {
    if (_category != null) return _category!;
    _category = _is.createRelationTable(
      relationFieldName: 'category',
      field: CategoryFoodItem.t.categoryId,
      foreignField: _issw2w8j.Category.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _issw2w8j.CategoryTable(tableRelation: foreignTableRelation),
    );
    return _category!;
  }

  _iqti4kgg.FoodItemTable get foodItem {
    if (_foodItem != null) return _foodItem!;
    _foodItem = _is.createRelationTable(
      relationFieldName: 'foodItem',
      field: CategoryFoodItem.t.foodItemId,
      foreignField: _iqti4kgg.FoodItem.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iqti4kgg.FoodItemTable(tableRelation: foreignTableRelation),
    );
    return _foodItem!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    categoryId,
    foodItemId,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'category') {
      return category;
    }
    if (relationField == 'foodItem') {
      return foodItem;
    }
    return null;
  }
}

class CategoryFoodItemInclude extends _is.IncludeObject {
  CategoryFoodItemInclude._({
    _issw2w8j.CategoryInclude? category,
    _iqti4kgg.FoodItemInclude? foodItem,
  }) {
    _category = category;
    _foodItem = foodItem;
  }

  _issw2w8j.CategoryInclude? _category;

  _iqti4kgg.FoodItemInclude? _foodItem;

  @override
  Map<String, _is.Include?> get includes => {
    'category': _category,
    'foodItem': _foodItem,
  };

  @override
  _is.Table<_is.UuidValue?> get table => CategoryFoodItem.t;
}

class CategoryFoodItemIncludeList extends _is.IncludeList {
  CategoryFoodItemIncludeList._({
    _is.WhereExpressionBuilder<CategoryFoodItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CategoryFoodItem.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => CategoryFoodItem.t;
}

class CategoryFoodItemRepository {
  const CategoryFoodItemRepository._();

  final attachRow = const CategoryFoodItemAttachRowRepository._();

  /// Returns a list of [CategoryFoodItem]s matching the given query parameters.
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
  Future<List<CategoryFoodItem>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CategoryFoodItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CategoryFoodItemTable>? orderBy,
    _is.OrderByListBuilder<CategoryFoodItemTable>? orderByList,
    _is.Transaction? transaction,
    CategoryFoodItemInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CategoryFoodItem>(
      where: where?.call(CategoryFoodItem.t),
      orderBy: orderBy?.call(CategoryFoodItem.t),
      orderByList: orderByList?.call(CategoryFoodItem.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [CategoryFoodItem] matching the given query parameters.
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
  Future<CategoryFoodItem?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CategoryFoodItemTable>? where,
    int? offset,
    _is.OrderByBuilder<CategoryFoodItemTable>? orderBy,
    _is.OrderByListBuilder<CategoryFoodItemTable>? orderByList,
    _is.Transaction? transaction,
    CategoryFoodItemInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CategoryFoodItem>(
      where: where?.call(CategoryFoodItem.t),
      orderBy: orderBy?.call(CategoryFoodItem.t),
      orderByList: orderByList?.call(CategoryFoodItem.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CategoryFoodItem] by its [id] or null if no such row exists.
  Future<CategoryFoodItem?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    CategoryFoodItemInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CategoryFoodItem>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CategoryFoodItem]s in the list and returns the inserted rows.
  ///
  /// The returned [CategoryFoodItem]s will have their `id` fields set.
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
  Future<List<CategoryFoodItem>> insert(
    _is.DatabaseSession session,
    List<CategoryFoodItem> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CategoryFoodItem>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CategoryFoodItem] and returns the inserted row.
  ///
  /// The returned [CategoryFoodItem] will have its `id` field set.
  Future<CategoryFoodItem> insertRow(
    _is.DatabaseSession session,
    CategoryFoodItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CategoryFoodItem>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [CategoryFoodItem]s in the list and returns the resulting rows.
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
  /// The returned [CategoryFoodItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CategoryFoodItem>> upsert(
    _is.DatabaseSession session,
    List<CategoryFoodItem> rows, {
    required _is.ColumnSelections<CategoryFoodItemTable> conflictColumns,
    _is.ColumnSelections<CategoryFoodItemTable>? updateColumns,
    _is.WhereExpressionBuilder<CategoryFoodItemTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CategoryFoodItem>(
      rows,
      conflictColumns: conflictColumns(CategoryFoodItem.t),
      updateColumns: updateColumns?.call(CategoryFoodItem.t),
      updateWhere: updateWhere?.call(CategoryFoodItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CategoryFoodItem] and returns the resulting row.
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
  /// The returned [CategoryFoodItem] will have its `id` field set.
  Future<CategoryFoodItem?> upsertRow(
    _is.DatabaseSession session,
    CategoryFoodItem row, {
    required _is.ColumnSelections<CategoryFoodItemTable> conflictColumns,
    _is.ColumnSelections<CategoryFoodItemTable>? updateColumns,
    _is.WhereExpressionBuilder<CategoryFoodItemTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CategoryFoodItem>(
      row,
      conflictColumns: conflictColumns(CategoryFoodItem.t),
      updateColumns: updateColumns?.call(CategoryFoodItem.t),
      updateWhere: updateWhere?.call(CategoryFoodItem.t),
      transaction: transaction,
    );
  }

  /// Updates all [CategoryFoodItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CategoryFoodItem>> update(
    _is.DatabaseSession session,
    List<CategoryFoodItem> rows, {
    _is.ColumnSelections<CategoryFoodItemTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CategoryFoodItem>(
      rows,
      columns: columns?.call(CategoryFoodItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CategoryFoodItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CategoryFoodItem> updateRow(
    _is.DatabaseSession session,
    CategoryFoodItem row, {
    _is.ColumnSelections<CategoryFoodItemTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CategoryFoodItem>(
      row,
      columns: columns?.call(CategoryFoodItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CategoryFoodItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CategoryFoodItem?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<CategoryFoodItemUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CategoryFoodItem>(
      id,
      columnValues: columnValues(CategoryFoodItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CategoryFoodItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CategoryFoodItem>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CategoryFoodItemUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<CategoryFoodItemTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CategoryFoodItemTable>? orderBy,
    _is.OrderByListBuilder<CategoryFoodItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CategoryFoodItem>(
      columnValues: columnValues(CategoryFoodItem.t.updateTable),
      where: where(CategoryFoodItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CategoryFoodItem.t),
      orderByList: orderByList?.call(CategoryFoodItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CategoryFoodItem]s in the list and returns the deleted rows.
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
  Future<List<CategoryFoodItem>> delete(
    _is.DatabaseSession session,
    List<CategoryFoodItem> rows, {
    _is.OrderByBuilder<CategoryFoodItemTable>? orderBy,
    _is.OrderByListBuilder<CategoryFoodItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CategoryFoodItem>(
      rows,
      orderBy: orderBy?.call(CategoryFoodItem.t),
      orderByList: orderByList?.call(CategoryFoodItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CategoryFoodItem].
  Future<CategoryFoodItem> deleteRow(
    _is.DatabaseSession session,
    CategoryFoodItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CategoryFoodItem>(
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
  Future<List<CategoryFoodItem>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CategoryFoodItemTable> where,
    _is.OrderByBuilder<CategoryFoodItemTable>? orderBy,
    _is.OrderByListBuilder<CategoryFoodItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CategoryFoodItem>(
      where: where(CategoryFoodItem.t),
      orderBy: orderBy?.call(CategoryFoodItem.t),
      orderByList: orderByList?.call(CategoryFoodItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CategoryFoodItemTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CategoryFoodItem>(
      where: where?.call(CategoryFoodItem.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CategoryFoodItem] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CategoryFoodItemTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CategoryFoodItem>(
      where: where(CategoryFoodItem.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class CategoryFoodItemAttachRowRepository {
  const CategoryFoodItemAttachRowRepository._();

  /// Creates a relation between the given [CategoryFoodItem] and [Category]
  /// by setting the [CategoryFoodItem]'s foreign key `categoryId` to refer to the [Category].
  Future<void> category(
    _is.DatabaseSession session,
    CategoryFoodItem categoryFoodItem,
    _issw2w8j.Category category, {
    _is.Transaction? transaction,
  }) async {
    if (categoryFoodItem.id == null) {
      throw ArgumentError.notNull('categoryFoodItem.id');
    }
    if (category.id == null) {
      throw ArgumentError.notNull('category.id');
    }

    var $categoryFoodItem = categoryFoodItem.copyWith(categoryId: category.id);
    await session.db.updateRow<CategoryFoodItem>(
      $categoryFoodItem,
      columns: [CategoryFoodItem.t.categoryId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [CategoryFoodItem] and [FoodItem]
  /// by setting the [CategoryFoodItem]'s foreign key `foodItemId` to refer to the [FoodItem].
  Future<void> foodItem(
    _is.DatabaseSession session,
    CategoryFoodItem categoryFoodItem,
    _iqti4kgg.FoodItem foodItem, {
    _is.Transaction? transaction,
  }) async {
    if (categoryFoodItem.id == null) {
      throw ArgumentError.notNull('categoryFoodItem.id');
    }
    if (foodItem.id == null) {
      throw ArgumentError.notNull('foodItem.id');
    }

    var $categoryFoodItem = categoryFoodItem.copyWith(foodItemId: foodItem.id);
    await session.db.updateRow<CategoryFoodItem>(
      $categoryFoodItem,
      columns: [CategoryFoodItem.t.foodItemId],
      transaction: transaction,
    );
  }
}
