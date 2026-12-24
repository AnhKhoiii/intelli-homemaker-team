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

/// Lượt hỏi trợ lý trong ngày của người gọi.
abstract class AssistantQuota
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantQuota._({
    required this.dailyLimit,
    required this.remaining,
  });

  factory AssistantQuota({
    required int dailyLimit,
    required int remaining,
  }) = _AssistantQuotaImpl;

  factory AssistantQuota.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantQuota(
      dailyLimit: jsonSerialization['dailyLimit'] as int,
      remaining: jsonSerialization['remaining'] as int,
    );
  }

  int dailyLimit;

  int remaining;

  /// Returns a shallow copy of this [AssistantQuota]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantQuota copyWith({
    int? dailyLimit,
    int? remaining,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantQuota',
      'dailyLimit': dailyLimit,
      'remaining': remaining,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantQuota',
      'dailyLimit': dailyLimit,
      'remaining': remaining,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AssistantQuotaImpl extends AssistantQuota {
  _AssistantQuotaImpl({
    required int dailyLimit,
    required int remaining,
  }) : super._(
         dailyLimit: dailyLimit,
         remaining: remaining,
       );

  /// Returns a shallow copy of this [AssistantQuota]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantQuota copyWith({
    int? dailyLimit,
    int? remaining,
  }) {
    return AssistantQuota(
      dailyLimit: dailyLimit ?? this.dailyLimit,
      remaining: remaining ?? this.remaining,
    );
  }
}
