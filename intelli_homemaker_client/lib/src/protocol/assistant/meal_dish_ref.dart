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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Một món trong bữa ăn: công thức đã lưu (`recipeId`) hoặc món tự do (chỉ có tên).
abstract class MealDishRef
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MealDishRef._({
    this.recipeId,
    required this.name,
  });

  factory MealDishRef({
    _isc.UuidValue? recipeId,
    required String name,
  }) = _MealDishRefImpl;

  factory MealDishRef.fromJson(Map<String, dynamic> jsonSerialization) {
    return MealDishRef(
      recipeId: jsonSerialization['recipeId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['recipeId']),
      name: jsonSerialization['name'] as String,
    );
  }

  _isc.UuidValue? recipeId;

  String name;

  /// Returns a shallow copy of this [MealDishRef]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MealDishRef copyWith({
    _isc.UuidValue? recipeId,
    String? name,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MealDishRef',
      if (recipeId != null) 'recipeId': recipeId?.toJson(),
      'name': name,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MealDishRef',
      if (recipeId != null) 'recipeId': recipeId?.toJson(),
      'name': name,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MealDishRefImpl extends MealDishRef {
  _MealDishRefImpl({
    _isc.UuidValue? recipeId,
    required String name,
  }) : super._(
         recipeId: recipeId,
         name: name,
       );

  /// Returns a shallow copy of this [MealDishRef]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MealDishRef copyWith({
    Object? recipeId = _Undefined,
    String? name,
  }) {
    return MealDishRef(
      recipeId: recipeId is _isc.UuidValue? ? recipeId : this.recipeId,
      name: name ?? this.name,
    );
  }
}
