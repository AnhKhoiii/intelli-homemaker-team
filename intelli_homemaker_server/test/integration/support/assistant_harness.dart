import 'package:intelli_homemaker_server/src/endpoints/assistant_endpoint.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/ai_consent_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_ask_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_conversations.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_quota_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_service.dart';
import 'package:serverpod/serverpod.dart';

import '../test_tools/serverpod_test_tools.dart';

/// Dựng một [AssistantEndpoint] với AI giả và giới hạn lượt giả, không đụng
/// biến toàn cục.
///
/// Các hàm có cùng tên và tham số với `endpoints.assistant`. Mỗi lời gọi tự
/// dựng một session từ [TestSessionBuilder] rồi đóng nó. Harness không đi
/// qua bước kiểm đăng nhập của Serverpod, nên test chưa đăng nhập vẫn gọi
/// `endpoints.assistant` thật.
class AssistantHarness {
  AssistantHarness({
    this.client,
    this.dailyLimit = 1000,
    DateTime Function()? clock,
  }) {
    final consents = AiConsentService(recipientReader: (_) => recipient);
    final conversations = AssistantConversations(
      assistant: AssistantService(clients: (_) => client, clock: clock),
      consents: consents,
    );
    endpoint = AssistantEndpoint(
      consents: consents,
      conversations: conversations,
      asks: AssistantAskService(
        conversations: conversations,
        quotas: AssistantQuotaService(limitReader: (_) => dailyLimit),
      ),
    );
  }

  /// Nơi nhận dữ liệu hiện cấu hình. Test đổi giá trị này để mô phỏng việc
  /// server đổi dịch vụ AI.
  AiRecipient recipient = AiRecipient(
    id: 'gemini',
    kind: AiRecipientKind.gemini,
  );

  /// AI hiện dùng. `null` mô phỏng thiếu khóa API.
  AiChatClient? client;

  /// Giới hạn lượt mỗi ngày hiện dùng.
  int dailyLimit;

  late final AssistantEndpoint endpoint;

  Future<T> _run<T>(
    TestSessionBuilder builder,
    Future<T> Function(Session session) call,
  ) async {
    final session = builder.build();
    try {
      return await call(session);
    } finally {
      await session.close();
    }
  }

  Future<AssistantConsentView> getConsentStatus(TestSessionBuilder builder) =>
      _run(builder, endpoint.getConsentStatus);

  /// Mặc định đồng ý đúng nơi nhận đang cấu hình ([recipient]).
  Future<void> giveConsent(
    TestSessionBuilder builder, {
    String? recipientId,
  }) => _run(
    builder,
    (session) => endpoint.giveConsent(session, recipientId ?? recipient.id),
  );

  Future<void> revokeConsent(TestSessionBuilder builder) =>
      _run(builder, endpoint.revokeConsent);

  Future<AssistantSettingsView> getSettings(TestSessionBuilder builder) =>
      _run(builder, endpoint.getSettings);

  Future<AssistantSettingsView> updateSettings(
    TestSessionBuilder builder,
    bool allowUnsavedMealPlan,
  ) => _run(
    builder,
    (session) => endpoint.updateSettings(session, allowUnsavedMealPlan),
  );

  Future<AssistantQuota> getQuota(TestSessionBuilder builder) =>
      _run(builder, endpoint.getQuota);

  Future<List<AssistantConversationSummary>> listConversations(
    TestSessionBuilder builder,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) => _run(
    builder,
    (session) => endpoint.listConversations(
      session,
      familyGroupId,
      limit: limit,
      offset: offset,
    ),
  );

  Future<AssistantConversationView> getConversation(
    TestSessionBuilder builder,
    UuidValue id,
  ) => _run(builder, (session) => endpoint.getConversation(session, id));

  Future<void> deleteConversation(TestSessionBuilder builder, UuidValue id) =>
      _run(builder, (session) => endpoint.deleteConversation(session, id));

  Future<AssistantReply> ask(
    TestSessionBuilder builder,
    UuidValue familyGroupId,
    UuidValue? conversationId,
    String question, {
    List<UuidValue>? recentRecipeIds,
  }) => _run(
    builder,
    (session) => endpoint.ask(
      session,
      familyGroupId,
      conversationId,
      question,
      recentRecipeIds: recentRecipeIds,
    ),
  );
}
