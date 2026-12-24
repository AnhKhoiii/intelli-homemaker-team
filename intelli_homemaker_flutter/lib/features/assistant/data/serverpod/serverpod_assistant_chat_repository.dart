import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../domain/chat_message.dart';
import '../../domain/fridge_proposal.dart';
import '../../domain/quota_status.dart';
import '../assistant_chat_repository.dart';
import 'assistant_action_mapper.dart';
import 'assistant_call_guard.dart';
import 'assistant_reply_mapper.dart';
import 'fridge_proposal_mapper.dart';

/// Hỏi trợ lý và đọc số lượt còn lại, qua `AssistantEndpoint`.
class ServerpodAssistantChatRepository implements AssistantChatRepository {
  const ServerpodAssistantChatRepository({
    required this.client,
    required this.activeFamilyGroupIdProvider,
  });

  final protocol.Client client;

  /// Đọc lúc gọi, không nhớ.
  final protocol.UuidValue? Function() activeFamilyGroupIdProvider;

  @override
  Future<QuotaStatus> getQuota() => guardAssistantCall(
    () async => quotaStatusFrom(await client.assistant.getQuota()),
  );

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) => guardAssistantCall(() async {
    // Chưa chọn gia đình thì `notMember` thắng mã cuộc trò chuyện sai dạng.
    final familyId = requireActiveFamily(activeFamilyGroupIdProvider);
    final parsedConversationId = conversationId == null
        ? null
        : parseConversationId(conversationId);
    final reply = await client.assistant.ask(
      familyId,
      parsedConversationId,
      question,
      recentRecipeIds: [
        for (final id in recentRecipeIds) protocol.UuidValue.fromString(id),
      ],
    );
    return AssistantAnswer(
      text: reply.text,
      suggestions: mapMealSuggestions(reply.suggestions),
      allergyApplied: reply.allergyApplied,
      fridgeProposal: await _proposal(reply.fridgeProposal),
      quota: reply.quota == null ? null : quotaStatusFrom(reply.quota!),
      conversationId: reply.conversationId?.uuid,
      actions: [for (final a in reply.actions) ?assistantActionView(a)],
    );
  });

  Future<FridgeProposal?> _proposal(
    protocol.FridgeChangeProposal? proposal,
  ) async {
    if (proposal == null) return null;
    // Tải hỏng thì dùng các đơn vị đi kèm đề xuất, server vẫn tự quy đổi.
    var extra = const <protocol.MeasuringUnit>[];
    try {
      extra = await client.measuringUnit.list(limit: 100);
    } catch (_) {}
    return fridgeProposalView(proposal, fridgeUnitsFor(proposal, extra: extra));
  }
}
