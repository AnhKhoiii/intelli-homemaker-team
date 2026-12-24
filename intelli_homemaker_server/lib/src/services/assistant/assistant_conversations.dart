import 'package:intelli_homemaker_server/src/services/assistant/ask_deadline.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_limits.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/services/ai_consent_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Quản lý các cuộc trò chuyện với trợ lý bếp và gọi [AssistantService].
///
/// Mỗi cuộc trò chuyện thuộc một người dùng và một gia đình. Việc kiểm tra
/// đăng nhập, đồng ý AI ban đầu, tư cách thành viên và giữ chỗ lượt thuộc tầng
/// Endpoint; riêng bước ghi lịch sử kiểm tra lại đồng ý AI trong transaction.
class AssistantConversations {
  AssistantConversations({
    AssistantService? assistant,
    AiConsentService? consents,
  }) : _assistant = assistant ?? AssistantService(),
       _consents = consents ?? AiConsentService();

  static const int maxHistoryMessages = 6;
  static const int maxTitleLength = 60;
  static const String notFoundMessage =
      'Cuộc trò chuyện không tồn tại hoặc đã bị xóa.';

  final AssistantService _assistant;
  final AiConsentService _consents;

  /// Gửi [question] trong cuộc trò chuyện [conversationId] (hoặc tạo cuộc mới
  /// khi `null`), trả về câu trả lời kèm `conversationId` đã lưu (hoặc `null`
  /// nếu đồng ý AI bị rút lại trong lúc đang hỏi nên không ghi lịch sử).
  ///
  /// Câu hỏi và câu trả lời chỉ được ghi vào CSDL trong cùng một transaction
  /// sau khi AI trả lời thành công.
  Future<AssistantReply> ask(
    Session session, {
    required int appUserId,
    required UuidValue familyGroupId,
    UuidValue? conversationId,
    required String question,
    required AssistantMetrics metrics,
    List<MealRecipe> recentRecipes = const [],
    AskDeadline? deadline,
  }) async {
    final trimmedQuestion = validateQuestion(question);

    final historyMessages = <AssistantChatMessage>[];
    if (conversationId != null) {
      final existing = await AssistantConversation.db.findFirstRow(
        session,
        where: (t) =>
            t.id.equals(conversationId) &
            t.appUserId.equals(appUserId) &
            t.familyGroupId.equals(familyGroupId),
      );
      if (existing == null) {
        throw AssistantException(
          code: AssistantErrorCode.conversationNotFound,
          message: notFoundMessage,
        );
      }

      final recent = await AssistantConversationMessage.db.find(
        session,
        where: (t) => t.conversationId.equals(conversationId),
        orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
        limit: maxHistoryMessages,
      );
      for (final message in recent.reversed) {
        historyMessages.add(
          AssistantChatMessage(role: message.role, text: message.text),
        );
      }
    }

    historyMessages.add(
      AssistantChatMessage(role: AssistantRole.user, text: trimmedQuestion),
    );

    final reply = await _assistant.answer(
      session,
      appUserId: appUserId,
      familyGroupId: familyGroupId,
      conversation: historyMessages,
      metrics: metrics,
      recentRecipes: recentRecipes,
      deadline: deadline,
    );

    final savedConversationId = await session.db.transaction<UuidValue?>((
      transaction,
    ) async {
      if (!await _consents.isActive(
        session,
        appUserId,
        transaction: transaction,
        lockForUpdate: true,
      )) {
        return null;
      }

      final now = DateTime.now().toUtc();
      final DateTime userTime;
      final DateTime replyTime;
      final UuidValue targetId;

      if (conversationId == null) {
        userTime = now;
        replyTime = userTime.add(const Duration(microseconds: 1));
        final created = await AssistantConversation.db.insertRow(
          session,
          AssistantConversation(
            appUserId: appUserId,
            familyGroupId: familyGroupId,
            title: _makeTitle(trimmedQuestion),
            createdAt: userTime,
            updatedAt: replyTime,
          ),
          transaction: transaction,
        );
        targetId = created.id!;
      } else {
        final rows = await session.db.unsafeQuery(
          'SELECT "updatedAt" FROM "assistant_conversation" '
          'WHERE "id" = CAST(@id AS uuid) '
          'AND "appUserId" = @appUserId '
          'AND "familyGroupId" = CAST(@familyGroupId AS uuid) '
          'FOR UPDATE',
          transaction: transaction,
          parameters: QueryParameters.named({
            'id': conversationId.uuid,
            'appUserId': appUserId,
            'familyGroupId': familyGroupId.uuid,
          }),
        );
        if (rows.isEmpty) {
          throw AssistantException(
            code: AssistantErrorCode.conversationNotFound,
            message: notFoundMessage,
          );
        }
        final prevUpdatedAt = (rows.first[0] as DateTime).toUtc();
        final minUserTime = prevUpdatedAt.add(const Duration(microseconds: 1));
        userTime = now.isAfter(minUserTime) ? now : minUserTime;
        replyTime = userTime.add(const Duration(microseconds: 1));
        await AssistantConversation.db.updateWhere(
          session,
          columnValues: (t) => [t.updatedAt(replyTime)],
          where: (t) => t.id.equals(conversationId),
          transaction: transaction,
        );
        targetId = conversationId;
      }

      await AssistantConversationMessage.db.insert(
        session,
        [
          AssistantConversationMessage(
            conversationId: targetId,
            role: AssistantRole.user,
            text: trimmedQuestion,
            suggestions: const [],
            allergyApplied: false,
            createdAt: userTime,
          ),
          AssistantConversationMessage(
            conversationId: targetId,
            role: AssistantRole.assistant,
            text: reply.text,
            suggestions: reply.suggestions,
            allergyApplied: reply.allergyApplied,
            createdAt: replyTime,
          ),
        ],
        transaction: transaction,
      );

      return targetId;
    });

    if (savedConversationId == null) return reply;
    return reply.copyWith(conversationId: savedConversationId);
  }

