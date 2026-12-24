import '../../meal_plan/domain/meal_type.dart';
import '../domain/assistant_action.dart';

/// Kết quả thêm một món vào lịch ăn.
enum MealPlanAddResult {
  added,

  /// Bữa đó đã có món này rồi, không thêm lần nữa.
  alreadyPlanned,
}

/// Ghi lịch ăn theo đề xuất của trợ lý. Lỗi được ném dưới dạng
/// `AssistantFailure`. Việc bản ghi [entryId] có tồn tại hay không là của máy
/// chủ, bản Mock không kiểm.
abstract interface class AssistantMealPlanRepository {
  /// Thêm công thức [recipeId] (hoặc món tự do khi [recipeId] là `null`) vào
  /// bữa [mealType] ngày [date] trong lịch ăn của gia đình [familyGroupId].
  Future<MealPlanAddResult> addRecipeToMealPlan({
    required String familyGroupId,
    String? recipeId,
    required String recipeName,
    required DateTime date,
    required MealType mealType,
  });

  /// Chuyển, đổi hoặc gộp món của bữa [entryId], tất cả trong một giao dịch
  /// ở máy chủ. [dish] là món bị đụng tới (`null` là cả bữa), [newDish] là món
  /// thay vào. [date] và [mealType] là `null` khi không đổi. Trả `true` khi
  /// món được gộp vào một bữa đã có.
  Future<bool> changeMeal({
    required String familyGroupId,
    required String entryId,
    MealDish? dish,
    MealDish? newDish,
    DateTime? date,
    MealType? mealType,
  });

  /// Bỏ một món khỏi bữa [entryId]. Món cuối cùng bị bỏ thì bữa bị xóa.
  Future<void> removeDish({
    required String familyGroupId,
    required String entryId,
    required MealDish dish,
  });

  /// Xóa một bản ghi lịch ăn [entryId] của gia đình [familyGroupId].
  Future<void> deleteMealPlanEntry({
    required String familyGroupId,
    required String entryId,
  });
}
