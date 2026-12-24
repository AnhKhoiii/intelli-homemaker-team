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
import 'meal_recipe.dart' as _i4hta2am;

abstract class MealRecipeBookmark
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MealRecipeBookmark._({
    this.id,
    required this.recipeId,
    this.recipe,
    required this.appUserId,
    this.appUser,
    this.createdAt,
  });

  factory MealRecipeBookmark({
    _isc.UuidValue? id,
    required _isc.UuidValue recipeId,
    _i4hta2am.MealRecipe? recipe,
    required int appUserId,
    _i2j2xfrn.AppUser? appUser,
    DateTime? createdAt,
  }) = _MealRecipeBookmarkImpl;

  factory MealRecipeBookmark.fromJson(Map<String, dynamic> jsonSerialization) {
    return MealRecipeBookmark(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      recipeId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['recipeId'],
      ),
      recipe: jsonSerialization['recipe'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i4hta2am.MealRecipe>(
              jsonSerialization['recipe'],
            ),
      appUserId: jsonSerialization['appUserId'] as int,
      appUser: jsonSerialization['appUser'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i2j2xfrn.AppUser>(
              jsonSerialization['appUser'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  _isc.UuidValue recipeId;

  _i4hta2am.MealRecipe? recipe;

  int appUserId;

  _i2j2xfrn.AppUser? appUser;

  DateTime? createdAt;

  /// Returns a shallow copy of this [MealRecipeBookmark]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MealRecipeBookmark copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? recipeId,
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MealRecipeBookmarkImpl extends MealRecipeBookmark {
  _MealRecipeBookmarkImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue recipeId,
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
  @_isc.useResult
  @override
  MealRecipeBookmark copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? recipeId,
    Object? recipe = _Undefined,
    int? appUserId,
    Object? appUser = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return MealRecipeBookmark(
      id: id is _isc.UuidValue? ? id : this.id,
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
