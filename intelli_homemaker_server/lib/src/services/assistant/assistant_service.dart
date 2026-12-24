import 'dart:convert';

import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_registry.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ask_deadline.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_limits.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/assistant_reply_parser.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/assistant_response_schema.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/catalog_resolver.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_client_factory.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_context_loader.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/context_fetch_request.dart';
import 'package:intelli_homemaker_server/src/services/assistant/prompt/assistant_prompt_builder.dart';
import 'package:intelli_homemaker_server/src/services/assistant/fridge_proposal_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';
import 'package:intelli_homemaker_server/src/services/meal_recipe_suggestion_service.dart';
import 'package:serverpod/serverpod.dart';

/// Số liệu một lượt hỏi, chỉ dùng để ghi log (không chứa nội dung).
class AssistantMetrics {
  int itemCount = 0;
  int inputTokens = 0;
  int outputTokens = 0;
  int candidateCount = 0;
  int suggestionCount = 0;
  int proposalLines = 0;
  int quantityDropped = 0;
  int expiryDropped = 0;
  int actionsDropped = 0;
  bool fetchRound = false;
  bool blocked = false;
}

/// Trợ lý bếp: dựng lời nhắc từ tủ lạnh và gọi dịch vụ AI.
///
/// Đây là nơi duy nhất quyết định dữ liệu nào được gửi ra ngoài. Không gửi
/// email, tên người, tên gia đình hay id. Việc kiểm tra đăng nhập, đồng ý và
/// tư cách thành viên thuộc về tầng Endpoint.
class AssistantService {
  AssistantService({
    AssistantContextLoader? contextLoader,
    Future<HomeAndPublicRecipes> Function(
      Session session,
      int appUserId,
      UuidValue familyGroupId,
    )?
    recipeLoader,
    Future<List<MeasuringUnit>> Function(Session session)? unitLoader,
    Future<List<FoodItem>> Function(Session session)? catalogLoader,
    DateTime Function()? clock,
    AiChatClient? Function(Session session)? clients,
    AssistantActionRegistry? actions,
  }) : _clients = clients ?? AiClientFactory.forSession,
       _actions = actions ?? AssistantActionRegistry.standard,
       _contextLoader = contextLoader ?? AssistantContextLoader(),
       _recipeLoader =
           recipeLoader ??
           ((session, appUserId, familyGroupId) =>
               MealRecipeSuggestionService().listForSuggestion(
                 session,
                 appUserId: appUserId,
                 familyGroupId: familyGroupId,
               )),
       _unitLoader =
           unitLoader ??
           ((session) => MeasuringUnit.db.find(
             session,
             orderBy: (t) => t.name,
           )),
       _catalogLoader =
           catalogLoader ??
           ((session) => FoodItem.db.find(
             session,
             orderBy: (t) => t.name,
           )),
       _clock = clock ?? DateTime.now;
  static const String blockedReply =
      'Mình không thể trả lời câu này. Bạn thử hỏi về món ăn hoặc đồ trong tủ nhé.';
  static const String emptyProposalNote =
      'Mình chưa lập được thay đổi nào cho tủ. Bạn nói rõ tên món và số lượng giúp mình nhé.';
  static const String noProposalNote =
      'Mình chưa lập được đề xuất nào. Bạn nói rõ hơn giúp mình nhé.';
  static const String unavailableMessage =
      'Trợ lý đang bận hoặc mất kết nối. Bạn thử lại nhé.';

  /// Cách tạo client AI cho một lượt hỏi. Test truyền bản giả.
  final AiChatClient? Function(Session session) _clients;
  final AssistantActionRegistry _actions;
  late final AssistantReplyParser _parser = AssistantReplyParser(_actions);
  late final AssistantResponseSchema _schema = AssistantResponseSchema(
    _actions,
  );
  final CatalogResolver _catalog = const CatalogResolver();
  final AssistantPromptBuilder _prompts = const AssistantPromptBuilder();
  final AssistantContextLoader _contextLoader;
  final Future<HomeAndPublicRecipes> Function(
    Session session,
    int appUserId,
    UuidValue familyGroupId,
  )
  _recipeLoader;
  final Future<List<MeasuringUnit>> Function(Session session) _unitLoader;
  final Future<List<FoodItem>> Function(Session session) _catalogLoader;
  final DateTime Function() _clock;
  final MealSuggestionService _suggestions = MealSuggestionService();
  final FridgeProposalService _proposals = FridgeProposalService();