  /// Danh sách cuộc trò chuyện của [appUserId] trong [familyGroupId],
  /// mới cập nhật nhất lên đầu.
  Future<List<AssistantConversationSummary>> list(
    Session session,
    int appUserId,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    final rows = await AssistantConversation.db.find(
      session,
      where: (t) =>
          t.appUserId.equals(appUserId) & t.familyGroupId.equals(familyGroupId),
      orderByList: (t) => [t.updatedAt.desc(), t.id.desc()],
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
    return [
      for (final row in rows)
        AssistantConversationSummary(
          id: row.id!,
          title: row.title,
          updatedAt: row.updatedAt,
        ),
    ];
  }

  /// Đọc chi tiết cuộc trò chuyện [id] kèm toàn bộ tin nhắn (cũ nhất trước).
  /// Ném [NotFoundException] nếu không tồn tại hoặc thuộc người khác.
  Future<AssistantConversationView> get(
    Session session,
    int appUserId,
    UuidValue id,
  ) async {
    final conversation = await AssistantConversation.db.findFirstRow(
      session,
      where: (t) => t.id.equals(id) & t.appUserId.equals(appUserId),
    );
    if (conversation == null) {
      throw const NotFoundException(notFoundMessage);
    }

    final messages = await AssistantConversationMessage.db.find(
      session,
      where: (t) => t.conversationId.equals(id),
      orderByList: (t) => [t.createdAt.asc(), t.id.asc()],
    );

    return AssistantConversationView(
      id: conversation.id!,
      title: conversation.title,
      messages: messages,
    );
  }

  /// Xóa một cuộc trò chuyện của [appUserId].
  /// Ném [NotFoundException] nếu không tồn tại hoặc thuộc người khác.
  Future<void> delete(
    Session session,
    int appUserId,
    UuidValue id,
  ) async {
    final deleted = await AssistantConversation.db.deleteWhere(
      session,
      where: (t) => t.id.equals(id) & t.appUserId.equals(appUserId),
    );
    if (deleted.isEmpty) {
      throw const NotFoundException(notFoundMessage);
    }
  }

  /// Rút lại sự đồng ý AI và xóa toàn bộ lịch sử trò chuyện của [appUserId]
  /// trong một transaction.
  ///
  /// Cập nhật dòng `ai_consent` trước rồi mới xóa lịch sử. Thứ tự này làm nó
  /// tuần tự với bước `FOR UPDATE` khi ghi lịch sử, nên không có lịch sử nào
  /// được ghi sau khi đồng ý đã bị rút.
  Future<void> revokeConsent(Session session, int appUserId) =>
      session.db.transaction((transaction) async {
        await _consents.revoke(session, appUserId, transaction: transaction);
        await _deleteAllFor(session, appUserId, transaction: transaction);
      });

  /// Xóa toàn bộ cuộc trò chuyện của [appUserId] (dùng khi rút đồng ý AI).
  Future<void> _deleteAllFor(
    Session session,
    int appUserId, {
    Transaction? transaction,
  }) async {
    await AssistantConversation.db.deleteWhere(
      session,
      where: (t) => t.appUserId.equals(appUserId),
      transaction: transaction,
    );
  }

  /// Xóa các cuộc trò chuyện không dùng kể từ trước [cutoff]. Trả về số cuộc
  /// đã xóa.
  Future<int> deleteUnusedSince(Session session, DateTime cutoff) async {
    final deleted = await AssistantConversation.db.deleteWhere(
      session,
      where: (t) => t.updatedAt < cutoff,
    );
    return deleted.length;
  }

  /// Kiểm tra và bỏ khoảng trắng thừa của câu hỏi.
  static String validateQuestion(String question) {
    final trimmed = question.trim();
    if (trimmed.isEmpty) {
      throw AssistantException(
        code: AssistantErrorCode.invalidInput,
        message: 'Bạn chưa nhập câu hỏi.',
      );
    }
    if (trimmed.runes.length > AssistantLimits.maxQuestionLength) {
      throw AssistantException(
        code: AssistantErrorCode.invalidInput,
        message: 'Câu hỏi tối đa ${AssistantLimits.maxQuestionLength} ký tự.',
      );
    }
    return trimmed;
  }

  static String _makeTitle(String question) => cut(
    question.replaceAll(RegExp(r'\s+'), ' ').trim(),
    maxTitleLength,
  );
}
