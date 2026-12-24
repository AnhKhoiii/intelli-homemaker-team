import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/ai_consent_service.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_conversations.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_quota_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_settings_service.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/meal_recipe_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// API trợ lý bếp AI.
///
/// Tắt log session để câu hỏi và lịch sử không bị lưu vào bảng log. Vì vậy
/// dòng log số liệu được ghi qua một session nội bộ riêng.
class AssistantEndpoint extends Endpoint {
  final AssistantConversations _conversations = AssistantConversations();
  final AssistantQuotaService _quotas = AssistantQuotaService();
  final AiConsentService _consents = AiConsentService();
  final AssistantSettingsService _settings = AssistantSettingsService();
  final AppUserService _appUsers = AppUserService();
  final MealRecipeService _recipes = MealRecipeService();
  final FamilyGroupService _familyGroups = FamilyGroupService();

  @override
  bool get requireLogin => true;

  @override
  bool get logSessions => false;

  /// `true` khi người gọi đã đồng ý và sự đồng ý còn hiệu lực.
  Future<bool> getConsentStatus(Session session) async {
    final user = await _requireCurrentAppUser(session);
    return _consents.isActive(session, user.id!);
  }

  /// Đồng ý cho trợ lý gửi dữ liệu tủ lạnh tới dịch vụ AI.
  Future<void> giveConsent(Session session) async {
    final user = await _requireCurrentAppUser(session);
    await _consents.give(session, user.id!);
  }

  /// Rút lại sự đồng ý và xóa toàn bộ lịch sử trò chuyện của người gọi trong
  /// cùng một transaction.
  Future<void> revokeConsent(Session session) async {
    final user = await _requireCurrentAppUser(session);
    await session.db.transaction((transaction) async {
      await _consents.revoke(session, user.id!, transaction: transaction);
      await _conversations.deleteAllFor(
        session,
        user.id!,
        transaction: transaction,
      );
    });
  }

  /// Cài đặt trợ lý AI của người gọi.
  Future<AssistantSettingsView> getSettings(Session session) async {
    final user = await _requireCurrentAppUser(session);
    return _settings.getForUser(session, user.id!);
  }

  /// Cập nhật cài đặt trợ lý AI của người gọi.
  Future<AssistantSettingsView> updateSettings(
    Session session,
    bool allowUnsavedMealPlan,
  ) async {
    final user = await _requireCurrentAppUser(session);
    return _settings.updateForUser(
      session,
      user.id!,
      allowUnsavedMealPlan: allowUnsavedMealPlan,
    );
  }

  /// Lượt hỏi còn lại trong ngày của người gọi.
  Future<AssistantQuota> getQuota(Session session) async {
    final user = await _requireCurrentAppUser(session);
    return _quotas.current(
      session,
      user.id!,
      limit: AssistantQuotaService.limit(session),
    );
  }

  /// Danh sách cuộc trò chuyện của người gọi trong gia đình [familyGroupId].
  Future<List<AssistantConversationSummary>> listConversations(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    final user = await _requireCurrentAppUser(session);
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
    final user = await _requireCurrentAppUser(session);
    return _orNotFound(() => _conversations.get(session, user.id!, id));
  }

  /// Xóa một cuộc trò chuyện của người gọi.
  Future<void> deleteConversation(
    Session session,
    UuidValue id,
  ) async {
    final user = await _requireCurrentAppUser(session);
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
  }) async {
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
      final user = await _requireCurrentAppUser(session);
      appUserId = user.id!;

      final trimmedQuestion = AssistantConversations.validateQuestion(question);
      if (!await _consents.isActive(session, appUserId)) {
        throw AssistantException(
          code: AssistantErrorCode.consentRequired,
          message: 'Bạn cần đồng ý chia sẻ dữ liệu trước khi hỏi trợ lý.',
        );
      }
      await _requireMember(session, familyGroupId, appUserId);

      final limit = AssistantQuotaService.limit(session);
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
        recentRecipes: await _recipes.listRecentReadable(
          session,
          appUserId: appUserId,
          ids: recentRecipeIds ?? const [],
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

  Future<AppUser> _requireCurrentAppUser(Session session) async {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw const ForbiddenException('Yêu cầu đăng nhập.');
    }
    return _appUsers.getOrCreateByAuthUserId(session, authInfo.authUserId);
  }
}