  /// Hỏi trợ lý về tủ lạnh của gia đình [familyGroupId]. Người gọi phải đã
  /// được kiểm tra là thành viên.
  Future<AssistantReply> answer(
    Session session, {
    required int appUserId,
    required UuidValue familyGroupId,
    required List<AssistantChatMessage> conversation,
    required AssistantMetrics metrics,
    List<MealRecipe> recentRecipes = const [],
    AskDeadline? deadline,
  }) async {
    final budget = deadline ?? AskDeadline();
    final client = _clients(session);
    if (client == null) {
      throw const AiUnavailableError('missing_api_key');
    }

    final now = _clock();
    var bundle = await _contextLoader.loadDefault(
      session,
      appUserId: appUserId,
      familyGroupId: familyGroupId,
      now: now,
    );
    var items = bundle.promptFridgeItems;
    metrics.itemCount = items.length;

    final recipes = await _recipeLoader(session, appUserId, familyGroupId);
    var candidates = _suggestions.appendRecent(
      _suggestions.buildCandidates(
        items,
        recipes,
        now,
        currentAppUserId: appUserId,
      ),
      recentRecipes,
      items,
      now,
      currentAppUserId: appUserId,
    );
    metrics.candidateCount = candidates.length;

    final units = await _unitLoader(session);

    final round1 = await client.complete(
      system: _prompts.build(
        items,
        now,
        candidates: candidates,
        units: units,
        bundle: bundle,
      ),
      messages: conversation,
      timeout: _timeLeft(budget),
      responseSchema: _schema.withFetch,
    );
    metrics
      ..inputTokens = round1.inputTokens
      ..outputTokens = round1.outputTokens
      ..blocked = round1.stopReason == AiStopReason.blocked;

    final stoppedEarly = _checkRound(round1);
    if (stoppedEarly != null) return stoppedEarly;

    final decodedRound1 = decodeAssistantJson(round1.text);
    final fetchRequests = parseFetchRequests(
      decodedRound1['fetchContext'],
      now: now,
    );

    var finalJson = round1.text;
    if (fetchRequests.isNotEmpty) {
      bundle = await _contextLoader.loadRequested(
        session,
        familyGroupId: familyGroupId,
        base: bundle,
        requests: fetchRequests,
        now: now,
        appUserId: appUserId,
      );
      metrics.fetchRound = true;
      items = bundle.promptFridgeItems;
      metrics.itemCount = items.length;
      candidates = _suggestions.appendRecent(
        _suggestions.buildCandidates(
          items,
          recipes,
          now,
          currentAppUserId: appUserId,
        ),
        recentRecipes,
        items,
        now,
        currentAppUserId: appUserId,
      );
      metrics.candidateCount = candidates.length;

      final round2 = await client.complete(
        system: _prompts.build(
          items,
          now,
          candidates: candidates,
          units: units,
          bundle: bundle,
        ),
        messages: conversation,
        timeout: _timeLeft(budget),
        responseSchema: _schema.finalRound,
      );
      metrics
        ..inputTokens += round2.inputTokens
        ..outputTokens += round2.outputTokens
        ..blocked = round2.stopReason == AiStopReason.blocked;

      final stopped = _checkRound(round2);
      if (stopped != null) return stopped;
      finalJson = round2.text;
    }

    final parsed = _parser.parse(
      finalJson,
      candidates: candidates,
      expiringSoon: _suggestions.expiringSoonNames(items, now),
      userMessages: [
        for (final message in conversation)
          if (message.role == AssistantRole.user) message.text,
      ],
      now: now,
      allowUnsavedMealPlan: bundle.allowUnsavedMealPlan,
      mealPlans: bundle.mealPlans,
      tasks: bundle.tasks,
    );
    final reply = _catalog.needsCatalog(parsed)
        ? _catalog.resolve(
            parsed,
            catalog: await _catalogLoader(session),
            units: units,
          )
        : parsed.reply;
    metrics.suggestionCount = reply.suggestions.length;
    final dropped = DroppedValues();
    metrics.actionsDropped = parsed.droppedActions;
    final withProposal = await _attachProposal(
      session,
      reply,
      finalJson,
      familyGroupId: familyGroupId,
      sent: items,
      stock: bundle.allFridgeItems,
      units: units,
      now: now,
      candidates: candidates,
      latestUserMessage: conversation.last.text,
      dropped: dropped,
      droppedActions: parsed.droppedActions,
    );
    metrics
      ..proposalLines = withProposal.fridgeProposal?.lines.length ?? 0
      ..quantityDropped = dropped.quantity
      ..expiryDropped = dropped.expiry;
    return withProposal;
  }

