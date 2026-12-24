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
import 'package:intelli_homemaker_client/src/protocol/protocol.dart'
    as _ihwr3b3k;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'app_user.dart' as _i2j2xfrn;
import 'family_group.dart' as _i7t9z3g1;
import 'food_item_instance.dart' as _intjia2q;
import 'meal_recipe_step.dart' as _i19tcbi3;

abstract class MealRecipe
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
    _isc.UuidValue? id,
    String? name,
    String? description,
    String? mealType,
    int? prepTimeMinutes,
    int? servings,
    int? creatorId,
    _i2j2xfrn.AppUser? creator,
    _isc.UuidValue? familyGroupId,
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
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      name: jsonSerialization['name'] as String?,
      description: jsonSerialization['description'] as String?,
      mealType: jsonSerialization['mealType'] as String?,
      prepTimeMinutes: jsonSerialization['prepTimeMinutes'] as int?,
      servings: jsonSerialization['servings'] as int?,
      creatorId: jsonSerialization['creatorId'] as int?,
      creator: jsonSerialization['creator'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['creator'],
            ),
      familyGroupId: jsonSerialization['familyGroupId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['familyGroupId'],
            ),
      familyGroup: jsonSerialization['familyGroup'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i7t9z3g1.FamilyGroup>(
              jsonSerialization['familyGroup'],
            ),
      isPublic: jsonSerialization['isPublic'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isPublic']),
      ingredients: _ihwr3b3k.Protocol()
          .deserialize<List<_intjia2q.FoodItemInstance>>(
            jsonSerialization['ingredients'],
          ),
      step: _ihwr3b3k.Protocol().deserialize<List<_i19tcbi3.MealRecipeStep>>(
        jsonSerialization['step'],
      ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      creatorName: jsonSerialization['creatorName'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  String name;

  String? description;

  String? mealType;

  int? prepTimeMinutes;

  int? servings;

  int? creatorId;

  _i2j2xfrn.AppUser? creator;

  _isc.UuidValue? familyGroupId;

  _i7t9z3g1.FamilyGroup? familyGroup;

  bool isPublic;

  List<_intjia2q.FoodItemInstance> ingredients;

  List<_i19tcbi3.MealRecipeStep> step;

  DateTime? createdAt;

  String? creatorName;

  /// Returns a shallow copy of this [MealRecipe]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MealRecipe copyWith({
    _isc.UuidValue? id,
    String? name,
    String? description,
    String? mealType,
    int? prepTimeMinutes,
    int? servings,
    int? creatorId,
    _i2j2xfrn.AppUser? creator,
    _isc.UuidValue? familyGroupId,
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MealRecipeImpl extends MealRecipe {
  _MealRecipeImpl({
    _isc.UuidValue? id,
    String? name,
    String? description,
    String? mealType,
    int? prepTimeMinutes,
    int? servings,
    int? creatorId,
    _i2j2xfrn.AppUser? creator,
    _isc.UuidValue? familyGroupId,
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
  @_isc.useResult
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
      id: id is _isc.UuidValue? ? id : this.id,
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
      familyGroupId: familyGroupId is _isc.UuidValue?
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
