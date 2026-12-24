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

abstract class MealRecipeStep
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MealRecipeStep._({this.description});

  factory MealRecipeStep({String? description}) = _MealRecipeStepImpl;

  factory MealRecipeStep.fromJson(Map<String, dynamic> jsonSerialization) {
    return MealRecipeStep(
      description: jsonSerialization['description'] as String?,
    );
  }

  String? description;

  /// Returns a shallow copy of this [MealRecipeStep]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MealRecipeStep copyWith({String? description});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MealRecipeStep',
      if (description != null) 'description': description,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MealRecipeStep',
      if (description != null) 'description': description,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MealRecipeStepImpl extends MealRecipeStep {
  _MealRecipeStepImpl({String? description})
    : super._(description: description);

  /// Returns a shallow copy of this [MealRecipeStep]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MealRecipeStep copyWith({Object? description = _Undefined}) {
    return MealRecipeStep(
      description: description is String? ? description : this.description,
    );
  }
}
