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
import '../assistant/assistant_conversation.dart' as _ix0ywfho;
import '../assistant/assistant_role.dart' as _i5olt3ik;
import '../assistant/meal_suggestion.dart' as _iz84llzm;

/// Một tin nhắn trong cuộc trò chuyện với trợ lý bếp.
abstract class AssistantConversationMessage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantConversationMessage._({
    this.id,
    required this.conversationId,
    this.conversation,
    required this.role,
    required this.text,
    required this.suggestions,
    required this.allergyApplied,
    required this.createdAt,
  });

  factory AssistantConversationMessage({
    _isc.UuidValue? id,
    required _isc.UuidValue conversationId,
    _ix0ywfho.AssistantConversation? conversation,
    required _i5olt3ik.AssistantRole role,
    required String text,
    required List<_iz84llzm.MealSuggestion> suggestions,
    required bool allergyApplied,
    required DateTime createdAt,
  }) = _AssistantConversationMessageImpl;

  factory AssistantConversationMessage.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AssistantConversationMessage(
      id: jsonSerialization['id'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      conversationId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['conversationId'],
      ),
      conversation: jsonSerialization['conversation'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_ix0ywfho.AssistantConversation>(
              jsonSerialization['conversation'],
            ),
      role: _i5olt3ik.AssistantRole.fromJson(
        (jsonSerialization['role'] as String),
      ),
      text: jsonSerialization['text'] as String,
      suggestions: _ihwr3b3k.Protocol()
          .deserialize<List<_iz84llzm.MealSuggestion>>(
            jsonSerialization['suggestions'],
          ),
      allergyApplied: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['allergyApplied'],
      ),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  _isc.UuidValue? id;

  _isc.UuidValue conversationId;

  _ix0ywfho.AssistantConversation? conversation;

  _i5olt3ik.AssistantRole role;

  String text;

  List<_iz84llzm.MealSuggestion> suggestions;

  bool allergyApplied;

  DateTime createdAt;

  /// Returns a shallow copy of this [AssistantConversationMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantConversationMessage copyWith({
    _isc.UuidValue? id,
    _isc.UuidValue? conversationId,
    _ix0ywfho.AssistantConversation? conversation,
    _i5olt3ik.AssistantRole? role,
    String? text,
    List<_iz84llzm.MealSuggestion>? suggestions,
    bool? allergyApplied,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantConversationMessage',
      if (id != null) 'id': id?.toJson(),
      'conversationId': conversationId.toJson(),
      if (conversation != null) 'conversation': conversation?.toJson(),
      'role': role.toJson(),
      'text': text,
      'suggestions': suggestions.toJson(valueToJson: (v) => v.toJson()),
      'allergyApplied': allergyApplied,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantConversationMessage',
      if (id != null) 'id': id?.toJson(),
      'conversationId': conversationId.toJson(),
      if (conversation != null)
        'conversation': conversation?.toJsonForProtocol(),
      'role': role.toJson(),
      'text': text,
      'suggestions': suggestions.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'allergyApplied': allergyApplied,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantConversationMessageImpl extends AssistantConversationMessage {
  _AssistantConversationMessageImpl({
    _isc.UuidValue? id,
    required _isc.UuidValue conversationId,
    _ix0ywfho.AssistantConversation? conversation,
    required _i5olt3ik.AssistantRole role,
    required String text,
    required List<_iz84llzm.MealSuggestion> suggestions,
    required bool allergyApplied,
    required DateTime createdAt,
  }) : super._(
         id: id,
         conversationId: conversationId,
         conversation: conversation,
         role: role,
         text: text,
         suggestions: suggestions,
         allergyApplied: allergyApplied,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AssistantConversationMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantConversationMessage copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? conversationId,
    Object? conversation = _Undefined,
    _i5olt3ik.AssistantRole? role,
    String? text,
    List<_iz84llzm.MealSuggestion>? suggestions,
    bool? allergyApplied,
    DateTime? createdAt,
  }) {
    return AssistantConversationMessage(
      id: id is _isc.UuidValue? ? id : this.id,
      conversationId: conversationId ?? this.conversationId,
      conversation: conversation is _ix0ywfho.AssistantConversation?
          ? conversation
          : this.conversation?.copyWith(),
      role: role ?? this.role,
      text: text ?? this.text,
      suggestions:
          suggestions ?? this.suggestions.map((e0) => e0.copyWith()).toList(),
      allergyApplied: allergyApplied ?? this.allergyApplied,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
