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

abstract class MealPlanChangeResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MealPlanChangeResult._({required this.merged});

  factory MealPlanChangeResult({required bool merged}) =
      _MealPlanChangeResultImpl;

  factory MealPlanChangeResult.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return MealPlanChangeResult(
      merged: _isc.BoolJsonExtension.fromJson(jsonSerialization['merged']),
    );
  }

  /// Món đã được gộp vào một bữa có sẵn ở đích.
  bool merged;

  /// Returns a shallow copy of this [MealPlanChangeResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MealPlanChangeResult copyWith({bool? merged});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MealPlanChangeResult',
      'merged': merged,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MealPlanChangeResult',
      'merged': merged,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _MealPlanChangeResultImpl extends MealPlanChangeResult {
  _MealPlanChangeResultImpl({required bool merged}) : super._(merged: merged);

  /// Returns a shallow copy of this [MealPlanChangeResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MealPlanChangeResult copyWith({bool? merged}) {
    return MealPlanChangeResult(merged: merged ?? this.merged);
  }
}
