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
import '../assistant/assistant_role.dart' as _i5olt3ik;

abstract class AssistantChatMessage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantChatMessage._({
    required this.role,
    required this.text,
  });

  factory AssistantChatMessage({
    required _i5olt3ik.AssistantRole role,
    required String text,
  }) = _AssistantChatMessageImpl;

  factory AssistantChatMessage.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AssistantChatMessage(
      role: _i5olt3ik.AssistantRole.fromJson(
        (jsonSerialization['role'] as String),
      ),
      text: jsonSerialization['text'] as String,
    );
  }

  _i5olt3ik.AssistantRole role;

  String text;

  /// Returns a shallow copy of this [AssistantChatMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantChatMessage copyWith({
    _i5olt3ik.AssistantRole? role,
    String? text,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantChatMessage',
      'role': role.toJson(),
      'text': text,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantChatMessage',
      'role': role.toJson(),
      'text': text,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AssistantChatMessageImpl extends AssistantChatMessage {
  _AssistantChatMessageImpl({
    required _i5olt3ik.AssistantRole role,
    required String text,
  }) : super._(
         role: role,
         text: text,
       );

  /// Returns a shallow copy of this [AssistantChatMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantChatMessage copyWith({
    _i5olt3ik.AssistantRole? role,
    String? text,
  }) {
    return AssistantChatMessage(
      role: role ?? this.role,
      text: text ?? this.text,
    );
  }
}
