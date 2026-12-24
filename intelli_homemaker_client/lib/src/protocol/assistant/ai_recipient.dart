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
import '../assistant/ai_recipient_kind.dart' as _iwpdlhso;

/// Nơi nhận dữ liệu gia đình mà server đang cấu hình cho trợ lý AI.
abstract class AiRecipient
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AiRecipient._({
    required this.id,
    required this.kind,
    this.host,
  });

  factory AiRecipient({
    required String id,
    required _iwpdlhso.AiRecipientKind kind,
    String? host,
  }) = _AiRecipientImpl;

  factory AiRecipient.fromJson(Map<String, dynamic> jsonSerialization) {
    return AiRecipient(
      id: jsonSerialization['id'] as String,
      kind: _iwpdlhso.AiRecipientKind.fromJson(
        (jsonSerialization['kind'] as String),
      ),
      host: jsonSerialization['host'] as String?,
    );
  }

  String id;

  _iwpdlhso.AiRecipientKind kind;

  String? host;

  /// Returns a shallow copy of this [AiRecipient]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AiRecipient copyWith({
    String? id,
    _iwpdlhso.AiRecipientKind? kind,
    String? host,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AiRecipient',
      'id': id,
      'kind': kind.toJson(),
      if (host != null) 'host': host,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AiRecipient',
      'id': id,
      'kind': kind.toJson(),
      if (host != null) 'host': host,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AiRecipientImpl extends AiRecipient {
  _AiRecipientImpl({
    required String id,
    required _iwpdlhso.AiRecipientKind kind,
    String? host,
  }) : super._(
         id: id,
         kind: kind,
         host: host,
       );

  /// Returns a shallow copy of this [AiRecipient]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AiRecipient copyWith({
    String? id,
    _iwpdlhso.AiRecipientKind? kind,
    Object? host = _Undefined,
  }) {
    return AiRecipient(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      host: host is String? ? host : this.host,
    );
  }
}
