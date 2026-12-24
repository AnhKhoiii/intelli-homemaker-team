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
import 'food_item_instance.dart' as _intjia2q;
import 'meal_recipe_step.dart' as _i19tcbi3;

abstract class MealRecipe
    implements _is.TableRow<_is.UuidValue?>, _is.ProtocolSerialization {
  MealRecipe._({
    this.id,
    String? name,
    this.description,
    this.mealType,
    this.prepTimeMinutes,
    this.servings,
    this.creatorId,
    this.creator,
    this.familyGroupId,
    this.familyGroup,
    bool? isPublic,
    required this.ingredients,
    required this.step,
    this.createdAt,
    this.creatorName,
  }) : name = name ?? '',
       isPublic = isPublic ?? false;

  factory MealRecipe({
    _is.UuidValue? id,
    String? name,
    String? description,
    String? mealType,
    int? prepTimeMinutes,
    int? servings,
    int? creatorId,
    _i2j2xfrn.AppUser? creator,
    _is.UuidValue? familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    bool? isPublic,
    required List<_intjia2q.FoodItemInstance> ingredients,
    required List<_i19tcbi3.MealRecipeStep> step,
    DateTime? createdAt,
    String? creatorName,
  }) = _MealRecipeImpl;

  factory MealRecipe.fromJson(Map<String, dynamic> jsonSerialization) {
    return MealRecipe(
      id: jsonSerialization['id'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String?,
      description: jsonSerialization['description'] as String?,
      mealType: jsonSerialization['mealType'] as String?,
      prepTimeMinutes: jsonSerialization['prepTimeMinutes'] as int?,
      servings: jsonSerialization['servings'] as int?,
      creatorId: jsonSerialization['creatorId'] as int?,
      creator: jsonSerialization['creator'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['creator'],
            ),
      familyGroupId: jsonSerialization['familyGroupId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['familyGroupId'],
            ),
      familyGroup: jsonSerialization['familyGroup'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_i7t9z3g1.FamilyGroup>(
              jsonSerialization['familyGroup'],
            ),
      isPublic: jsonSerialization['isPublic'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isPublic']),
      ingredients: _i6dd99fd.Protocol()
          .deserialize<List<_intjia2q.FoodItemInstance>>(
            jsonSerialization['ingredients'],
          ),
      step: _i6dd99fd.Protocol().deserialize<List<_i19tcbi3.MealRecipeStep>>(
        jsonSerialization['step'],
      ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      creatorName: jsonSerialization['creatorName'] as String?,
    );
  }

  static final t = MealRecipeTable();

  static const db = MealRecipeRepository._();

  @override
  _is.UuidValue? id;

  String name;

  String? description;

  String? mealType;

  int? prepTimeMinutes;

  int? servings;

  int? creatorId;

  _i2j2xfrn.AppUser? creator;

  _is.UuidValue? familyGroupId;

  _i7t9z3g1.FamilyGroup? familyGroup;

  bool isPublic;

  List<_intjia2q.FoodItemInstance> ingredients;

  List<_i19tcbi3.MealRecipeStep> step;

  DateTime? createdAt;

  String? creatorName;

  @override
  _is.Table<_is.UuidValue?> get table => t;

  /// Returns a shallow copy of this [MealRecipe]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MealRecipe copyWith({
    _is.UuidValue? id,
    String? name,
    String? description,
    String? mealType,
    int? prepTimeMinutes,
    int? servings,
    int? creatorId,
    _i2j2xfrn.AppUser? creator,
    _is.UuidValue? familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    bool? isPublic,
    List<_intjia2q.FoodItemInstance>? ingredients,
    List<_i19tcbi3.MealRecipeStep>? step,
    DateTime? createdAt,
    String? creatorName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MealRecipe',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      if (description != null) 'description': description,
      if (mealType != null) 'mealType': mealType,
      if (prepTimeMinutes != null) 'prepTimeMinutes': prepTimeMinutes,
      if (servings != null) 'servings': servings,
      if (creatorId != null) 'creatorId': creatorId,
      if (creator != null) 'creator': creator?.toJson(),
      if (familyGroupId != null) 'familyGroupId': familyGroupId?.toJson(),
      if (familyGroup != null) 'familyGroup': familyGroup?.toJson(),
      'isPublic': isPublic,
      'ingredients': ingredients.toJson(valueToJson: (v) => v.toJson()),
      'step': step.toJson(valueToJson: (v) => v.toJson()),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
      if (creatorName != null) 'creatorName': creatorName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MealRecipe',
      if (id != null) 'id': id?.toJson(),
      'name': name,
      if (description != null) 'description': description,
      if (mealType != null) 'mealType': mealType,
      if (prepTimeMinutes != null) 'prepTimeMinutes': prepTimeMinutes,
      if (servings != null) 'servings': servings,
      if (creatorId != null) 'creatorId': creatorId,
      if (creator != null) 'creator': creator?.toJsonForProtocol(),
      if (familyGroupId != null) 'familyGroupId': familyGroupId?.toJson(),
      if (familyGroup != null) 'familyGroup': familyGroup?.toJsonForProtocol(),
      'isPublic': isPublic,
      'ingredients': ingredients.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'step': step.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
      if (creatorName != null) 'creatorName': creatorName,
    };
  }

  static MealRecipeInclude include({
    _i2j2xfrn.AppUserInclude? creator,
    _i7t9z3g1.FamilyGroupInclude? familyGroup,
  }) {
    return MealRecipeInclude._(
      creator: creator,
      familyGroup: familyGroup,
    );
  }

  static MealRecipeIncludeList includeList({
    _is.WhereExpressionBuilder<MealRecipeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MealRecipeTable>? orderBy,
    _is.OrderByListBuilder<MealRecipeTable>? orderByList,
    MealRecipeInclude? include,
  }) {
    return MealRecipeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MealRecipe.t),
      orderByList: orderByList?.call(MealRecipe.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MealRecipeImpl extends MealRecipe {
  _MealRecipeImpl({
    _is.UuidValue? id,
    String? name,
    String? description,
    String? mealType,
    int? prepTimeMinutes,
    int? servings,
    int? creatorId,
    _i2j2xfrn.AppUser? creator,
    _is.UuidValue? familyGroupId,
    _i7t9z3g1.FamilyGroup? familyGroup,
    bool? isPublic,
    required List<_intjia2q.FoodItemInstance> ingredients,
    required List<_i19tcbi3.MealRecipeStep> step,
    DateTime? createdAt,
    String? creatorName,
  }) : super._(
         id: id,
         name: name,
         description: description,
         mealType: mealType,
         prepTimeMinutes: prepTimeMinutes,
         servings: servings,
         creatorId: creatorId,
         creator: creator,
         familyGroupId: familyGroupId,
         familyGroup: familyGroup,
         isPublic: isPublic,
         ingredients: ingredients,
         step: step,
         createdAt: createdAt,
         creatorName: creatorName,
       );

  /// Returns a shallow copy of this [MealRecipe]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MealRecipe copyWith({
    Object? id = _Undefined,
    String? name,
    Object? description = _Undefined,
    Object? mealType = _Undefined,
    Object? prepTimeMinutes = _Undefined,
    Object? servings = _Undefined,
    Object? creatorId = _Undefined,
    Object? creator = _Undefined,
    Object? familyGroupId = _Undefined,
    Object? familyGroup = _Undefined,
    bool? isPublic,
    List<_intjia2q.FoodItemInstance>? ingredients,
    List<_i19tcbi3.MealRecipeStep>? step,
    Object? createdAt = _Undefined,
    Object? creatorName = _Undefined,
  }) {
    return MealRecipe(
      id: id is _is.UuidValue? ? id : this.id,
      name: name ?? this.name,
      description: description is String? ? description : this.description,
      mealType: mealType is String? ? mealType : this.mealType,
      prepTimeMinutes: prepTimeMinutes is int?
          ? prepTimeMinutes
          : this.prepTimeMinutes,
      servings: servings is int? ? servings : this.servings,
      creatorId: creatorId is int? ? creatorId : this.creatorId,
      creator: creator is _i2j2xfrn.AppUser?
          ? creator
          : this.creator?.copyWith(),
      familyGroupId: familyGroupId is _is.UuidValue?
          ? familyGroupId
          : this.familyGroupId,
      familyGroup: familyGroup is _i7t9z3g1.FamilyGroup?
          ? familyGroup
          : this.familyGroup?.copyWith(),
      isPublic: isPublic ?? this.isPublic,
      ingredients:
          ingredients ?? this.ingredients.map((e0) => e0.copyWith()).toList(),
      step: step ?? this.step.map((e0) => e0.copyWith()).toList(),
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
      creatorName: creatorName is String? ? creatorName : this.creatorName,
    );
  }
}

class MealRecipeUpdateTable extends _is.UpdateTable<MealRecipeTable> {
  MealRecipeUpdateTable(super.table);

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> description(String? value) => _is.ColumnValue(
    table.description,
    value,
  );

  _is.ColumnValue<String, String> mealType(String? value) => _is.ColumnValue(
    table.mealType,
    value,
  );

  _is.ColumnValue<int, int> prepTimeMinutes(int? value) => _is.ColumnValue(
    table.prepTimeMinutes,
    value,
  );

  _is.ColumnValue<int, int> servings(int? value) => _is.ColumnValue(
    table.servings,
    value,
  );

  _is.ColumnValue<int, int> creatorId(int? value) => _is.ColumnValue(
    table.creatorId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> familyGroupId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.familyGroupId,
    value,
  );

  _is.ColumnValue<bool, bool> isPublic(bool value) => _is.ColumnValue(
    table.isPublic,
    value,
  );

  _is.ColumnValue<
    List<_intjia2q.FoodItemInstance>,
    List<_intjia2q.FoodItemInstance>
  >
  ingredients(List<_intjia2q.FoodItemInstance> value) => _is.ColumnValue(
    table.ingredients,
    value,
  );

  _is.ColumnValue<
    List<_i19tcbi3.MealRecipeStep>,
    List<_i19tcbi3.MealRecipeStep>
  >
  step(List<_i19tcbi3.MealRecipeStep> value) => _is.ColumnValue(
    table.step,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime? value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class MealRecipeTable extends _is.Table<_is.UuidValue?> {
  MealRecipeTable({super.tableRelation}) : super(tableName: 'meal_recipe') {
    updateTable = MealRecipeUpdateTable(this);
    name = _is.ColumnString(
      'name',
      this,
      hasDefault: true,
    );
    description = _is.ColumnString(
      'description',
      this,
      hasDefault: true,
    );
    mealType = _is.ColumnString(
      'mealType',
      this,
      hasDefault: true,
    );
    prepTimeMinutes = _is.ColumnInt(
      'prepTimeMinutes',
      this,
      hasDefault: true,
    );
    servings = _is.ColumnInt(
      'servings',
      this,
      hasDefault: true,
    );
    creatorId = _is.ColumnInt(
      'creatorId',
      this,
    );
    familyGroupId = _is.ColumnUuid(
      'familyGroupId',
      this,
    );
    isPublic = _is.ColumnBool(
      'isPublic',
      this,
      hasDefault: true,
    );
    ingredients = _is.ColumnSerializable<List<_intjia2q.FoodItemInstance>>(
      'ingredients',
      this,
    );
    step = _is.ColumnSerializable<List<_i19tcbi3.MealRecipeStep>>(
      'step',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final MealRecipeUpdateTable updateTable;

  late final _is.ColumnString name;

  late final _is.ColumnString description;

  late final _is.ColumnString mealType;

  late final _is.ColumnInt prepTimeMinutes;

  late final _is.ColumnInt servings;

  late final _is.ColumnInt creatorId;

  _i2j2xfrn.AppUserTable? _creator;

  late final _is.ColumnUuid familyGroupId;

  _i7t9z3g1.FamilyGroupTable? _familyGroup;

  late final _is.ColumnBool isPublic;

  late final _is.ColumnSerializable<List<_intjia2q.FoodItemInstance>>
  ingredients;

  late final _is.ColumnSerializable<List<_i19tcbi3.MealRecipeStep>> step;

  late final _is.ColumnDateTime createdAt;

  _i2j2xfrn.AppUserTable get creator {
    if (_creator != null) return _creator!;
    _creator = _is.createRelationTable(
      relationFieldName: 'creator',
      field: MealRecipe.t.creatorId,
      foreignField: _i2j2xfrn.AppUser.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i2j2xfrn.AppUserTable(tableRelation: foreignTableRelation),
    );
    return _creator!;
  }

  _i7t9z3g1.FamilyGroupTable get familyGroup {
    if (_familyGroup != null) return _familyGroup!;
    _familyGroup = _is.createRelationTable(
      relationFieldName: 'familyGroup',
      field: MealRecipe.t.familyGroupId,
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
    name,
    description,
    mealType,
    prepTimeMinutes,
    servings,
    creatorId,
    familyGroupId,
    isPublic,
    ingredients,
    step,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'creator') {
      return creator;
    }
    if (relationField == 'familyGroup') {
      return familyGroup;
    }
    return null;
  }
}

class MealRecipeInclude extends _is.IncludeObject {
  MealRecipeInclude._({
    _i2j2xfrn.AppUserInclude? creator,
    _i7t9z3g1.FamilyGroupInclude? familyGroup,
  }) {
    _creator = creator;
    _familyGroup = familyGroup;
  }

  _i2j2xfrn.AppUserInclude? _creator;

  _i7t9z3g1.FamilyGroupInclude? _familyGroup;

  @override
  Map<String, _is.Include?> get includes => {
    'creator': _creator,
    'familyGroup': _familyGroup,
  };

  @override
  _is.Table<_is.UuidValue?> get table => MealRecipe.t;
}

class MealRecipeIncludeList extends _is.IncludeList {
  MealRecipeIncludeList._({
    _is.WhereExpressionBuilder<MealRecipeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MealRecipe.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<_is.UuidValue?> get table => MealRecipe.t;
}

class MealRecipeRepository {
  const MealRecipeRepository._();

  final attachRow = const MealRecipeAttachRowRepository._();

  final detachRow = const MealRecipeDetachRowRepository._();

  /// Returns a list of [MealRecipe]s matching the given query parameters.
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
  Future<List<MealRecipe>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MealRecipeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MealRecipeTable>? orderBy,
    _is.OrderByListBuilder<MealRecipeTable>? orderByList,
    _is.Transaction? transaction,
    MealRecipeInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MealRecipe>(
      where: where?.call(MealRecipe.t),
      orderBy: orderBy?.call(MealRecipe.t),
      orderByList: orderByList?.call(MealRecipe.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [MealRecipe] matching the given query parameters.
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
  Future<MealRecipe?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MealRecipeTable>? where,
    int? offset,
    _is.OrderByBuilder<MealRecipeTable>? orderBy,
    _is.OrderByListBuilder<MealRecipeTable>? orderByList,
    _is.Transaction? transaction,
    MealRecipeInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MealRecipe>(
      where: where?.call(MealRecipe.t),
      orderBy: orderBy?.call(MealRecipe.t),
      orderByList: orderByList?.call(MealRecipe.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MealRecipe] by its [id] or null if no such row exists.
  Future<MealRecipe?> findById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    _is.Transaction? transaction,
    MealRecipeInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MealRecipe>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MealRecipe]s in the list and returns the inserted rows.
  ///
  /// The returned [MealRecipe]s will have their `id` fields set.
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
  Future<List<MealRecipe>> insert(
    _is.DatabaseSession session,
    List<MealRecipe> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MealRecipe>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MealRecipe] and returns the inserted row.
  ///
  /// The returned [MealRecipe] will have its `id` field set.
  Future<MealRecipe> insertRow(
    _is.DatabaseSession session,
    MealRecipe row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<MealRecipe>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [MealRecipe]s in the list and returns the resulting rows.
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
  /// The returned [MealRecipe]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MealRecipe>> upsert(
    _is.DatabaseSession session,
    List<MealRecipe> rows, {
    required _is.ColumnSelections<MealRecipeTable> conflictColumns,
    _is.ColumnSelections<MealRecipeTable>? updateColumns,
    _is.WhereExpressionBuilder<MealRecipeTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MealRecipe>(
      rows,
      conflictColumns: conflictColumns(MealRecipe.t),
      updateColumns: updateColumns?.call(MealRecipe.t),
      updateWhere: updateWhere?.call(MealRecipe.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MealRecipe] and returns the resulting row.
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
  /// The returned [MealRecipe] will have its `id` field set.
  Future<MealRecipe?> upsertRow(
    _is.DatabaseSession session,
    MealRecipe row, {
    required _is.ColumnSelections<MealRecipeTable> conflictColumns,
    _is.ColumnSelections<MealRecipeTable>? updateColumns,
    _is.WhereExpressionBuilder<MealRecipeTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MealRecipe>(
      row,
      conflictColumns: conflictColumns(MealRecipe.t),
      updateColumns: updateColumns?.call(MealRecipe.t),
      updateWhere: updateWhere?.call(MealRecipe.t),
      transaction: transaction,
    );
  }

  /// Updates all [MealRecipe]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MealRecipe>> update(
    _is.DatabaseSession session,
    List<MealRecipe> rows, {
    _is.ColumnSelections<MealRecipeTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MealRecipe>(
      rows,
      columns: columns?.call(MealRecipe.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MealRecipe]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MealRecipe> updateRow(
    _is.DatabaseSession session,
    MealRecipe row, {
    _is.ColumnSelections<MealRecipeTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<MealRecipe>(
      row,
      columns: columns?.call(MealRecipe.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MealRecipe] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MealRecipe?> updateById(
    _is.DatabaseSession session,
    _is.UuidValue id, {
    required _is.ColumnValueListBuilder<MealRecipeUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<MealRecipe>(
      id,
      columnValues: columnValues(MealRecipe.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MealRecipe]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MealRecipe>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<MealRecipeUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<MealRecipeTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MealRecipeTable>? orderBy,
    _is.OrderByListBuilder<MealRecipeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MealRecipe>(
      columnValues: columnValues(MealRecipe.t.updateTable),
      where: where(MealRecipe.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MealRecipe.t),
      orderByList: orderByList?.call(MealRecipe.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MealRecipe]s in the list and returns the deleted rows.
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
  Future<List<MealRecipe>> delete(
    _is.DatabaseSession session,
    List<MealRecipe> rows, {
    _is.OrderByBuilder<MealRecipeTable>? orderBy,
    _is.OrderByListBuilder<MealRecipeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MealRecipe>(
      rows,
      orderBy: orderBy?.call(MealRecipe.t),
      orderByList: orderByList?.call(MealRecipe.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MealRecipe].
  Future<MealRecipe> deleteRow(
    _is.DatabaseSession session,
    MealRecipe row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MealRecipe>(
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
  Future<List<MealRecipe>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MealRecipeTable> where,
    _is.OrderByBuilder<MealRecipeTable>? orderBy,
    _is.OrderByListBuilder<MealRecipeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MealRecipe>(
      where: where(MealRecipe.t),
      orderBy: orderBy?.call(MealRecipe.t),
      orderByList: orderByList?.call(MealRecipe.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MealRecipeTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<MealRecipe>(
      where: where?.call(MealRecipe.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MealRecipe] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MealRecipeTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MealRecipe>(
      where: where(MealRecipe.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class MealRecipeAttachRowRepository {
  const MealRecipeAttachRowRepository._();

  /// Creates a relation between the given [MealRecipe] and [AppUser]
  /// by setting the [MealRecipe]'s foreign key `creatorId` to refer to the [AppUser].
  Future<void> creator(
    _is.DatabaseSession session,
    MealRecipe mealRecipe,
    _i2j2xfrn.AppUser creator, {
    _is.Transaction? transaction,
  }) async {
    if (mealRecipe.id == null) {
      throw ArgumentError.notNull('mealRecipe.id');
    }
    if (creator.id == null) {
      throw ArgumentError.notNull('creator.id');
    }

    var $mealRecipe = mealRecipe.copyWith(creatorId: creator.id);
    await session.db.updateRow<MealRecipe>(
      $mealRecipe,
      columns: [MealRecipe.t.creatorId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [MealRecipe] and [FamilyGroup]
  /// by setting the [MealRecipe]'s foreign key `familyGroupId` to refer to the [FamilyGroup].
  Future<void> familyGroup(
    _is.DatabaseSession session,
    MealRecipe mealRecipe,
    _i7t9z3g1.FamilyGroup familyGroup, {
    _is.Transaction? transaction,
  }) async {
    if (mealRecipe.id == null) {
      throw ArgumentError.notNull('mealRecipe.id');
    }
    if (familyGroup.id == null) {
      throw ArgumentError.notNull('familyGroup.id');
    }

    var $mealRecipe = mealRecipe.copyWith(familyGroupId: familyGroup.id);
    await session.db.updateRow<MealRecipe>(
      $mealRecipe,
      columns: [MealRecipe.t.familyGroupId],
      transaction: transaction,
    );
  }
}

class MealRecipeDetachRowRepository {
  const MealRecipeDetachRowRepository._();

  /// Detaches the relation between this [MealRecipe] and the [AppUser] set in `creator`
  /// by setting the [MealRecipe]'s foreign key `creatorId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> creator(
    _is.DatabaseSession session,
    MealRecipe mealRecipe, {
    _is.Transaction? transaction,
  }) async {
    if (mealRecipe.id == null) {
      throw ArgumentError.notNull('mealRecipe.id');
    }

    var $mealRecipe = mealRecipe.copyWith(creatorId: null);
    await session.db.updateRow<MealRecipe>(
      $mealRecipe,
      columns: [MealRecipe.t.creatorId],
      transaction: transaction,
    );
  }

  /// Detaches the relation between this [MealRecipe] and the [FamilyGroup] set in `familyGroup`
  /// by setting the [MealRecipe]'s foreign key `familyGroupId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> familyGroup(
    _is.DatabaseSession session,
    MealRecipe mealRecipe, {
    _is.Transaction? transaction,
  }) async {
    if (mealRecipe.id == null) {
      throw ArgumentError.notNull('mealRecipe.id');
    }

    var $mealRecipe = mealRecipe.copyWith(familyGroupId: null);
    await session.db.updateRow<MealRecipe>(
      $mealRecipe,
      columns: [MealRecipe.t.familyGroupId],
      transaction: transaction,
    );
  }
}
