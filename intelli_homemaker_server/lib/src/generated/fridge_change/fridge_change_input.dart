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
import 'package:serverpod/serverpod.dart' as _is;
import '../fridge_change/fridge_change_kind.dart' as _ihhwmhh9;

abstract class FridgeChangeInput
    implements _is.SerializableModel, _is.ProtocolSerialization {
  FridgeChangeInput._({
    required this.kind,
    required this.foodItemId,
    required this.quantity,
    required this.measuringUnitId,
    this.expiry,
    this.fridgeItemId,
  });

  factory FridgeChangeInput({
    required _ihhwmhh9.FridgeChangeKind kind,
    required _is.UuidValue foodItemId,
    required double quantity,
    required _is.UuidValue measuringUnitId,
    DateTime? expiry,
    _is.UuidValue? fridgeItemId,
  }) = _FridgeChangeInputImpl;

  factory FridgeChangeInput.fromJson(Map<String, dynamic> jsonSerialization) {
    return FridgeChangeInput(
      kind: _ihhwmhh9.FridgeChangeKind.fromJson(
        (jsonSerialization['kind'] as String),
      ),
      foodItemId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['foodItemId'],
      ),
      quantity: (jsonSerialization['quantity'] as num).toDouble(),
      measuringUnitId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['measuringUnitId'],
      ),
      expiry: jsonSerialization['expiry'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['expiry']),
      fridgeItemId: jsonSerialization['fridgeItemId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['fridgeItemId'],
            ),
    );
  }

  _ihhwmhh9.FridgeChangeKind kind;

  _is.UuidValue foodItemId;

  double quantity;

  _is.UuidValue measuringUnitId;

  DateTime? expiry;

  _is.UuidValue? fridgeItemId;

  /// Returns a shallow copy of this [FridgeChangeInput]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  FridgeChangeInput copyWith({
    _ihhwmhh9.FridgeChangeKind? kind,
    _is.UuidValue? foodItemId,
    double? quantity,
    _is.UuidValue? measuringUnitId,
    DateTime? expiry,
    _is.UuidValue? fridgeItemId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FridgeChangeInput',
      'kind': kind.toJson(),
      'foodItemId': foodItemId.toJson(),
      'quantity': quantity,
      'measuringUnitId': measuringUnitId.toJson(),
      if (expiry != null) 'expiry': expiry?.toJson(),
      if (fridgeItemId != null) 'fridgeItemId': fridgeItemId?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FridgeChangeInput',
      'kind': kind.toJson(),
      'foodItemId': foodItemId.toJson(),
      'quantity': quantity,
      'measuringUnitId': measuringUnitId.toJson(),
      if (expiry != null) 'expiry': expiry?.toJson(),
      if (fridgeItemId != null) 'fridgeItemId': fridgeItemId?.toJson(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FridgeChangeInputImpl extends FridgeChangeInput {
  _FridgeChangeInputImpl({
    required _ihhwmhh9.FridgeChangeKind kind,
    required _is.UuidValue foodItemId,
    required double quantity,
    required _is.UuidValue measuringUnitId,
    DateTime? expiry,
    _is.UuidValue? fridgeItemId,
  }) : super._(
         kind: kind,
         foodItemId: foodItemId,
         quantity: quantity,
         measuringUnitId: measuringUnitId,
         expiry: expiry,
         fridgeItemId: fridgeItemId,
       );

  /// Returns a shallow copy of this [FridgeChangeInput]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  FridgeChangeInput copyWith({
    _ihhwmhh9.FridgeChangeKind? kind,
    _is.UuidValue? foodItemId,
    double? quantity,
    _is.UuidValue? measuringUnitId,
    Object? expiry = _Undefined,
    Object? fridgeItemId = _Undefined,
  }) {
    return FridgeChangeInput(
      kind: kind ?? this.kind,
      foodItemId: foodItemId ?? this.foodItemId,
      quantity: quantity ?? this.quantity,
      measuringUnitId: measuringUnitId ?? this.measuringUnitId,
      expiry: expiry is DateTime? ? expiry : this.expiry,
      fridgeItemId: fridgeItemId is _is.UuidValue?
          ? fridgeItemId
          : this.fridgeItemId,
    );
  }
}
