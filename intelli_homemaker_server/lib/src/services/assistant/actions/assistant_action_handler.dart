import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/assistant_context.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';
import 'package:serverpod/serverpod.dart' show UuidValue;

/// Dữ liệu server một lớp xử lý đề xuất được phép dùng. Mọi `id` thật lấy từ
/// đây, không bao giờ từ AI.
class ActionParseContext {
  const ActionParseContext({
    required this.candidatesByRef,
    required this.mealPlansByRef,
    required this.tasksByRef,
    required this.today,
    required this.allowUnsavedMealPlan,
    required this.userMessages,
  });

  final Map<String, SuggestionCandidate> candidatesByRef;
  final Map<String, IndexedMealPlan> mealPlansByRef;
  final Map<String, IndexedFamilyTask> tasksByRef;

  /// Ngày hôm nay theo giờ Việt Nam.
  final DateTime today;
  final bool allowUnsavedMealPlan;

  /// Các tin của người dùng trong đoạn hội thoại gửi cho AI, để phân biệt điều
  /// họ đã nói với điều AI tự đoán.
  final List<String> userMessages;
}

/// Nguyên liệu bản nháp công thức do AI ghi, chưa đối chiếu danh mục.
class RawDraftIngredient {
  const RawDraftIngredient({
    required this.name,
    required this.quantity,
    required this.unit,
  });

  final String name;
  final double? quantity;
  final String unit;
}

class ParsedAction {
  const ParsedAction(this.action, {this.draftIngredients = const []});

  final AssistantAction action;

  /// Nguyên liệu bản nháp chưa đối chiếu danh mục.
  final List<RawDraftIngredient> draftIngredients;
}

/// Đọc một loại đề xuất của AI.
///
/// Mỗi giá trị của [AssistantActionType] có đúng một lớp. Lớp là hàm thuần:
/// không ném lỗi, không đọc database. Đề xuất thiếu hay sai trả `null` và bị
/// bỏ, không làm hỏng cả câu trả lời. Việc bỏ đề xuất trùng và giới hạn số
/// đề xuất thuộc về `AssistantReplyParser`.
abstract interface class AssistantActionHandler {
  AssistantActionType get type;

  /// `null` khi đề xuất thiếu hoặc sai. Không ném lỗi, không đọc database.
  ParsedAction? parse(Map<Object?, Object?> entry, ActionParseContext context);
}

/// Mã đích của đề xuất sửa hoặc xóa. Ưu tiên `targetRef`, không có thì lấy
/// `ref` và đánh dấu [usedFallbackRef].
({String ref, bool usedFallbackRef})? resolveTargetRef(
  Map<Object?, Object?> entry,
) {
  final rawTarget = entry['targetRef'];
  if (rawTarget is String && rawTarget.trim().isNotEmpty) {
    return (ref: rawTarget.trim(), usedFallbackRef: false);
  }
  final rawRef = entry['ref'];
  if (rawRef is String && rawRef.trim().isNotEmpty) {
    return (ref: rawRef.trim(), usedFallbackRef: true);
  }
  return null;
}

/// Tên món đã làm phẳng, hoặc chuỗi rỗng khi [raw] không phải chữ.
String readDishName(Object? raw) =>
    raw is String ? MealSuggestionService.flattenName(raw) : '';

MealSuggestion mealFromCandidate(SuggestionCandidate candidate) =>
    MealSuggestion(
      recipeId: candidate.recipe.id,
      name: candidate.recipe.name,
      reason: '',
      useSoon: candidate.useSoon,
      have: candidate.have,
      missing: candidate.missing,
      missingItems: candidate.missingItems,
    );

MealSuggestion placeholderMeal(
  String name, {
  UuidValue? recipeId,
  List<String> missing = const [],
}) => MealSuggestion(
  recipeId: recipeId,
  name: name,
  reason: '',
  useSoon: const [],
  have: const [],
  missing: missing,
  missingItems: const [],
);

/// Tên các món của một bữa ăn đã lên lịch, bỏ tên rỗng.
List<String> mealPlanDishNames(MealPlanEntry entry) => [
  for (final m in entry.meals ?? const <MealRecipe>[])
    if (MealSuggestionService.flattenName(m.name).isNotEmpty)
      MealSuggestionService.flattenName(m.name),
];

/// Nhãn một bữa ăn đã lên lịch, ví dụ `06/12/2026 - bữa tối: Canh cá`.
String formatMealPlanLabel(MealPlanEntry entry) {
  final datePart = entry.scheduledAt == null
      ? ''
      : formatDate(MealSuggestionService.vietnamDate(entry.scheduledAt!));
  final slot = mealSlotLabel(entry.description) ?? 'bữa ăn';
  final dishNames = mealPlanDishNames(entry);
  final dishesText = dishNames.isEmpty
      ? '(chưa ghi món)'
      : dishNames.join(', ');
  return datePart.isEmpty
      ? '$slot: $dishesText'
      : '$datePart - $slot: $dishesText';
}
