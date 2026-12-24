import '../../meal_plan/domain/meal_type.dart';
import '../../recipes/domain/recipe_ingredient.dart';
import 'meal_suggestion.dart';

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

/// Một món trong bữa: công thức (có [recipeId]) hoặc món tự do.
class MealDish {
  const MealDish({this.recipeId, required this.name});

  final String? recipeId;
  final String name;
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
    this.targetDish,
    this.newDish,
    this.keptDishes = const [],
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

  /// Món của bữa bị chuyển, đổi hoặc bỏ. `null` khi đề xuất nói tới cả bữa.
  final MealDish? targetDish;

  /// Món mới thay cho [targetDish], hoặc thêm vào bữa trống.
  final MealDish? newDish;

  /// Tên các món còn lại của bữa cũ, để hiện "Giữ nguyên".
  final List<String> keptDishes;

  ActionStatus status = ActionStatus.pending;

  /// Câu ngắn hiện trên thẻ sau khi xác nhận.
  String? note;
}
