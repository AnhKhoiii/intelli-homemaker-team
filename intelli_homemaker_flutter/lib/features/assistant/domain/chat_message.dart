import '../../meal_plan/domain/meal_type.dart';
import '../../settings/domain/recipe_ingredient.dart';
import 'fridge_proposal.dart';
import 'quota_status.dart';

enum ChatRole { user, assistant }

/// Một nguyên liệu còn thiếu đã khớp danh mục thực phẩm.
class MissingItemView {
  const MissingItemView({
    required this.foodItemId,
    required this.name,
    this.quantity = 0,
    this.unitId,
    this.unitName,
  });

  final String foodItemId;
  final String name;
  final double quantity;
  final String? unitId;
  final String? unitName;
}

/// Một thẻ món trợ lý gợi ý.
class MealSuggestionView {
  const MealSuggestionView({
    this.recipeId,
    required this.name,
    this.reason = '',
    this.useSoon = const [],
    this.have = const [],
    this.missing = const [],
    this.missingItems = const [],
  });

  /// `null` khi món chưa có công thức trong app.
  final String? recipeId;
  final String name;
  final String reason;
  final List<String> useSoon;
  final List<String> have;
  final List<String> missing;
  final List<MissingItemView> missingItems;
}

enum AssistantActionKind {
  addToMealPlan,
  updateMealPlan,
  deleteMealPlan,
  createShoppingTask,
  createFamilyTask,
  updateTask,
  deleteTask,
  createRecipe,
  updateRecipe,
  deleteRecipe,
}

/// Bản nháp công thức nấu ăn do trợ lý đề xuất (từ `RecipeDraftProposal`).
class AssistantRecipeDraft {
  const AssistantRecipeDraft({
    required this.name,
    this.description,
    this.mealType,
    this.prepTimeMinutes,
    this.servings,
    this.ingredients = const [],
    this.unmatchedIngredients = const [],
    this.steps = const [],
  });

  final String name;
  final String? description;
  final String? mealType;
  final int? prepTimeMinutes;
  final int? servings;
  final List<RecipeIngredient> ingredients;
  final List<String> unmatchedIngredients;
  final List<String> steps;
}

enum ActionStatus { pending, working, done, failed }

/// Một việc trợ lý đề xuất. Chỉ chạy khi người dùng bấm xác nhận. Không được
/// lưu cùng cuộc trò chuyện, nên mở lại cuộc cũ thì không còn thẻ.
class AssistantActionView {
  AssistantActionView({
    required this.kind,
    required this.meal,
    this.date,
    this.mealType,
    this.targetId,
    this.targetLabel,
    this.title,
    this.description,
    this.isCompleted,
    this.isUnsavedMeal = false,
    this.recipeDraft,
  });

  final AssistantActionKind kind;
  final MealSuggestionView meal;

  /// Ngày bữa ăn, hoặc hạn công việc (nửa đêm giờ máy). `null` khi không có hạn.
  final DateTime? date;

  /// Có với `addToMealPlan`, và tùy chọn với `updateMealPlan` / `deleteMealPlan`.
  final MealType? mealType;

  /// Id bản ghi đích (`MealPlanEntry` hoặc `FamilyTask`) với lệnh sửa hoặc xóa.
  final String? targetId;

  /// Nhãn bản ghi đích để hiển thị tóm tắt trước khi xác nhận.
  final String? targetLabel;

  /// Tiêu đề công việc mới (hoặc tiêu đề mới khi sửa).
  final String? title;

  /// Mô tả công việc mới (hoặc mô tả mới khi sửa).
  final String? description;

  /// Trạng thái hoàn thành mới với `updateTask` (`null` nếu không đổi).
  final bool? isCompleted;

  /// `true` khi món chưa có công thức lưu trong app (món tự do).
  final bool isUnsavedMeal;

  /// Bản nháp công thức cho `createRecipe` và `updateRecipe`.
  final AssistantRecipeDraft? recipeDraft;

  ActionStatus status = ActionStatus.pending;

  /// Câu ngắn hiện trên thẻ sau khi xác nhận.
  String? note;
}

/// Câu trả lời của trợ lý.
class AssistantAnswer {
  const AssistantAnswer({
    required this.text,
    this.suggestions = const [],
    this.allergyApplied = false,
    this.quota,
    this.fridgeProposal,
    this.conversationId,
    this.actions = const [],
  });

  /// Việc trợ lý đề xuất, chờ xác nhận.
  final List<AssistantActionView> actions;

  final FridgeProposal? fridgeProposal;
  final String text;
  final List<MealSuggestionView> suggestions;
  final bool allergyApplied;

  /// Lượt còn lại sau câu này. `null` khi chưa biết.
  final QuotaStatus? quota;

  /// Mã cuộc trò chuyện trên máy chủ.
  final String? conversationId;
}

/// Tóm tắt một cuộc trò chuyện để hiển thị trong danh sách.
class ConversationSummary {
  const ConversationSummary({
    required this.id,
    required this.title,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final DateTime updatedAt;
}

/// Chi tiết một cuộc trò chuyện khi mở lại.
class ConversationDetail {
  const ConversationDetail({
    required this.id,
    required this.title,
    required this.messages,
  });

  final String id;
  final String title;
  final List<ChatMessage> messages;
}

/// Một tin nhắn trong màn chat.
class ChatMessage {
  ChatMessage({
    required this.role,
    required this.text,
    this.suggestions = const [],
    this.allergyApplied = false,
    this.fridgeProposal,
    this.actions = const [],
  });

  /// Việc trợ lý đề xuất kèm tin này.
  final List<AssistantActionView> actions;

  /// Thẻ cập nhật tủ đi kèm tin của trợ lý.
  final FridgeProposal? fridgeProposal;

  final ChatRole role;
  final String text;

  /// Thẻ món đi kèm tin của trợ lý.
  final List<MealSuggestionView> suggestions;

  /// Trợ lý đã tránh nguyên liệu người dùng nói tới.
  final bool allergyApplied;

  /// Câu báo lỗi khi câu hỏi này chưa được trả lời.
  String? error;

  /// Có thể gửi lại câu hỏi này.
  bool canRetry = false;
}
