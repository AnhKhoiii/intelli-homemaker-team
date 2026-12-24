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
import '../food_item_instance.dart' as _ixsc8j9g;

abstract class MealSuggestion
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MealSuggestion._({
    this.recipeId,
    required this.name,
    required this.reason,
    required this.useSoon,
    required this.have,
    required this.missing,
    required this.missingItems,
  });

  factory MealSuggestion({
    _isc.UuidValue? recipeId,
    required String name,
    required String reason,
    required List<String> useSoon,
    required List<String> have,
    required List<String> missing,
    required List<_ixsc8j9g.FoodItemInstance> missingItems,
  }) = _MealSuggestionImpl;

  factory MealSuggestion.fromJson(Map<String, dynamic> jsonSerialization) {
    return MealSuggestion(
      recipeId: jsonSerialization['recipeId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['recipeId']),
      name: jsonSerialization['name'] as String,
      reason: jsonSerialization['reason'] as String,
      useSoon: _ihwr3b3k.Protocol().deserialize<List<String>>(
        jsonSerialization['useSoon'],
      ),
      have: _ihwr3b3k.Protocol().deserialize<List<String>>(
        jsonSerialization['have'],
      ),
      missing: _ihwr3b3k.Protocol().deserialize<List<String>>(
        jsonSerialization['missing'],
      ),
      missingItems: _ihwr3b3k.Protocol()
          .deserialize<List<_ixsc8j9g.FoodItemInstance>>(
            jsonSerialization['missingItems'],
          ),
    );
  }

  _isc.UuidValue? recipeId;

  String name;

  String reason;

  List<String> useSoon;

  List<String> have;

  List<String> missing;

  List<_ixsc8j9g.FoodItemInstance> missingItems;

  /// Returns a shallow copy of this [MealSuggestion]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MealSuggestion copyWith({
    _isc.UuidValue? recipeId,
    String? name,
    String? reason,
    List<String>? useSoon,
    List<String>? have,
    List<String>? missing,
    List<_ixsc8j9g.FoodItemInstance>? missingItems,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MealSuggestion',
      if (recipeId != null) 'recipeId': recipeId?.toJson(),
      'name': name,
      'reason': reason,
      'useSoon': useSoon.toJson(),
      'have': have.toJson(),
      'missing': missing.toJson(),
      'missingItems': missingItems.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MealSuggestion',
      if (recipeId != null) 'recipeId': recipeId?.toJson(),
      'name': name,
      'reason': reason,
      'useSoon': useSoon.toJson(),
      'have': have.toJson(),
      'missing': missing.toJson(),
      'missingItems': missingItems.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MealSuggestionImpl extends MealSuggestion {
  _MealSuggestionImpl({
    _isc.UuidValue? recipeId,
    required String name,
    required String reason,
    required List<String> useSoon,
    required List<String> have,
    required List<String> missing,
    required List<_ixsc8j9g.FoodItemInstance> missingItems,
  }) : super._(
         recipeId: recipeId,
         name: name,
         reason: reason,
         useSoon: useSoon,
         have: have,
         missing: missing,
         missingItems: missingItems,
       );

  /// Returns a shallow copy of this [MealSuggestion]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MealSuggestion copyWith({
    Object? recipeId = _Undefined,
    String? name,
    String? reason,
    List<String>? useSoon,
    List<String>? have,
    List<String>? missing,
    List<_ixsc8j9g.FoodItemInstance>? missingItems,
  }) {
    return MealSuggestion(
      recipeId: recipeId is _isc.UuidValue? ? recipeId : this.recipeId,
      name: name ?? this.name,
      reason: reason ?? this.reason,
      useSoon: useSoon ?? this.useSoon.map((e0) => e0).toList(),
      have: have ?? this.have.map((e0) => e0).toList(),
      missing: missing ?? this.missing.map((e0) => e0).toList(),
      missingItems:
          missingItems ?? this.missingItems.map((e0) => e0.copyWith()).toList(),
    );
  }
}
