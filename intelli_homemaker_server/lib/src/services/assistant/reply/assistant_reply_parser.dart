import 'dart:convert';

import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/string_helper.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_handler.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_registry.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/assistant_context.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_limits.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';

/// Kết quả đọc JSON của AI: câu trả lời cùng nguyên liệu bản nháp còn thô.
class ParsedReply {
  const ParsedReply({
    required this.reply,
    this.draftIngredients = const {},
    this.droppedActions = 0,
  });

  final AssistantReply reply;

  /// Số mục `actions` của AI bị bỏ vì loại lạ hoặc lớp xử lý trả `null`.
  /// Không tính mục trùng hay vượt quá giới hạn số đề xuất.
  final int droppedActions;

  /// Nguyên liệu thô của bản nháp công thức, khóa là vị trí của đề xuất trong
  /// `reply.actions`.
  final Map<int, List<RawDraftIngredient>> draftIngredients;
}

/// Giải mã [json] thành một map, hoặc ném `AiUnavailableError('bad_json')`.
Map<Object?, Object?> decodeAssistantJson(String json) {
  const badJson = AiUnavailableError('bad_json');
  final Object? decoded;
  try {
    decoded = jsonDecode(json);
  } on FormatException {
    throw badJson;
  }
  if (decoded is! Map) throw badJson;
  return decoded;
}

/// Đọc JSON của AI thành [ParsedReply].
///
/// Chỉ giữ gợi ý và đề xuất hợp lệ. Với món có công thức, mọi dữ liệu trừ lý
/// do đều lấy từ danh sách ứng viên của server. Bỏ đề xuất trùng và giới hạn
/// số đề xuất là việc của lớp này, không phải của từng lớp xử lý.
class AssistantReplyParser {
  static const String emptyTextFallback =
      'Mình đã chuẩn bị đề xuất bên dưới, bạn xem nhé.';

  AssistantReplyParser(this._actions);

  final AssistantActionRegistry _actions;

  ParsedReply parse(
    String json, {
    required List<SuggestionCandidate> candidates,
    required List<String> expiringSoon,
    required List<String> userMessages,
    DateTime? now,
    bool allowUnsavedMealPlan = false,
    List<IndexedMealPlan> mealPlans = const [],
    List<IndexedFamilyTask> tasks = const [],
  }) {
    const badJson = AiUnavailableError('bad_json');
    final decoded = decodeAssistantJson(json);
    final rawText = decoded['text'];
    final raw = decoded['suggestions'];
    if (rawText is! String || raw is! List) throw badJson;

    final byRef = {for (final c in candidates) c.ref: c};
    final suggestions = _parseSuggestions(
      raw,
      byRef: byRef,
      expiringSoon: expiringSoon,
    );
    final parsedActions = _parseActions(
      decoded['actions'],
      ActionParseContext(
        candidatesByRef: byRef,
        mealPlansByRef: {for (final m in mealPlans) m.ref: m},
        tasksByRef: {for (final t in tasks) t.ref: t},
        today: MealSuggestionService.vietnamDate(now ?? DateTime.now()),
        allowUnsavedMealPlan: allowUnsavedMealPlan,
        userMessages: userMessages,
      ),
    );

    // AI chỉ trả đề xuất mà quên lời dẫn thì vẫn dùng được, nhưng chỉ khi còn
    // đề xuất hợp lệ sau khi lọc: câu dẫn không được hứa đề xuất đã bị bỏ.
    final hasContent =
        suggestions.isNotEmpty || parsedActions.actions.isNotEmpty;
    if (rawText.trim().isEmpty && !hasContent) throw badJson;
    final text = rawText.trim().isEmpty ? emptyTextFallback : rawText;

    return ParsedReply(
      droppedActions: parsedActions.dropped,
      reply: AssistantReply(
        text: cut(text.trim(), AssistantLimits.maxReplyLength),
        suggestions: suggestions,
        allergyApplied:
            suggestions.isNotEmpty && decoded['allergyApplied'] == true,
        actions: parsedActions.actions,
      ),
      draftIngredients: parsedActions.draftIngredients,
    );
  }

  List<MealSuggestion> _parseSuggestions(
    List<Object?> raw, {
    required Map<String, SuggestionCandidate> byRef,
    required List<String> expiringSoon,
  }) {
    final usedRefs = <String>{};
    final suggestions = <MealSuggestion>[];
    for (final entry in raw) {
      if (suggestions.length == AssistantLimits.maxSuggestions) break;
      if (entry is! Map) continue;
      final rawName = entry['name'];
      if (rawName is! String) continue;
      final name = MealSuggestionService.flattenName(rawName);
      if (name.isEmpty) continue;
      final rawReason = entry['reason'];
      final reason = rawReason is String
          ? cut(rawReason.trim(), AssistantLimits.maxReasonLength)
          : '';

      final ref = entry['ref'];
      if (ref == null) {
        suggestions.add(
          MealSuggestion(
            name: name,
            reason: reason,
            useSoon: [
              for (final item in cleanNames(entry['useSoon']))
                if (expiringSoon.any(
                  (soon) => StringHelper.equalsNormalized(soon, item),
                ))
                  item,
            ],
            have: cleanNames(entry['have']),
            missing: cleanNames(entry['missing']),
            missingItems: [],
          ),
        );
        continue;
      }
      final candidate = byRef[ref];
      if (candidate == null || !usedRefs.add(candidate.ref)) continue;
      suggestions.add(
        MealSuggestion(
          recipeId: candidate.recipe.id,
          name: candidate.recipe.name,
          reason: reason,
          useSoon: candidate.useSoon,
          have: candidate.have,
          missing: candidate.missing,
          missingItems: candidate.missingItems,
        ),
      );
    }
    return suggestions;
  }

  ({
    List<AssistantAction> actions,
    Map<int, List<RawDraftIngredient>> draftIngredients,
    int dropped,
  })
  _parseActions(Object? raw, ActionParseContext context) {
    if (raw is! List) {
      return (actions: [], draftIngredients: const {}, dropped: 0);
    }
    var dropped = 0;
    final actions = <AssistantAction>[];
    final draftIngredients = <int, List<RawDraftIngredient>>{};
    final seen = <String>{};
    for (final entry in raw) {
      if (actions.length == AssistantLimits.maxActions) break;
      if (entry is! Map) {
        dropped++;
        continue;
      }
      final handler = _actions.handlerFor(entry['type']);
      final parsed = handler?.parse(entry, context);
      if (parsed == null) {
        dropped++;
        continue;
      }
      final action = parsed.action;

      final key =
          '${action.type.name}|'
          '${action.targetId?.uuid ?? action.meal.recipeId?.uuid ?? (action.title ?? action.meal.name).toLowerCase()}'
          '|${action.date}|${action.mealType}'
          '|${action.targetDish?.name.toLowerCase()}';
      if (!seen.add(key)) continue;
      if (parsed.draftIngredients.isNotEmpty) {
        draftIngredients[actions.length] = parsed.draftIngredients;
      }
      actions.add(action);
    }
    return (
      actions: actions,
      draftIngredients: draftIngredients,
      dropped: dropped,
    );
  }
}
