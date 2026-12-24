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
import '../measuring_unit.dart' as _im21fhz1;

/// Một dòng tủ có thể chọn để trừ, với số lượng lúc tạo thẻ.
abstract class FridgeStockOption
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FridgeStockOption._({
    required this.fridgeItemId,
    required this.quantity,
    required this.measuringUnit,
    this.expiry,
  });

  factory FridgeStockOption({
    required _isc.UuidValue fridgeItemId,
    required double quantity,
    required _im21fhz1.MeasuringUnit measuringUnit,
    DateTime? expiry,
  }) = _FridgeStockOptionImpl;

  factory FridgeStockOption.fromJson(Map<String, dynamic> jsonSerialization) {
    return FridgeStockOption(
      fridgeItemId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['fridgeItemId'],
      ),
      quantity: (jsonSerialization['quantity'] as num).toDouble(),
      measuringUnit: _ihwr3b3k.Protocol().deserialize<_im21fhz1.MeasuringUnit>(
        jsonSerialization['measuringUnit'],
      ),
      expiry: jsonSerialization['expiry'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['expiry']),
    );
  }

  _isc.UuidValue fridgeItemId;

  double quantity;

  _im21fhz1.MeasuringUnit measuringUnit;

  DateTime? expiry;

  /// Returns a shallow copy of this [FridgeStockOption]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FridgeStockOption copyWith({
    _isc.UuidValue? fridgeItemId,
    double? quantity,
    _im21fhz1.MeasuringUnit? measuringUnit,
    DateTime? expiry,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FridgeStockOption',
      'fridgeItemId': fridgeItemId.toJson(),
      'quantity': quantity,
      'measuringUnit': measuringUnit.toJson(),
      if (expiry != null) 'expiry': expiry?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FridgeStockOption',
      'fridgeItemId': fridgeItemId.toJson(),
      'quantity': quantity,
      'measuringUnit': measuringUnit.toJsonForProtocol(),
      if (expiry != null) 'expiry': expiry?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FridgeStockOptionImpl extends FridgeStockOption {
  _FridgeStockOptionImpl({
    required _isc.UuidValue fridgeItemId,
    required double quantity,
    required _im21fhz1.MeasuringUnit measuringUnit,
    DateTime? expiry,
  }) : super._(
         fridgeItemId: fridgeItemId,
         quantity: quantity,
         measuringUnit: measuringUnit,
         expiry: expiry,
       );

  /// Returns a shallow copy of this [FridgeStockOption]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FridgeStockOption copyWith({
    _isc.UuidValue? fridgeItemId,
    double? quantity,
    _im21fhz1.MeasuringUnit? measuringUnit,
    Object? expiry = _Undefined,
  }) {
    return FridgeStockOption(
      fridgeItemId: fridgeItemId ?? this.fridgeItemId,
      quantity: quantity ?? this.quantity,
      measuringUnit: measuringUnit ?? this.measuringUnit.copyWith(),
      expiry: expiry is DateTime? ? expiry : this.expiry,
    );
  }
}