  /// Thời gian còn cho một lượt gọi AI. Còn dưới [AssistantLimits.minAiCallTime]
  /// thì ném `timeout` và không gửi gì; lượt hỏi được trả như mọi lỗi AI.
  Duration _timeLeft(AskDeadline deadline) {
    final left = deadline.remaining;
    if (left < AssistantLimits.minAiCallTime) {
      throw const AiUnavailableError('timeout');
    }
    return left;
  }

  /// Kiểm một lượt AI. Bị chặn thì trả câu trả lời cố định (lượt vẫn tính).
  /// Bị cắt thì ném lỗi vì JSON nửa vời không đọc được. Đủ thì trả `null`.
  AssistantReply? _checkRound(AiChatResult round) {
    switch (round.stopReason) {
      case AiStopReason.blocked:
        return AssistantReply(
          text: blockedReply,
          suggestions: [],
          allergyApplied: false,
          actions: [],
        );
      case AiStopReason.truncated:
        throw const AiUnavailableError('truncated');
      case AiStopReason.completed:
        return null;
    }
  }

  /// Nối thẻ cập nhật tủ vào [reply]. [json] đã được [parseReply] chấp nhận.
  Future<AssistantReply> _attachProposal(
    Session session,
    AssistantReply reply,
    String json, {
    required UuidValue familyGroupId,
    required List<FridgeItem> sent,
    required List<FridgeItem> stock,
    required List<MeasuringUnit> units,
    required DateTime now,
    required List<SuggestionCandidate> candidates,
    required String latestUserMessage,
    required DroppedValues dropped,
    required int droppedActions,
  }) async {
    final decoded = jsonDecode(json) as Map;
    final rawChanges = decoded['fridgeChanges'];
    final changes = rawChanges is List ? rawChanges : const <Object?>[];
    final ref = decoded['cookedRecipeRef'];
    final saidCooked = ref is String && RegExp(r'^R\d+$').hasMatch(ref);
    // Ghi chú cuối câu trả lời. Mọi ghi chú dùng chung một lần cắt chữ để
    // tổng không vượt giới hạn.
    final notes = <String>[
      if (droppedActions > 0 && reply.actions.isEmpty) noProposalNote,
    ];
    if (changes.isEmpty && !saidCooked) return _withNotes(reply, notes);

    final proposal = _proposals.build(
      changes,
      familyGroupId: familyGroupId,
      sent: sent,
      stock: stock,
      // So khớp bỏ dấu không làm được bằng SQL, như `FoodItem` search.
      catalog: await _catalogLoader(session),
      units: units,
      now: now,
      latestUserMessage: latestUserMessage,
      cooked: candidates.where((c) => c.ref == ref).firstOrNull?.recipe,
      dropped: dropped,
    );
    if (proposal != null) {
      return _withNotes(reply.copyWith(fridgeProposal: proposal), notes);
    }
    return _withNotes(reply, [emptyProposalNote, ...notes]);
  }

  /// Nối [notes] vào cuối câu trả lời, mỗi ghi chú một dòng, rồi cắt phần
  /// lời dẫn để tổng không vượt [AssistantLimits.maxReplyLength].
  AssistantReply _withNotes(AssistantReply reply, List<String> notes) {
    if (notes.isEmpty) return reply;
    final noteLength = notes.fold<int>(0, (sum, n) => sum + 1 + n.runes.length);
    final room = AssistantLimits.maxReplyLength - noteLength;
    return reply.copyWith(
      text: '${cut(reply.text, room)}\n${notes.join('\n')}',
    );
  }
}
