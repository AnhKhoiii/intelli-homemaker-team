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
import '../food_item.dart' as _i5tlakrr;
import '../fridge_change/fridge_change_issue.dart' as _ikwpzo58;
import '../fridge_change/fridge_change_kind.dart' as _ihhwmhh9;
import '../fridge_change/fridge_stock_option.dart' as _ijn15myy;
import '../measuring_unit.dart' as _im21fhz1;

abstract class FridgeChangeLine
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FridgeChangeLine._({
    required this.kind,
    required this.rawName,
    this.foodItem,
    this.quantity,
    this.measuringUnit,
    this.rawUnit,
    this.expiry,
    this.fridgeItemId,
    required this.stockOptions,
    required this.issues,
  });

  factory FridgeChangeLine({
    required _ihhwmhh9.FridgeChangeKind kind,
    required String rawName,
    _i5tlakrr.FoodItem? foodItem,
    double? quantity,
    _im21fhz1.MeasuringUnit? measuringUnit,
    String? rawUnit,
    DateTime? expiry,
    _isc.UuidValue? fridgeItemId,
    required List<_ijn15myy.FridgeStockOption> stockOptions,
    required List<_ikwpzo58.FridgeChangeIssue> issues,
  }) = _FridgeChangeLineImpl;

  factory FridgeChangeLine.fromJson(Map<String, dynamic> jsonSerialization) {
    return FridgeChangeLine(
      kind: _ihhwmhh9.FridgeChangeKind.fromJson(
        (jsonSerialization['kind'] as String),
      ),
      rawName: jsonSerialization['rawName'] as String,
      foodItem: jsonSerialization['foodItem'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i5tlakrr.FoodItem>(
              jsonSerialization['foodItem'],
            ),
      quantity: (jsonSerialization['quantity'] as num?)?.toDouble(),
      measuringUnit: jsonSerialization['measuringUnit'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_im21fhz1.MeasuringUnit>(
              jsonSerialization['measuringUnit'],
            ),
      rawUnit: jsonSerialization['rawUnit'] as String?,
      expiry: jsonSerialization['expiry'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['expiry']),
      fridgeItemId: jsonSerialization['fridgeItemId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['fridgeItemId'],
            ),
      stockOptions: _ihwr3b3k.Protocol()
          .deserialize<List<_ijn15myy.FridgeStockOption>>(
            jsonSerialization['stockOptions'],
          ),
      issues: _ihwr3b3k.Protocol()
          .deserialize<List<_ikwpzo58.FridgeChangeIssue>>(
            jsonSerialization['issues'],
          ),
    );
  }

  _ihhwmhh9.FridgeChangeKind kind;

  /// Tên AI ghi, để hiện khi chưa khớp danh mục.
  String rawName;

  _i5tlakrr.FoodItem? foodItem;

  double? quantity;

  _im21fhz1.MeasuringUnit? measuringUnit;

  String? rawUnit;

  DateTime? expiry;

  /// Dòng tủ chọn sẵn, chỉ dòng trừ.
  _isc.UuidValue? fridgeItemId;

  List<_ijn15myy.FridgeStockOption> stockOptions;

  List<_ikwpzo58.FridgeChangeIssue> issues;

  /// Returns a shallow copy of this [FridgeChangeLine]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FridgeChangeLine copyWith({
    _ihhwmhh9.FridgeChangeKind? kind,
    String? rawName,
    _i5tlakrr.FoodItem? foodItem,
    double? quantity,
    _im21fhz1.MeasuringUnit? measuringUnit,
    String? rawUnit,
    DateTime? expiry,
    _isc.UuidValue? fridgeItemId,
    List<_ijn15myy.FridgeStockOption>? stockOptions,
    List<_ikwpzo58.FridgeChangeIssue>? issues,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FridgeChangeLine',
      'kind': kind.toJson(),
      'rawName': rawName,
      if (foodItem != null) 'foodItem': foodItem?.toJson(),
      if (quantity != null) 'quantity': quantity,
      if (measuringUnit != null) 'measuringUnit': measuringUnit?.toJson(),
      if (rawUnit != null) 'rawUnit': rawUnit,
      if (expiry != null) 'expiry': expiry?.toJson(),
      if (fridgeItemId != null) 'fridgeItemId': fridgeItemId?.toJson(),
      'stockOptions': stockOptions.toJson(valueToJson: (v) => v.toJson()),
      'issues': issues.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FridgeChangeLine',
      'kind': kind.toJson(),
      'rawName': rawName,
      if (foodItem != null) 'foodItem': foodItem?.toJsonForProtocol(),
      if (quantity != null) 'quantity': quantity,
      if (measuringUnit != null)
        'measuringUnit': measuringUnit?.toJsonForProtocol(),
      if (rawUnit != null) 'rawUnit': rawUnit,
      if (expiry != null) 'expiry': expiry?.toJson(),
      if (fridgeItemId != null) 'fridgeItemId': fridgeItemId?.toJson(),
      'stockOptions': stockOptions.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'issues': issues.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _FridgeChangeLineImpl extends FridgeChangeLine {
  _FridgeChangeLineImpl({
    required _ihhwmhh9.FridgeChangeKind kind,
    required String rawName,
    _i5tlakrr.FoodItem? foodItem,
    double? quantity,
    _im21fhz1.MeasuringUnit? measuringUnit,
    String? rawUnit,
    DateTime? expiry,
    _isc.UuidValue? fridgeItemId,
    required List<_ijn15myy.FridgeStockOption> stockOptions,
    required List<_ikwpzo58.FridgeChangeIssue> issues,
  }) : super._(
         kind: kind,
         rawName: rawName,
         foodItem: foodItem,
         quantity: quantity,
         measuringUnit: measuringUnit,
         rawUnit: rawUnit,
         expiry: expiry,
         fridgeItemId: fridgeItemId,
         stockOptions: stockOptions,
         issues: issues,
       );

  /// Returns a shallow copy of this [FridgeChangeLine]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FridgeChangeLine copyWith({
    _ihhwmhh9.FridgeChangeKind? kind,
    String? rawName,
    Object? foodItem = _Undefined,
    Object? quantity = _Undefined,
    Object? measuringUnit = _Undefined,
    Object? rawUnit = _Undefined,
    Object? expiry = _Undefined,
    Object? fridgeItemId = _Undefined,
    List<_ijn15myy.FridgeStockOption>? stockOptions,
    List<_ikwpzo58.FridgeChangeIssue>? issues,
  }) {
    return FridgeChangeLine(
      kind: kind ?? this.kind,
      rawName: rawName ?? this.rawName,
      foodItem: foodItem is _i5tlakrr.FoodItem?
          ? foodItem
          : this.foodItem?.copyWith(),
      quantity: quantity is double? ? quantity : this.quantity,
      measuringUnit: measuringUnit is _im21fhz1.MeasuringUnit?
          ? measuringUnit
          : this.measuringUnit?.copyWith(),
      rawUnit: rawUnit is String? ? rawUnit : this.rawUnit,
      expiry: expiry is DateTime? ? expiry : this.expiry,
      fridgeItemId: fridgeItemId is _isc.UuidValue?
          ? fridgeItemId
          : this.fridgeItemId,
      stockOptions:
          stockOptions ?? this.stockOptions.map((e0) => e0.copyWith()).toList(),
      issues: issues ?? this.issues.map((e0) => e0).toList(),
    );
  }
}
