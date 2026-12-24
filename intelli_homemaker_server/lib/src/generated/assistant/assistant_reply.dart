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
import 'package:intelli_homemaker_server/src/generated/protocol.dart'
    as _i6dd99fd;
import 'package:serverpod/serverpod.dart' as _is;
import '../assistant/assistant_action.dart' as _i3mt2371;
import '../assistant/assistant_quota.dart' as _iuo86cr7;
import '../assistant/meal_suggestion.dart' as _iz84llzm;
import '../fridge_change/fridge_change_proposal.dart' as _i7wiqk7u;

abstract class AssistantReply
    implements _is.SerializableModel, _is.ProtocolSerialization {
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
    _is.UuidValue? conversationId,
  }) = _AssistantReplyImpl;

  factory AssistantReply.fromJson(Map<String, dynamic> jsonSerialization) {
    return AssistantReply(
      text: jsonSerialization['text'] as String,
      suggestions: _i6dd99fd.Protocol()
          .deserialize<List<_iz84llzm.MealSuggestion>>(
            jsonSerialization['suggestions'],
          ),
      allergyApplied: _is.BoolJsonExtension.fromJson(
        jsonSerialization['allergyApplied'],
      ),
      actions: _i6dd99fd.Protocol()
          .deserialize<List<_i3mt2371.AssistantAction>>(
            jsonSerialization['actions'],
          ),
      quota: jsonSerialization['quota'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_iuo86cr7.AssistantQuota>(
              jsonSerialization['quota'],
            ),
      fridgeProposal: jsonSerialization['fridgeProposal'] == null
          ? null
          : _i6dd99fd.Protocol().deserialize<_i7wiqk7u.FridgeChangeProposal>(
              jsonSerialization['fridgeProposal'],
            ),
      conversationId: jsonSerialization['conversationId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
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

  _is.UuidValue? conversationId;

  /// Returns a shallow copy of this [AssistantReply]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AssistantReply copyWith({
    String? text,
    List<_iz84llzm.MealSuggestion>? suggestions,
    bool? allergyApplied,
    List<_i3mt2371.AssistantAction>? actions,
    _iuo86cr7.AssistantQuota? quota,
    _i7wiqk7u.FridgeChangeProposal? fridgeProposal,
    _is.UuidValue? conversationId,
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
    return _is.SerializationManager.encode(this);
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
    _is.UuidValue? conversationId,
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
  @_is.useResult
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
      conversationId: conversationId is _is.UuidValue?
          ? conversationId
          : this.conversationId,
    );
  }
}
