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
import '../assistant/assistant_error_code.dart' as _i2f689ne;

abstract class AssistantException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  AssistantException._({
    required this.code,
    required this.message,
  });

  factory AssistantException({
    required _i2f689ne.AssistantErrorCode code,
    required String message,
  }) = _AssistantExceptionImpl;

  factory AssistantException.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantException(
      code: _i2f689ne.AssistantErrorCode.fromJson(
        (jsonSerialization['code'] as String),
      ),
      message: jsonSerialization['message'] as String,
    );
  }

  _i2f689ne.AssistantErrorCode code;

  String message;

  /// Returns a shallow copy of this [AssistantException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantException copyWith({
    _i2f689ne.AssistantErrorCode? code,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantException',
      'code': code.toJson(),
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantException',
      'code': code.toJson(),
      'message': message,
    };
  }

  @override
  String toString() {
    return 'AssistantException(code: $code, message: $message)';
  }
}

class _AssistantExceptionImpl extends AssistantException {
  _AssistantExceptionImpl({
    required _i2f689ne.AssistantErrorCode code,
    required String message,
  }) : super._(
         code: code,
         message: message,
       );

  /// Returns a shallow copy of this [AssistantException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantException copyWith({
    _i2f689ne.AssistantErrorCode? code,
    String? message,
  }) {
    return AssistantException(
      code: code ?? this.code,
      message: message ?? this.message,
    );
  }
}
