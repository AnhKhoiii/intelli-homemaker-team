import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ask_deadline.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_conversations.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_quota_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_service.dart';
import 'package:intelli_homemaker_server/src/services/meal_recipe_suggestion_service.dart';
import 'package:serverpod/serverpod.dart';

/// Bọc một lượt hỏi trợ lý: giữ lượt, trả lượt, đổi lỗi và ghi log số liệu.
///
/// Không biết luật quyền. Endpoint đưa hai bước xác định người gọi và kiểm
/// quyền vào dưới dạng hàm, vì lượt bị từ chối vẫn phải được ghi log.
///
/// Dòng log ghi qua một session nội bộ riêng, vì endpoint tắt log session để
/// câu hỏi và lịch sử không bị lưu vào bảng log.
class AssistantAskService {
  AssistantAskService({
    AssistantConversations? conversations,
    AssistantQuotaService? quotas,
    MealRecipeSuggestionService? recipes,
    AskDeadline Function()? deadlineFactory,
  }) : _deadlineFactory = deadlineFactory ?? AskDeadline.new,
       _conversations = conversations ?? AssistantConversations(),
       _quotas = quotas ?? AssistantQuotaService(),
       _recipes = recipes ?? MealRecipeSuggestionService();

  final AssistantConversations _conversations;
  final AssistantQuotaService _quotas;
  final MealRecipeSuggestionService _recipes;
  final AskDeadline Function() _deadlineFactory;

  /// Hạn chung của một câu hỏi, đếm từ lúc server nhận. Test truyền đồng hồ
  /// giả qua `deadlineFactory`.
  AskDeadline _newDeadline() => _deadlineFactory();

  /// Lượt hỏi còn lại trong ngày của [appUserId].
  Future<AssistantQuota> quota(Session session, int appUserId) =>
      _quotas.current(session, appUserId, limit: _quotas.limit(session));

  /// Hỏi trợ lý. Mọi lỗi tới app dưới dạng [AssistantException].
  ///
  /// Thứ tự: [identifyCaller], kiểm câu hỏi, [authorize], đọc giới hạn, giữ
  /// lượt, đọc công thức gần đây, rồi gọi `AssistantConversations.ask`.
  /// [identifyCaller] chạy ngoài transaction, vì tạo người dùng lần đầu có thể
  /// làm hỏng transaction đang mở.
  Future<AssistantReply> ask(
    Session session, {
    required Future<int> Function() identifyCaller,
    required Future<void> Function(int appUserId) authorize,
    required UuidValue familyGroupId,
    required UuidValue? conversationId,
    required String question,
    List<UuidValue> recentRecipeIds = const [],
  }) async {
    final deadline = _newDeadline();
    final stopwatch = Stopwatch()..start();
    final metrics = AssistantMetrics();
    int? appUserId;
    var resultCode = AssistantErrorCode.aiUnavailable.name;
    String? failure;
    QuotaReservation? reservation;
    int? remainingForLog;
    String? releaseFailure;

    Future<void> releaseQuietly() async {
      final held = reservation;
      if (held == null) return;
      reservation = null;
      try {
        await _quotas.release(session, held);
      } catch (e) {
        releaseFailure = '${e.runtimeType}';
      }
    }

    try {
      appUserId = await identifyCaller();

      final trimmedQuestion = AssistantConversations.validateQuestion(question);
      await authorize(appUserId);

      final limit = _quotas.limit(session);
      final held = await _quotas.reserve(session, appUserId, limit: limit);
      if (held == null) {
        throw AssistantException(
          code: AssistantErrorCode.quotaExceeded,
          message: AssistantQuotaService.exceededMessage(limit),
        );
      }
      reservation = held;
      remainingForLog = held.remaining;

      final reply = await _conversations.ask(
        session,
        appUserId: appUserId,
        familyGroupId: familyGroupId,
        conversationId: conversationId,
        question: trimmedQuestion,
        metrics: metrics,
        deadline: deadline,
        recentRecipes: await _recipes.listRecentReadable(
          session,
          appUserId: appUserId,
          ids: recentRecipeIds,
        ),
      );
      resultCode = metrics.blocked ? 'blocked' : 'ok';
      return reply.copyWith(quota: held.quota);
    } on AssistantException catch (e) {
      resultCode = e.code.name;
      await releaseQuietly();
      rethrow;
    } catch (e) {
      // Chỉ ghi loại lỗi: thông điệp gốc có thể chứa nội dung hỏi đáp.
      failure = e is AiUnavailableError ? e.toString() : '${e.runtimeType}';
      await releaseQuietly();
      throw AssistantException(
        code: AssistantErrorCode.aiUnavailable,
        message: AssistantService.unavailableMessage,
      );
    } finally {
      await _writeLog(
        session,
        'assistant.ask appUserId=$appUserId items=${metrics.itemCount} '
        'inputTokens=${metrics.inputTokens} '
        'outputTokens=${metrics.outputTokens} '
        'candidateCount=${metrics.candidateCount} '
        'suggestionCount=${metrics.suggestionCount} '
        'proposalLines=${metrics.proposalLines} '
        'quantityDropped=${metrics.quantityDropped} '
        'expiryDropped=${metrics.expiryDropped} '
        'actionsDropped=${metrics.actionsDropped} '
        'fetchRound=${metrics.fetchRound} '
        'durationMs=${stopwatch.elapsedMilliseconds} result=$resultCode '
        'remaining=$remainingForLog',
        failure: failure,
        releaseFailure: releaseFailure,
      );
    }
  }

  Future<void> _writeLog(
    Session session,
    String metricsLine, {
    String? failure,
    String? releaseFailure,
  }) async {
    try {
      final logSession = await session.serverpod.createSession();
      try {
        if (failure != null) {
          logSession.log('assistant.ask lỗi: $failure', level: LogLevel.error);
        }
        if (releaseFailure != null) {
          logSession.log(
            'assistant.quota release lỗi: $releaseFailure',
            level: LogLevel.error,
          );
        }
        logSession.log(metricsLine, level: LogLevel.info);
      } finally {
        await logSession.close();
      }
    } catch (_) {
      // Ghi log hỏng không được làm hỏng câu trả lời.
    }
  }
}
