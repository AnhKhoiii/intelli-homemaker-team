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
import '../assistant/assistant_conversation_message.dart' as _iqwdswsy;

/// Chi tiết một cuộc trò chuyện kèm toàn bộ tin nhắn.
abstract class AssistantConversationView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantConversationView._({
    required this.id,
    required this.title,
    required this.messages,
  });

  factory AssistantConversationView({
    required _isc.UuidValue id,
    required String title,
    required List<_iqwdswsy.AssistantConversationMessage> messages,
  }) = _AssistantConversationViewImpl;

  factory AssistantConversationView.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AssistantConversationView(
      id: _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      title: jsonSerialization['title'] as String,
      messages: _ihwr3b3k.Protocol()
          .deserialize<List<_iqwdswsy.AssistantConversationMessage>>(
            jsonSerialization['messages'],
          ),
    );
  }

  _isc.UuidValue id;

  String title;

  List<_iqwdswsy.AssistantConversationMessage> messages;

  /// Returns a shallow copy of this [AssistantConversationView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantConversationView copyWith({
    _isc.UuidValue? id,
    String? title,
    List<_iqwdswsy.AssistantConversationMessage>? messages,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantConversationView',
      'id': id.toJson(),
      'title': title,
      'messages': messages.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantConversationView',
      'id': id.toJson(),
      'title': title,
      'messages': messages.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AssistantConversationViewImpl extends AssistantConversationView {
  _AssistantConversationViewImpl({
    required _isc.UuidValue id,
    required String title,
    required List<_iqwdswsy.AssistantConversationMessage> messages,
  }) : super._(
         id: id,
         title: title,
         messages: messages,
       );

  /// Returns a shallow copy of this [AssistantConversationView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantConversationView copyWith({
    _isc.UuidValue? id,
    String? title,
    List<_iqwdswsy.AssistantConversationMessage>? messages,
  }) {
    return AssistantConversationView(
      id: id ?? this.id,
      title: title ?? this.title,
      messages: messages ?? this.messages.map((e0) => e0.copyWith()).toList(),
    );
  }
}
