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
import 'fridge_stat_entry.dart' as _ien4nokt;

abstract class FridgeFoodMonthlyStat
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FridgeFoodMonthlyStat._({
    required this.foodItem,
    required this.unitName,
    required this.openingQuantity,
    required this.totalAdded,
    required this.totalConsumed,
    required this.closingQuantity,
    required this.entries,
  });

  factory FridgeFoodMonthlyStat({
    required _iqti4kgg.FoodItem foodItem,
    required String unitName,
    required double openingQuantity,
    required double totalAdded,
    required double totalConsumed,
    required double closingQuantity,
    required List<_ien4nokt.FridgeStatEntry> entries,
  }) = _FridgeFoodMonthlyStatImpl;

  factory FridgeFoodMonthlyStat.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return FridgeFoodMonthlyStat(
      foodItem: _ihwr3b3k.Protocol().deserialize<_iqti4kgg.FoodItem>(
        jsonSerialization['foodItem'],
      ),
      unitName: jsonSerialization['unitName'] as String,
      openingQuantity: (jsonSerialization['openingQuantity'] as num).toDouble(),
      totalAdded: (jsonSerialization['totalAdded'] as num).toDouble(),
      totalConsumed: (jsonSerialization['totalConsumed'] as num).toDouble(),
      closingQuantity: (jsonSerialization['closingQuantity'] as num).toDouble(),
      entries: _ihwr3b3k.Protocol()
          .deserialize<List<_ien4nokt.FridgeStatEntry>>(
            jsonSerialization['entries'],
          ),
    );
  }

  _iqti4kgg.FoodItem foodItem;

  String unitName;

  double openingQuantity;

  double totalAdded;

  double totalConsumed;

  double closingQuantity;

  List<_ien4nokt.FridgeStatEntry> entries;

  /// Returns a shallow copy of this [FridgeFoodMonthlyStat]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FridgeFoodMonthlyStat copyWith({
    _iqti4kgg.FoodItem? foodItem,
    String? unitName,
    double? openingQuantity,
    double? totalAdded,
    double? totalConsumed,
    double? closingQuantity,
    List<_ien4nokt.FridgeStatEntry>? entries,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FridgeFoodMonthlyStat',
      'foodItem': foodItem.toJson(),
      'unitName': unitName,
      'openingQuantity': openingQuantity,
      'totalAdded': totalAdded,
      'totalConsumed': totalConsumed,
      'closingQuantity': closingQuantity,
      'entries': entries.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FridgeFoodMonthlyStat',
      'foodItem': foodItem.toJsonForProtocol(),
      'unitName': unitName,
      'openingQuantity': openingQuantity,
      'totalAdded': totalAdded,
      'totalConsumed': totalConsumed,
      'closingQuantity': closingQuantity,
      'entries': entries.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _FridgeFoodMonthlyStatImpl extends FridgeFoodMonthlyStat {
  _FridgeFoodMonthlyStatImpl({
    required _iqti4kgg.FoodItem foodItem,
    required String unitName,
    required double openingQuantity,
    required double totalAdded,
    required double totalConsumed,
    required double closingQuantity,
    required List<_ien4nokt.FridgeStatEntry> entries,
  }) : super._(
         foodItem: foodItem,
         unitName: unitName,
         openingQuantity: openingQuantity,
         totalAdded: totalAdded,
         totalConsumed: totalConsumed,
         closingQuantity: closingQuantity,
         entries: entries,
       );

  /// Returns a shallow copy of this [FridgeFoodMonthlyStat]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FridgeFoodMonthlyStat copyWith({
    _iqti4kgg.FoodItem? foodItem,
    String? unitName,
    double? openingQuantity,
    double? totalAdded,
    double? totalConsumed,
    double? closingQuantity,
    List<_ien4nokt.FridgeStatEntry>? entries,
  }) {
    return FridgeFoodMonthlyStat(
      foodItem: foodItem ?? this.foodItem.copyWith(),
      unitName: unitName ?? this.unitName,
      openingQuantity: openingQuantity ?? this.openingQuantity,
      totalAdded: totalAdded ?? this.totalAdded,
      totalConsumed: totalConsumed ?? this.totalConsumed,
      closingQuantity: closingQuantity ?? this.closingQuantity,
      entries: entries ?? this.entries.map((e0) => e0.copyWith()).toList(),
    );
  }
}
