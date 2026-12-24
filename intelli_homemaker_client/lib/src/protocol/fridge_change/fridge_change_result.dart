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

abstract class FridgeChangeResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FridgeChangeResult._({
    required this.addedCount,
    required this.deductedCount,
    required this.removedCount,
    int? updatedCount,
    required this.alreadyApplied,
  }) : updatedCount = updatedCount ?? 0;

  factory FridgeChangeResult({
    required int addedCount,
    required int deductedCount,
    required int removedCount,
    int? updatedCount,
    required bool alreadyApplied,
  }) = _FridgeChangeResultImpl;

  factory FridgeChangeResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return FridgeChangeResult(
      addedCount: jsonSerialization['addedCount'] as int,
      deductedCount: jsonSerialization['deductedCount'] as int,
      removedCount: jsonSerialization['removedCount'] as int,
      updatedCount: jsonSerialization['updatedCount'] as int?,
      alreadyApplied: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['alreadyApplied'],
      ),
    );
  }

  int addedCount;

  int deductedCount;

  int removedCount;

  int updatedCount;

  bool alreadyApplied;

  /// Returns a shallow copy of this [FridgeChangeResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FridgeChangeResult copyWith({
    int? addedCount,
    int? deductedCount,
    int? removedCount,
    int? updatedCount,
    bool? alreadyApplied,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FridgeChangeResult',
      'addedCount': addedCount,
      'deductedCount': deductedCount,
      'removedCount': removedCount,
      'updatedCount': updatedCount,
      'alreadyApplied': alreadyApplied,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FridgeChangeResult',
      'addedCount': addedCount,
      'deductedCount': deductedCount,
      'removedCount': removedCount,
      'updatedCount': updatedCount,
      'alreadyApplied': alreadyApplied,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _FridgeChangeResultImpl extends FridgeChangeResult {
  _FridgeChangeResultImpl({
    required int addedCount,
    required int deductedCount,
    required int removedCount,
    int? updatedCount,
    required bool alreadyApplied,
  }) : super._(
         addedCount: addedCount,
         deductedCount: deductedCount,
         removedCount: removedCount,
         updatedCount: updatedCount,
         alreadyApplied: alreadyApplied,
       );

  /// Returns a shallow copy of this [FridgeChangeResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FridgeChangeResult copyWith({
    int? addedCount,
    int? deductedCount,
    int? removedCount,
    int? updatedCount,
    bool? alreadyApplied,
  }) {
    return FridgeChangeResult(
      addedCount: addedCount ?? this.addedCount,
      deductedCount: deductedCount ?? this.deductedCount,
      removedCount: removedCount ?? this.removedCount,
      updatedCount: updatedCount ?? this.updatedCount,
      alreadyApplied: alreadyApplied ?? this.alreadyApplied,
    );
  }
}
