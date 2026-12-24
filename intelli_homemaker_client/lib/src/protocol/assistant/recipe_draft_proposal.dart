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

abstract class RecipeDraftProposal
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RecipeDraftProposal._({
    required this.name,
    this.description,
    this.mealType,
    this.prepTimeMinutes,
    this.servings,
    required this.ingredients,
    required this.unmatchedIngredients,
    required this.steps,
  });

  factory RecipeDraftProposal({
    required String name,
    String? description,
    String? mealType,
    int? prepTimeMinutes,
    int? servings,
    required List<_ixsc8j9g.FoodItemInstance> ingredients,
    required List<String> unmatchedIngredients,
    required List<String> steps,
  }) = _RecipeDraftProposalImpl;

  factory RecipeDraftProposal.fromJson(Map<String, dynamic> jsonSerialization) {
    return RecipeDraftProposal(
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String?,
      mealType: jsonSerialization['mealType'] as String?,
      prepTimeMinutes: jsonSerialization['prepTimeMinutes'] as int?,
      servings: jsonSerialization['servings'] as int?,
      ingredients: _ihwr3b3k.Protocol()
          .deserialize<List<_ixsc8j9g.FoodItemInstance>>(
            jsonSerialization['ingredients'],
          ),
      unmatchedIngredients: _ihwr3b3k.Protocol().deserialize<List<String>>(
        jsonSerialization['unmatchedIngredients'],
      ),
      steps: _ihwr3b3k.Protocol().deserialize<List<String>>(
        jsonSerialization['steps'],
      ),
    );
  }

  String name;

  String? description;

  String? mealType;

  int? prepTimeMinutes;

  int? servings;

  List<_ixsc8j9g.FoodItemInstance> ingredients;

  List<String> unmatchedIngredients;

  List<String> steps;

  /// Returns a shallow copy of this [RecipeDraftProposal]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RecipeDraftProposal copyWith({
    String? name,
    String? description,
    String? mealType,
    int? prepTimeMinutes,
    int? servings,
    List<_ixsc8j9g.FoodItemInstance>? ingredients,
    List<String>? unmatchedIngredients,
    List<String>? steps,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RecipeDraftProposal',
      'name': name,
      if (description != null) 'description': description,
      if (mealType != null) 'mealType': mealType,
      if (prepTimeMinutes != null) 'prepTimeMinutes': prepTimeMinutes,
      if (servings != null) 'servings': servings,
      'ingredients': ingredients.toJson(valueToJson: (v) => v.toJson()),
      'unmatchedIngredients': unmatchedIngredients.toJson(),
      'steps': steps.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RecipeDraftProposal',
      'name': name,
      if (description != null) 'description': description,
      if (mealType != null) 'mealType': mealType,
      if (prepTimeMinutes != null) 'prepTimeMinutes': prepTimeMinutes,
      if (servings != null) 'servings': servings,
      'ingredients': ingredients.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'unmatchedIngredients': unmatchedIngredients.toJson(),
      'steps': steps.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RecipeDraftProposalImpl extends RecipeDraftProposal {
  _RecipeDraftProposalImpl({
    required String name,
    String? description,
    String? mealType,
    int? prepTimeMinutes,
    int? servings,
    required List<_ixsc8j9g.FoodItemInstance> ingredients,
    required List<String> unmatchedIngredients,
    required List<String> steps,
  }) : super._(
         name: name,
         description: description,
         mealType: mealType,
         prepTimeMinutes: prepTimeMinutes,
         servings: servings,
         ingredients: ingredients,
         unmatchedIngredients: unmatchedIngredients,
         steps: steps,
       );

  /// Returns a shallow copy of this [RecipeDraftProposal]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RecipeDraftProposal copyWith({
    String? name,
    Object? description = _Undefined,
    Object? mealType = _Undefined,
    Object? prepTimeMinutes = _Undefined,
    Object? servings = _Undefined,
    List<_ixsc8j9g.FoodItemInstance>? ingredients,
    List<String>? unmatchedIngredients,
    List<String>? steps,
  }) {
    return RecipeDraftProposal(
      name: name ?? this.name,
      description: description is String? ? description : this.description,
      mealType: mealType is String? ? mealType : this.mealType,
      prepTimeMinutes: prepTimeMinutes is int?
          ? prepTimeMinutes
          : this.prepTimeMinutes,
      servings: servings is int? ? servings : this.servings,
      ingredients:
          ingredients ?? this.ingredients.map((e0) => e0.copyWith()).toList(),
      unmatchedIngredients:
          unmatchedIngredients ??
          this.unmatchedIngredients.map((e0) => e0).toList(),
      steps: steps ?? this.steps.map((e0) => e0).toList(),
    );
  }
}
