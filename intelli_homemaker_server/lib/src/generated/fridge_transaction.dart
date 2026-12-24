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
import 'food_item.dart' as _iqti4kgg;
import 'measuring_unit.dart' as _ildps4zx;

abstract class FridgeTransaction
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  FridgeTransaction._({
    this.id,
    required this.familyId,
    this.family,
    required this.foodItemId,
    this.foodItem,
    required this.measuringUnitId,
    this.measuringUnit,
    required this.quantityChange,
    this.createdAt,
  });

  factory FridgeTransaction({
    _is.UuidValue? id,
    required _is.UuidValue familyId,
    _i7t9z3g1.FamilyGroup? family,
    required _is.UuidValue foodItemId,
    _iqti4kgg.FoodItem? foodItem,
    required _is.UuidValue measuringUnitId,
    _ildps4zx.MeasuringUnit? measuringUnit,
    required double quantityChange,
    DateTime? createdAt,
  }) = _FridgeTransactionImpl;

  factory FridgeTransaction.fromJson(Map<String, dynamic> jsonSerialization) {
    return FridgeTransaction(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      familyId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['familyId'],
      ),
      family: jsonSerialization['family'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_i7t9z3g1.FamilyGroup>(
              jsonSerialization['family'],
            ),
      foodItemId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['foodItemId'],
      ),
      foodItem: jsonSerialization['foodItem'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_iqti4kgg.FoodItem>(
              jsonSerialization['foodItem'],
            ),
      measuringUnitId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['measuringUnitId'],
      ),
      measuringUnit: jsonSerialization['measuringUnit'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_ildps4zx.MeasuringUnit>(
              jsonSerialization['measuringUnit'],
            ),
      quantityChange: (jsonSerialization['quantityChange'] as num).toDouble(),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = FridgeTransactionTable();

  static const db = FridgeTransactionRepository._();

  @override
  _is.UuidValue? id;

  _is.UuidValue familyId;

  _i7t9z3g1.FamilyGroup? family;

  _is.UuidValue foodItemId;

  _iqti4kgg.FoodItem? foodItem;

  _is.UuidValue measuringUnitId;

  _ildps4zx.MeasuringUnit? measuringUnit;

  double quantityChange;

  DateTime? createdAt;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [FridgeTransaction]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  FridgeTransaction copyWith({
    _is.UuidValue? id,
    _is.UuidValue? familyId,
    _i7t9z3g1.FamilyGroup? family,
    _is.UuidValue? foodItemId,
    _iqti4kgg.FoodItem? foodItem,
    _is.UuidValue? measuringUnitId,
    _ildps4zx.MeasuringUnit? measuringUnit,
    double? quantityChange,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FridgeTransaction',
      if (id != null) 'id': id?.toJson(),
      'familyId': familyId.toJson(),
      if (family != null) 'family': family?.toJson(),
      'foodItemId': foodItemId.toJson(),
      if (foodItem != null) 'foodItem': foodItem?.toJson(),
      'measuringUnitId': measuringUnitId.toJson(),
      if (measuringUnit != null) 'measuringUnit': measuringUnit?.toJson(),
      'quantityChange': quantityChange,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FridgeTransaction',
      if (id != null) 'id': id?.toJson(),
      'familyId': familyId.toJson(),
      if (family != null) 'family': family?.toJsonForProtocol(),
      'foodItemId': foodItemId.toJson(),
      if (foodItem != null) 'foodItem': foodItem?.toJsonForProtocol(),
      'measuringUnitId': measuringUnitId.toJson(),
      if (measuringUnit != null)
        'measuringUnit': measuringUnit?.toJsonForProtocol(),
      'quantityChange': quantityChange,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
    };
  }

  static FridgeTransactionInclude include({
    _i7t9z3g1.FamilyGroupInclude? family,
    _iqti4kgg.FoodItemInclude? foodItem,
    _ildps4zx.MeasuringUnitInclude? measuringUnit,
  }) {
    return FridgeTransactionInclude._(
      family: family,
      foodItem: foodItem,
      measuringUnit: measuringUnit,
    );
  }

  static FridgeTransactionIncludeList includeList({
    _is.WhereExpressionBuilder<FridgeTransactionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FridgeTransactionTable>? orderBy,
    _is.OrderByListBuilder<FridgeTransactionTable>? orderByList,
    FridgeTransactionInclude? include,
  }) {
    return FridgeTransactionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FridgeTransaction.t),
      orderByList: orderByList?.call(FridgeTransaction.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FridgeTransactionImpl extends FridgeTransaction {
  _FridgeTransactionImpl({
    _is.UuidValue? id,
    required _is.UuidValue familyId,
    _i7t9z3g1.FamilyGroup? family,
    required _is.UuidValue foodItemId,
    _iqti4kgg.FoodItem? foodItem,
    required _is.UuidValue measuringUnitId,
    _ildps4zx.MeasuringUnit? measuringUnit,
    required double quantityChange,
    DateTime? createdAt,
  }) : super._(
         id: id,
         familyId: familyId,
         family: family,
         foodItemId: foodItemId,
         foodItem: foodItem,
         measuringUnitId: measuringUnitId,
         measuringUnit: measuringUnit,
         quantityChange: quantityChange,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [FridgeTransaction]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  FridgeTransaction copyWith({
    Object? id = _Undefined,
    _is.UuidValue? familyId,
    Object? family = _Undefined,
    _is.UuidValue? foodItemId,
    Object? foodItem = _Undefined,
    _is.UuidValue? measuringUnitId,
    Object? measuringUnit = _Undefined,
    double? quantityChange,
    Object? createdAt = _Undefined,
  }) {
    return FridgeTransaction(
      id: id is _is.UuidValue? ? id : this.id,
      familyId: familyId ?? this.familyId,
      family: family is _i7t9z3g1.FamilyGroup?
          ? family
          : this.family?.copyWith(),
      foodItemId: foodItemId ?? this.foodItemId,
      foodItem: foodItem is _iqti4kgg.FoodItem?
          ? foodItem
          : this.foodItem?.copyWith(),
      measuringUnitId: measuringUnitId ?? this.measuringUnitId,
      measuringUnit: measuringUnit is _ildps4zx.MeasuringUnit?
          ? measuringUnit
          : this.measuringUnit?.copyWith(),
      quantityChange: quantityChange ?? this.quantityChange,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
    );
  }
}

class FridgeTransactionUpdateTable
    extends _is.UpdateTable<FridgeTransactionTable> {
  FridgeTransactionUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> familyId(_is.UuidValue value) =>
      _is.ColumnValue(
        table.familyId,
        value,
      );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> foodItemId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.foodItemId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> measuringUnitId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.measuringUnitId,
    value,
  );

  _is.ColumnValue<double, double> quantityChange(double value) =>
      _is.ColumnValue(
        table.quantityChange,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime? value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class FridgeTransactionTable extends _is.Table<_is.UuidValue?> {
  FridgeTransactionTable({super.tableRelation})
    : super(tableName: 'fridge_transaction') {
    updateTable = FridgeTransactionUpdateTable(this);
    familyId = _is.ColumnUuid(
      'familyId',
      this,
    );
    foodItemId = _is.ColumnUuid(
      'foodItemId',
      this,
    );
    measuringUnitId = _is.ColumnUuid(
      'measuringUnitId',
      this,
    );
    quantityChange = _is.ColumnDouble(
      'quantityChange',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final FridgeTransactionUpdateTable updateTable;

  late final _is.ColumnUuid familyId;

  _i7t9z3g1.FamilyGroupTable? _family;

  late final _is.ColumnUuid foodItemId;

  _iqti4kgg.FoodItemTable? _foodItem;

  late final _is.ColumnUuid measuringUnitId;

  _ildps4zx.MeasuringUnitTable? _measuringUnit;

  late final _is.ColumnDouble quantityChange;

  late final _is.ColumnDateTime createdAt;

  _i7t9z3g1.FamilyGroupTable get family {
    if (_family != null) return _family!;
    _family = _is.createRelationTable(
      relationFieldName: 'family',
      field: FridgeTransaction.t.familyId,
      foreignField: _i7t9z3g1.FamilyGroup.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i7t9z3g1.FamilyGroupTable(tableRelation: foreignTableRelation),
    );
    return _family!;
  }

  _iqti4kgg.FoodItemTable get foodItem {
    if (_foodItem != null) return _foodItem!;
    _foodItem = _is.createRelationTable(
      relationFieldName: 'foodItem',
      field: FridgeTransaction.t.foodItemId,
      foreignField: _iqti4kgg.FoodItem.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iqti4kgg.FoodItemTable(tableRelation: foreignTableRelation),
    );
    return _foodItem!;
  }

  _ildps4zx.MeasuringUnitTable get measuringUnit {
    if (_measuringUnit != null) return _measuringUnit!;
    _measuringUnit = _is.createRelationTable(
      relationFieldName: 'measuringUnit',
      field: FridgeTransaction.t.measuringUnitId,
      foreignField: _ildps4zx.MeasuringUnit.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _ildps4zx.MeasuringUnitTable(tableRelation: foreignTableRelation),
    );
    return _measuringUnit!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    familyId,
    foodItemId,
    measuringUnitId,
    quantityChange,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'family') {
      return family;
    }
    if (relationField == 'foodItem') {
      return foodItem;
    }
    if (relationField == 'measuringUnit') {
      return measuringUnit;
    }
    return null;
  }
}

class FridgeTransactionInclude extends _is.IncludeObject {
  FridgeTransactionInclude._({
    _i7t9z3g1.FamilyGroupInclude? family,
    _iqti4kgg.FoodItemInclude? foodItem,
    _ildps4zx.MeasuringUnitInclude? measuringUnit,
  }) {
    _family = family;
    _foodItem = foodItem;
    _measuringUnit = measuringUnit;
  }

  _i7t9z3g1.FamilyGroupInclude? _family;

  _iqti4kgg.FoodItemInclude? _foodItem;

  _ildps4zx.MeasuringUnitInclude? _measuringUnit;

  @override
  Map<String, _is.Include?> get includes => {
    'family': _family,
    'foodItem': _foodItem,
    'measuringUnit': _measuringUnit,
  };

  @override
  _is.Table<_is.UuidValue?> get table => FridgeTransaction.t;
}

class FridgeTransactionIncludeList extends _is.IncludeList {
  FridgeTransactionIncludeList._({
    _is.WhereExpressionBuilder<FridgeTransactionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(FridgeTransaction.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => FridgeTransaction.t;
}

class FridgeTransactionRepository {
  const FridgeTransactionRepository._();

  final attachRow = const FridgeTransactionAttachRowRepository._();

  /// Returns a list of [FridgeTransaction]s matching the given query parameters.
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
  Future<List<FridgeTransaction>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FridgeTransactionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FridgeTransactionTable>? orderBy,
    _is.OrderByListBuilder<FridgeTransactionTable>? orderByList,
    _is.Transaction? transaction,
    FridgeTransactionInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<FridgeTransaction>(
      where: where?.call(FridgeTransaction.t),
      orderBy: orderBy?.call(FridgeTransaction.t),
      orderByList: orderByList?.call(FridgeTransaction.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [FridgeTransaction] matching the given query parameters.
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
  Future<FridgeTransaction?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FridgeTransactionTable>? where,
    int? offset,
    _is.OrderByBuilder<FridgeTransactionTable>? orderBy,
    _is.OrderByListBuilder<FridgeTransactionTable>? orderByList,
    _is.Transaction? transaction,
    FridgeTransactionInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<FridgeTransaction>(
      where: where?.call(FridgeTransaction.t),
      orderBy: orderBy?.call(FridgeTransaction.t),
      orderByList: orderByList?.call(FridgeTransaction.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [FridgeTransaction] by its [id] or null if no such row exists.
  Future<FridgeTransaction?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    FridgeTransactionInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<FridgeTransaction>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [FridgeTransaction]s in the list and returns the inserted rows.
  ///
  /// The returned [FridgeTransaction]s will have their `id` fields set.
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
  Future<List<FridgeTransaction>> insert(
    _is.DatabaseSession session,
    List<FridgeTransaction> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<FridgeTransaction>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [FridgeTransaction] and returns the inserted row.
  ///
  /// The returned [FridgeTransaction] will have its `id` field set.
  Future<FridgeTransaction> insertRow(
    _is.DatabaseSession session,
    FridgeTransaction row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<FridgeTransaction>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [FridgeTransaction]s in the list and returns the resulting rows.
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
  /// The returned [FridgeTransaction]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FridgeTransaction>> upsert(
    _is.DatabaseSession session,
    List<FridgeTransaction> rows, {
    required _is.ColumnSelections<FridgeTransactionTable> conflictColumns,
    _is.ColumnSelections<FridgeTransactionTable>? updateColumns,
    _is.WhereExpressionBuilder<FridgeTransactionTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<FridgeTransaction>(
      rows,
      conflictColumns: conflictColumns(FridgeTransaction.t),
      updateColumns: updateColumns?.call(FridgeTransaction.t),
      updateWhere: updateWhere?.call(FridgeTransaction.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [FridgeTransaction] and returns the resulting row.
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
  /// The returned [FridgeTransaction] will have its `id` field set.
  Future<FridgeTransaction?> upsertRow(
    _is.DatabaseSession session,
    FridgeTransaction row, {
    required _is.ColumnSelections<FridgeTransactionTable> conflictColumns,
    _is.ColumnSelections<FridgeTransactionTable>? updateColumns,
    _is.WhereExpressionBuilder<FridgeTransactionTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<FridgeTransaction>(
      row,
      conflictColumns: conflictColumns(FridgeTransaction.t),
      updateColumns: updateColumns?.call(FridgeTransaction.t),
      updateWhere: updateWhere?.call(FridgeTransaction.t),
      transaction: transaction,
    );
  }

  /// Updates all [FridgeTransaction]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FridgeTransaction>> update(
    _is.DatabaseSession session,
    List<FridgeTransaction> rows, {
    _is.ColumnSelections<FridgeTransactionTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<FridgeTransaction>(
      rows,
      columns: columns?.call(FridgeTransaction.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [FridgeTransaction]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<FridgeTransaction> updateRow(
    _is.DatabaseSession session,
    FridgeTransaction row, {
    _is.ColumnSelections<FridgeTransactionTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<FridgeTransaction>(
      row,
      columns: columns?.call(FridgeTransaction.t),
      transaction: transaction,
    );
  }

  /// Updates a single [FridgeTransaction] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<FridgeTransaction?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<FridgeTransactionUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<FridgeTransaction>(
      id,
      columnValues: columnValues(FridgeTransaction.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [FridgeTransaction]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<FridgeTransaction>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<FridgeTransactionUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<FridgeTransactionTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<FridgeTransactionTable>? orderBy,
    _is.OrderByListBuilder<FridgeTransactionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<FridgeTransaction>(
      columnValues: columnValues(FridgeTransaction.t.updateTable),
      where: where(FridgeTransaction.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(FridgeTransaction.t),
      orderByList: orderByList?.call(FridgeTransaction.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [FridgeTransaction]s in the list and returns the deleted rows.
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
  Future<List<FridgeTransaction>> delete(
    _is.DatabaseSession session,
    List<FridgeTransaction> rows, {
    _is.OrderByBuilder<FridgeTransactionTable>? orderBy,
    _is.OrderByListBuilder<FridgeTransactionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<FridgeTransaction>(
      rows,
      orderBy: orderBy?.call(FridgeTransaction.t),
      orderByList: orderByList?.call(FridgeTransaction.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [FridgeTransaction].
  Future<FridgeTransaction> deleteRow(
    _is.DatabaseSession session,
    FridgeTransaction row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<FridgeTransaction>(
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
  Future<List<FridgeTransaction>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FridgeTransactionTable> where,
    _is.OrderByBuilder<FridgeTransactionTable>? orderBy,
    _is.OrderByListBuilder<FridgeTransactionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<FridgeTransaction>(
      where: where(FridgeTransaction.t),
      orderBy: orderBy?.call(FridgeTransaction.t),
      orderByList: orderByList?.call(FridgeTransaction.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<FridgeTransactionTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<FridgeTransaction>(
      where: where?.call(FridgeTransaction.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [FridgeTransaction] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<FridgeTransactionTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<FridgeTransaction>(
      where: where(FridgeTransaction.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class FridgeTransactionAttachRowRepository {
  const FridgeTransactionAttachRowRepository._();

  /// Creates a relation between the given [FridgeTransaction] and [FamilyGroup]
  /// by setting the [FridgeTransaction]'s foreign key `familyId` to refer to the [FamilyGroup].
  Future<void> family(
    _is.DatabaseSession session,
    FridgeTransaction fridgeTransaction,
    _i7t9z3g1.FamilyGroup family, {
    _is.Transaction? transaction,
  }) async {
    if (fridgeTransaction.id == null) {
      throw ArgumentError.notNull('fridgeTransaction.id');
    }
    if (family.id == null) {
      throw ArgumentError.notNull('family.id');
    }

    var $fridgeTransaction = fridgeTransaction.copyWith(familyId: family.id);
    await session.db.updateRow<FridgeTransaction>(
      $fridgeTransaction,
      columns: [FridgeTransaction.t.familyId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [FridgeTransaction] and [FoodItem]
  /// by setting the [FridgeTransaction]'s foreign key `foodItemId` to refer to the [FoodItem].
  Future<void> foodItem(
    _is.DatabaseSession session,
    FridgeTransaction fridgeTransaction,
    _iqti4kgg.FoodItem foodItem, {
    _is.Transaction? transaction,
  }) async {
    if (fridgeTransaction.id == null) {
      throw ArgumentError.notNull('fridgeTransaction.id');
    }
    if (foodItem.id == null) {
      throw ArgumentError.notNull('foodItem.id');
    }

    var $fridgeTransaction = fridgeTransaction.copyWith(
      foodItemId: foodItem.id,
    );
    await session.db.updateRow<FridgeTransaction>(
      $fridgeTransaction,
      columns: [FridgeTransaction.t.foodItemId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [FridgeTransaction] and [MeasuringUnit]
  /// by setting the [FridgeTransaction]'s foreign key `measuringUnitId` to refer to the [MeasuringUnit].
  Future<void> measuringUnit(
    _is.DatabaseSession session,
    FridgeTransaction fridgeTransaction,
    _ildps4zx.MeasuringUnit measuringUnit, {
    _is.Transaction? transaction,
  }) async {
    if (fridgeTransaction.id == null) {
      throw ArgumentError.notNull('fridgeTransaction.id');
    }
    if (measuringUnit.id == null) {
      throw ArgumentError.notNull('measuringUnit.id');
    }

    var $fridgeTransaction = fridgeTransaction.copyWith(
      measuringUnitId: measuringUnit.id,
    );
    await session.db.updateRow<FridgeTransaction>(
      $fridgeTransaction,
      columns: [FridgeTransaction.t.measuringUnitId],
      transaction: transaction,
    );
  }
}
