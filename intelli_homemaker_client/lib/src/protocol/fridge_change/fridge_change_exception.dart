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
import '../fridge_change/fridge_change_error_code.dart' as _iqeytuc1;

abstract class FridgeChangeException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  FridgeChangeException._({
    required this.code,
    required this.message,
    required this.lineIndexes,
  });

  factory FridgeChangeException({
    required _iqeytuc1.FridgeChangeErrorCode code,
    required String message,
    required List<int> lineIndexes,
  }) = _FridgeChangeExceptionImpl;

  factory FridgeChangeException.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return FridgeChangeException(
      code: _iqeytuc1.FridgeChangeErrorCode.fromJson(
        (jsonSerialization['code'] as String),
      ),
      message: jsonSerialization['message'] as String,
      lineIndexes: _ihwr3b3k.Protocol().deserialize<List<int>>(
        jsonSerialization['lineIndexes'],
      ),
    );
  }

  _iqeytuc1.FridgeChangeErrorCode code;

  String message;

  List<int> lineIndexes;

  /// Returns a shallow copy of this [FridgeChangeException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FridgeChangeException copyWith({
    _iqeytuc1.FridgeChangeErrorCode? code,
    String? message,
    List<int>? lineIndexes,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FridgeChangeException',
      'code': code.toJson(),
      'message': message,
      'lineIndexes': lineIndexes.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FridgeChangeException',
      'code': code.toJson(),
      'message': message,
      'lineIndexes': lineIndexes.toJson(),
    };
  }

  @override
  String toString() {
    return 'FridgeChangeException(code: $code, message: $message, lineIndexes: $lineIndexes)';
  }
}

class _FridgeChangeExceptionImpl extends FridgeChangeException {
  _FridgeChangeExceptionImpl({
    required _iqeytuc1.FridgeChangeErrorCode code,
    required String message,
    required List<int> lineIndexes,
  }) : super._(
         code: code,
         message: message,
         lineIndexes: lineIndexes,
       );

  /// Returns a shallow copy of this [FridgeChangeException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FridgeChangeException copyWith({
    _iqeytuc1.FridgeChangeErrorCode? code,
    String? message,
    List<int>? lineIndexes,
  }) {
    return FridgeChangeException(
      code: code ?? this.code,
      message: message ?? this.message,
      lineIndexes: lineIndexes ?? this.lineIndexes.map((e0) => e0).toList(),
    );
  }
}
