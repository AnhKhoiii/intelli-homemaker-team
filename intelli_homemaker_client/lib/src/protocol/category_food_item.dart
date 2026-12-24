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
import 'category.dart' as _issw2w8j;
import 'food_item.dart' as _iqti4kgg;

abstract class CategoryFoodItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CategoryFoodItem._({
    this.id,
    required this.categoryId,
    this.category,
    required this.foodItemId,
    this.foodItem,
    this.createdAt,
  });

  factory CategoryFoodItem({
    _isc.UuidValue? id,
    required _isc.UuidValue categoryId,
    _issw2w8j.Category? category,
    required _isc.UuidValue foodItemId,
    _iqti4kgg.FoodItem? foodItem,
    DateTime? createdAt,
  }) = _CategoryFoodItemImpl;

  factory CategoryFoodItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return CategoryFoodItem(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      categoryId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['categoryId'],
      ),
      category: jsonSerialization['category'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_issw2w8j.Category>(
              jsonSerialization['category'],
            ),
      foodItemId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['foodItemId'],
      ),
      foodItem: jsonSerialization['foodItem'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_iqti4kgg.FoodItem>(
              jsonSerialization['foodItem'],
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

  _isc.UuidValue categoryId;

  _issw2w8j.Category? category;

  _isc.UuidValue foodItemId;

  _iqti4kgg.FoodItem? foodItem;

  DateTime? createdAt;

  /// Returns a shallow copy of this [CategoryFoodItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CategoryFoodItem copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? categoryId,
    _issw2w8j.Category? category,
    _isc.UuidValue? foodItemId,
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CategoryFoodItemImpl extends CategoryFoodItem {
  _CategoryFoodItemImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue categoryId,
    _issw2w8j.Category? category,
    required _isc.UuidValue foodItemId,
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
  @_isc.useResult
  @override
  CategoryFoodItem copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? categoryId,
    Object? category = _Undefined,
    _isc.UuidValue? foodItemId,
    Object? foodItem = _Undefined,
    Object? createdAt = _Undefined,
  }) {
    return CategoryFoodItem(
      id: id is _isc.UuidValue? ? id : this.id,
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
