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
import '../assistant/assistant_action.dart' as _i3mt2371;
import '../assistant/assistant_quota.dart' as _iuo86cr7;
import '../assistant/meal_suggestion.dart' as _iz84llzm;
import '../fridge_change/fridge_change_proposal.dart' as _i7wiqk7u;

abstract class AssistantReply
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AssistantReply._({
    required this.text,
    required this.suggestions,
    required this.allergyApplied,
    required this.actions,
    this.quota,
    this.fridgeProposal,
    this.conversationId,
  });

  factory AssistantReply({
    required String text,
    required List<_iz84llzm.MealSuggestion> suggestions,
    required bool allergyApplied,
    required List<_i3mt2371.AssistantAction> actions,
    _iuo86cr7.AssistantQuota? quota,
    _i7wiqk7u.FridgeChangeProposal? fridgeProposal,
    _isc.UuidValue? conversationId,
  }) = _AssistantReplyImpl;

  factory AssistantReply.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantReply(
      text: jsonSerialization['text'] as String,
      suggestions: _ihwr3b3k.Protocol()
          .deserialize<List<_iz84llzm.MealSuggestion>>(
            jsonSerialization['suggestions'],
          ),
      allergyApplied: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['allergyApplied'],
      ),
      actions: _ihwr3b3k.Protocol()
          .deserialize<List<_i3mt2371.AssistantAction>>(
            jsonSerialization['actions'],
          ),
      quota: jsonSerialization['quota'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_iuo86cr7.AssistantQuota>(
              jsonSerialization['quota'],
            ),
      fridgeProposal: jsonSerialization['fridgeProposal'] == null
          ? null
          : _ihwr3b3k.Protocol().deserialize<_i7wiqk7u.FridgeChangeProposal>(
              jsonSerialization['fridgeProposal'],
            ),
      conversationId: jsonSerialization['conversationId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['conversationId'],
            ),
    );
  }

  String text;

  List<_iz84llzm.MealSuggestion> suggestions;

  bool allergyApplied;

  /// Đề xuất thêm vào lịch ăn hoặc đi chợ, chờ người dùng xác nhận.
  List<_i3mt2371.AssistantAction> actions;

  _iuo86cr7.AssistantQuota? quota;

  _i7wiqk7u.FridgeChangeProposal? fridgeProposal;

  _isc.UuidValue? conversationId;

  /// Returns a shallow copy of this [AssistantReply]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AssistantReply copyWith({
    String? text,
    List<_iz84llzm.MealSuggestion>? suggestions,
    bool? allergyApplied,
    List<_i3mt2371.AssistantAction>? actions,
    _iuo86cr7.AssistantQuota? quota,
    _i7wiqk7u.FridgeChangeProposal? fridgeProposal,
    _isc.UuidValue? conversationId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AssistantReply',
      'text': text,
      'suggestions': suggestions.toJson(valueToJson: (v) => v.toJson()),
      'allergyApplied': allergyApplied,
      'actions': actions.toJson(valueToJson: (v) => v.toJson()),
      if (quota != null) 'quota': quota?.toJson(),
      if (fridgeProposal != null) 'fridgeProposal': fridgeProposal?.toJson(),
      if (conversationId != null) 'conversationId': conversationId?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AssistantReply',
      'text': text,
      'suggestions': suggestions.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'allergyApplied': allergyApplied,
      'actions': actions.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (quota != null) 'quota': quota?.toJsonForProtocol(),
      if (fridgeProposal != null)
        'fridgeProposal': fridgeProposal?.toJsonForProtocol(),
      if (conversationId != null) 'conversationId': conversationId?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AssistantReplyImpl extends AssistantReply {
  _AssistantReplyImpl({
    required String text,
    required List<_iz84llzm.MealSuggestion> suggestions,
    required bool allergyApplied,
    required List<_i3mt2371.AssistantAction> actions,
    _iuo86cr7.AssistantQuota? quota,
    _i7wiqk7u.FridgeChangeProposal? fridgeProposal,
    _isc.UuidValue? conversationId,
  }) : super._(
         text: text,
         suggestions: suggestions,
         allergyApplied: allergyApplied,
         actions: actions,
         quota: quota,
         fridgeProposal: fridgeProposal,
         conversationId: conversationId,
       );

  /// Returns a shallow copy of this [AssistantReply]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AssistantReply copyWith({
    String? text,
    List<_iz84llzm.MealSuggestion>? suggestions,
    bool? allergyApplied,
    List<_i3mt2371.AssistantAction>? actions,
    Object? quota = _Undefined,
    Object? fridgeProposal = _Undefined,
    Object? conversationId = _Undefined,
  }) {
    return AssistantReply(
      text: text ?? this.text,
      suggestions:
          suggestions ?? this.suggestions.map((e0) => e0.copyWith()).toList(),
      allergyApplied: allergyApplied ?? this.allergyApplied,
      actions: actions ?? this.actions.map((e0) => e0.copyWith()).toList(),
      quota: quota is _iuo86cr7.AssistantQuota?
          ? quota
          : this.quota?.copyWith(),
      fridgeProposal: fridgeProposal is _i7wiqk7u.FridgeChangeProposal?
          ? fridgeProposal
          : this.fridgeProposal?.copyWith(),
      conversationId: conversationId is _isc.UuidValue?
          ? conversationId
          : this.conversationId,
    );
  }
}
