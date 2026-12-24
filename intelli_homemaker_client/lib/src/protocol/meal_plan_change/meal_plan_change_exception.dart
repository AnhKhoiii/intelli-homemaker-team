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
import '../meal_plan_change/meal_plan_change_error_code.dart' as _i4xpc864;

abstract class MealPlanChangeException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  MealPlanChangeException._({
    required this.code,
    required this.message,
  });

  factory MealPlanChangeException({
    required _i4xpc864.MealPlanChangeErrorCode code,
    required String message,
  }) = _MealPlanChangeExceptionImpl;

  factory MealPlanChangeException.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return MealPlanChangeException(
      code: _i4xpc864.MealPlanChangeErrorCode.fromJson(
        (jsonSerialization['code'] as String),
      ),
      message: jsonSerialization['message'] as String,
    );
  }

  _i4xpc864.MealPlanChangeErrorCode code;

  String message;

  /// Returns a shallow copy of this [MealPlanChangeException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MealPlanChangeException copyWith({
    _i4xpc864.MealPlanChangeErrorCode? code,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MealPlanChangeException',
      'code': code.toJson(),
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MealPlanChangeException',
      'code': code.toJson(),
      'message': message,
    };
  }

  @override
  String toString() {
    return 'MealPlanChangeException(code: $code, message: $message)';
  }
}

class _MealPlanChangeExceptionImpl extends MealPlanChangeException {
  _MealPlanChangeExceptionImpl({
    required _i4xpc864.MealPlanChangeErrorCode code,
    required String message,
  }) : super._(
         code: code,
         message: message,
       );

  /// Returns a shallow copy of this [MealPlanChangeException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MealPlanChangeException copyWith({
    _i4xpc864.MealPlanChangeErrorCode? code,
    String? message,
  }) {
    return MealPlanChangeException(
      code: code ?? this.code,
      message: message ?? this.message,
    );
  }
}
