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
import 'family_group.dart' as _i7t9z3g1;
import 'food_item.dart' as _iqti4kgg;
import 'measuring_unit.dart' as _ildps4zx;

abstract class FridgeTransaction
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
    _isc.UuidValue? id,
    required _isc.UuidValue familyId,
    _i7t9z3g1.FamilyGroup? family,
    required _isc.UuidValue foodItemId,
    _iqti4kgg.FoodItem? foodItem,
    required _isc.UuidValue measuringUnitId,
    _ildps4zx.MeasuringUnit? measuringUnit,
    required double quantityChange,
    DateTime? createdAt,
  }) = _FridgeTransactionImpl;

  factory FridgeTransaction.fromJson(Map<String, dynamic> jsonSerialization) {
    return FridgeTransaction(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      familyId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['familyId'],
      ),
      family: jsonSerialization['family'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i7t9z3g1.FamilyGroup>(
              jsonSerialization['family'],
            ),
      foodItemId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['foodItemId'],
      ),
      foodItem: jsonSerialization['foodItem'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_iqti4kgg.FoodItem>(
              jsonSerialization['foodItem'],
            ),
      measuringUnitId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['measuringUnitId'],
      ),
      measuringUnit: jsonSerialization['measuringUnit'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_ildps4zx.MeasuringUnit>(
              jsonSerialization['measuringUnit'],
            ),
      quantityChange: (jsonSerialization['quantityChange'] as num).toDouble(),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  _isc.UuidValue familyId;

  _i7t9z3g1.FamilyGroup? family;

  _isc.UuidValue foodItemId;

  _iqti4kgg.FoodItem? foodItem;

  _isc.UuidValue measuringUnitId;

  _ildps4zx.MeasuringUnit? measuringUnit;

  double quantityChange;

  DateTime? createdAt;

  /// Returns a shallow copy of this [FridgeTransaction]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FridgeTransaction copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? familyId,
    _i7t9z3g1.FamilyGroup? family,
    _isc.UuidValue? foodItemId,
    _iqti4kgg.FoodItem? foodItem,
    _isc.UuidValue? measuringUnitId,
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FridgeTransactionImpl extends FridgeTransaction {
  _FridgeTransactionImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue familyId,
    _i7t9z3g1.FamilyGroup? family,
    required _isc.UuidValue foodItemId,
    _iqti4kgg.FoodItem? foodItem,
    required _isc.UuidValue measuringUnitId,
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
  @_isc.useResult
  @override
  FridgeTransaction copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? familyId,
    Object? family = _Undefined,
    _isc.UuidValue? foodItemId,
    Object? foodItem = _Undefined,
    _isc.UuidValue? measuringUnitId,
    Object? measuringUnit = _Undefined,
    double? quantityChange,
    Object? createdAt = _Undefined,
  }) {
    return FridgeTransaction(
      id: id is _isc.UuidValue? ? id : this.id,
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
