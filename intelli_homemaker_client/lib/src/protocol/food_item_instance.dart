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
import 'food_item.dart' as _iqti4kgg;
import 'measuring_unit.dart' as _ildps4zx;

abstract class FoodItemInstance
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FoodItemInstance._({
    this.foodItem,
    double? quantity,
    this.measuringUnit,
  }) : quantity = quantity ?? 0.0;

  factory FoodItemInstance({
    _iqti4kgg.FoodItem? foodItem,
    double? quantity,
    _ildps4zx.MeasuringUnit? measuringUnit,
  }) = _FoodItemInstanceImpl;

  factory FoodItemInstance.fromJson(Map<String, dynamic> jsonSerialization) {
    return FoodItemInstance(
      foodItem: jsonSerialization['foodItem'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_iqti4kgg.FoodItem>(
              jsonSerialization['foodItem'],
            ),
      quantity: (jsonSerialization['quantity'] as num?)?.toDouble(),
      measuringUnit: jsonSerialization['measuringUnit'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_ildps4zx.MeasuringUnit>(
              jsonSerialization['measuringUnit'],
            ),
    );
  }

  _iqti4kgg.FoodItem? foodItem;

  double quantity;

  _ildps4zx.MeasuringUnit? measuringUnit;

  /// Returns a shallow copy of this [FoodItemInstance]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FoodItemInstance copyWith({
    _iqti4kgg.FoodItem? foodItem,
    double? quantity,
    _ildps4zx.MeasuringUnit? measuringUnit,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FoodItemInstance',
      if (foodItem != null) 'foodItem': foodItem?.toJson(),
      'quantity': quantity,
      if (measuringUnit != null) 'measuringUnit': measuringUnit?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FoodItemInstance',
      if (foodItem != null) 'foodItem': foodItem?.toJsonForProtocol(),
      'quantity': quantity,
      if (measuringUnit != null)
        'measuringUnit': measuringUnit?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FoodItemInstanceImpl extends FoodItemInstance {
  _FoodItemInstanceImpl({
    _iqti4kgg.FoodItem? foodItem,
    double? quantity,
    _ildps4zx.MeasuringUnit? measuringUnit,
  }) : super._(
         foodItem: foodItem,
         quantity: quantity,
         measuringUnit: measuringUnit,
       );

  /// Returns a shallow copy of this [FoodItemInstance]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FoodItemInstance copyWith({
    Object? foodItem = _Undefined,
    double? quantity,
    Object? measuringUnit = _Undefined,
  }) {
    return FoodItemInstance(
      foodItem: foodItem is _iqti4kgg.FoodItem?
          ? foodItem
          : this.foodItem?.copyWith(),
      quantity: quantity ?? this.quantity,
      measuringUnit: measuringUnit is _ildps4zx.MeasuringUnit?
          ? measuringUnit
          : this.measuringUnit?.copyWith(),
    );
  }
}
