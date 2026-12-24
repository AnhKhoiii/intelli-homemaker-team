import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../domain/chat_message.dart';
import '../assistant_conversation_repository.dart';
import 'assistant_call_guard.dart';
import 'assistant_reply_mapper.dart';

/// Lịch sử trò chuyện do máy chủ giữ, qua `AssistantEndpoint`.
class ServerpodAssistantConversationRepository
    implements AssistantConversationRepository {
  const ServerpodAssistantConversationRepository({
    required this.client,
    required this.activeFamilyGroupIdProvider,
  });

  final protocol.Client client;

  /// Đọc lúc gọi, không nhớ.
  final protocol.UuidValue? Function() activeFamilyGroupIdProvider;

  @override
  Future<List<ConversationSummary>> listConversations() =>
      guardAssistantCall(() async {
        final familyId = requireActiveFamily(activeFamilyGroupIdProvider);
        return conversationSummariesFrom(
          await client.assistant.listConversations(familyId),
        );
      });

  @override
  Future<ConversationDetail> loadConversation(String id) =>
      guardAssistantCall(() async {
        final view = await client.assistant.getConversation(
          parseConversationId(id),
        );
        return conversationDetailFrom(view);
      });

  @override
  Future<void> deleteConversation(String id) => guardAssistantCall(
    () => client.assistant.deleteConversation(parseConversationId(id)),
  );
}
