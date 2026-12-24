import 'package:intelli_homemaker_server/src/access/family_access.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/ai_consent_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_ask_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_conversations.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_settings_service.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// API trợ lý bếp AI.
///
/// Tắt log session để câu hỏi và lịch sử không bị lưu vào bảng log. Vì vậy
/// dòng log số liệu được ghi qua một session nội bộ riêng.
class AssistantEndpoint extends Endpoint {
  // Endpoint chỉ xác định người gọi, kiểm đồng ý và tư cách thành viên rồi gọi
  // service; dòng log số liệu do `AssistantAskService` ghi.
  //
  // Serverpod tạo endpoint không tham số và giữ một đối tượng suốt thời gian
  // chạy, nên mọi tham số constructor đều tùy chọn. Test truyền bản giả.
  AssistantEndpoint({
    FamilyAccess? access,
    FamilyGroupService? familyGroups,
    AiConsentService? consents,
    AssistantConversations? conversations,
    AssistantSettingsService? settings,
    AssistantAskService? asks,
  }) : _access = access ?? FamilyAccess(),
       _familyGroups = familyGroups ?? FamilyGroupService(),
       _consents = consents ?? AiConsentService(),
       _conversations = conversations ?? AssistantConversations(),
       _settings = settings ?? AssistantSettingsService(),
       _asks = asks ?? AssistantAskService();

  final FamilyAccess _access;
  final FamilyGroupService _familyGroups;
  final AiConsentService _consents;
  final AssistantConversations _conversations;
  final AssistantSettingsService _settings;
  final AssistantAskService _asks;

  @override
  bool get requireLogin => true;

  @override
  bool get logSessions => false;

  /// Người gọi đã đồng ý chưa (đúng nơi nhận hiện tại), kèm nơi nhận dữ liệu.
  Future<AssistantConsentView> getConsentStatus(Session session) async {
    final user = await _access.requireCaller(session);
    final recipient = _consents.currentRecipient(session);
    if (recipient == null) throw _unavailable();
    return AssistantConsentView(
      granted: await _consents.isActive(session, user.id!),
      recipient: recipient,
    );
  }

  /// Đồng ý cho trợ lý gửi dữ liệu tủ lạnh tới [recipientId], là nơi nhận
  /// trên thẻ người dùng đã xem.
  Future<void> giveConsent(Session session, String recipientId) async {
    final user = await _access.requireCaller(session);
    await _consents.give(session, user.id!, recipientId: recipientId);
  }

  /// Rút lại sự đồng ý và xóa toàn bộ lịch sử trò chuyện của người gọi trong
  /// cùng một transaction.
  Future<void> revokeConsent(Session session) async {
    final user = await _access.requireCaller(session);
    await _conversations.revokeConsent(session, user.id!);
  }

  /// Cài đặt trợ lý AI của người gọi.
  Future<AssistantSettingsView> getSettings(Session session) async {
    final user = await _access.requireCaller(session);
    return _settings.getForUser(session, user.id!);
  }

  /// Cập nhật cài đặt trợ lý AI của người gọi.
  Future<AssistantSettingsView> updateSettings(
    Session session,
    bool allowUnsavedMealPlan,
  ) async {
    final user = await _access.requireCaller(session);
    return _settings.updateForUser(
      session,
      user.id!,
      allowUnsavedMealPlan: allowUnsavedMealPlan,
    );
  }

  /// Lượt hỏi còn lại trong ngày của người gọi.
  Future<AssistantQuota> getQuota(Session session) async {
    final user = await _access.requireCaller(session);
    return _asks.quota(session, user.id!);
  }

  /// Danh sách cuộc trò chuyện của người gọi trong gia đình [familyGroupId].
  Future<List<AssistantConversationSummary>> listConversations(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    final user = await _access.requireCaller(session);
    await _requireMember(session, familyGroupId, user.id!);
    return _conversations.list(
      session,
      user.id!,
      familyGroupId,
      limit: limit,
      offset: offset,
    );
  }

  /// Chi tiết một cuộc trò chuyện của người gọi kèm toàn bộ tin nhắn.
  Future<AssistantConversationView> getConversation(
    Session session,
    UuidValue id,
  ) async {
    final user = await _access.requireCaller(session);
    return _orNotFound(() => _conversations.get(session, user.id!, id));
  }

  /// Xóa một cuộc trò chuyện của người gọi.
  Future<void> deleteConversation(
    Session session,
    UuidValue id,
  ) async {
    final user = await _access.requireCaller(session);
    await _orNotFound(() => _conversations.delete(session, user.id!, id));
  }

  /// Hỏi trợ lý về tủ lạnh của gia đình [familyGroupId].
  ///
  /// Mọi lỗi tới app dưới dạng [AssistantException].
  Future<AssistantReply> ask(
    Session session,
    UuidValue familyGroupId,
    UuidValue? conversationId,
    String question, {
    List<UuidValue>? recentRecipeIds,
  }) => _asks.ask(
    session,
    identifyCaller: () async => (await _access.requireCaller(session)).id!,
    authorize: (appUserId) async {
      if (!await _consents.isActive(session, appUserId)) {
        throw AssistantException(
          code: AssistantErrorCode.consentRequired,
          message: 'Bạn cần đồng ý chia sẻ dữ liệu trước khi hỏi trợ lý.',
        );
      }
      await _requireMember(session, familyGroupId, appUserId);
    },
    familyGroupId: familyGroupId,
    conversationId: conversationId,
    question: question,
    recentRecipeIds: recentRecipeIds ?? const [],
  );

  static AssistantException _unavailable() => AssistantException(
    code: AssistantErrorCode.aiUnavailable,
    message: 'Trợ lý đang bận hoặc mất kết nối. Bạn thử lại nhé.',
  );

  /// App cần [AssistantException] chứ không phải [ForbiddenException], nên
  /// không dùng `FamilyAccess.requireMember`.
  Future<void> _requireMember(
    Session session,
    UuidValue familyGroupId,
    int appUserId,
  ) async {
    if (!await _familyGroups.isMember(session, familyGroupId, appUserId)) {
      throw AssistantException(
        code: AssistantErrorCode.notMember,
        message: 'Bạn không còn là thành viên của gia đình này.',
      );
    }
  }

  Future<T> _orNotFound<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on NotFoundException catch (e) {
      throw AssistantException(
        code: AssistantErrorCode.conversationNotFound,
        message: e.message,
      );
    }
  }
}
