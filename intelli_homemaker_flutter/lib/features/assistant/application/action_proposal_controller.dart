import 'package:flutter/foundation.dart';

import '../../meal_plan/domain/meal_type.dart';
import '../data/assistant_meal_plan_repository.dart';
import '../domain/assistant_failure.dart';
import '../domain/chat_message.dart';

/// Kết quả bấm "Thêm vào lịch ăn" trên một thẻ món.
enum AddToMealPlanOutcome {
  added,
  alreadyPlanned,

  /// Món AI tự nghĩ, chưa có công thức trong app.
  noRecipe,

  /// Gia đình đang dùng đã đổi sau khi mở màn chat.
  familyChanged,
  failed,
}

/// Kết quả một lần xác nhận đề xuất. `message` rỗng thì không hiện câu nào.
typedef ActionResult = ({bool done, String message});

/// Chạy các đề xuất sau khi người dùng xác nhận. Chỉ controller này được sửa
/// `AssistantActionView.status`.
class ActionProposalController extends ChangeNotifier {
  ActionProposalController({
    required this._mealPlans,
    required this.familyGroupId,
    required this._isFamilyCurrent,
  });

  /// Gia đình của màn chat, `null` khi mở màn lúc chưa chọn gia đình.
  final String? familyGroupId;

  final AssistantMealPlanRepository _mealPlans;
  final bool Function() _isFamilyCurrent;
  bool _isDisposed = false;

  bool get hasFamily => familyGroupId != null;

  /// Gia đình đang dùng trong app vẫn là gia đình của màn chat.
  bool get isFamilyCurrent => hasFamily && _isFamilyCurrent();

  /// Chạy một đề xuất đã xác nhận: đang chạy hoặc đã xong thì không làm gì,
  /// gia đình đã đổi thì báo lỗi, lỗi lạ dùng [fallbackErrorMessage].
  Future<ActionResult> run(
    AssistantActionView action, {
    required Future<String> Function(String familyGroupId) execute,
    required String fallbackErrorMessage,
  }) async {
    if (action.status == ActionStatus.working ||
        action.status == ActionStatus.done) {
      return (done: false, message: '');
    }
    final familyId = familyGroupId;
    if (familyId == null || !isFamilyCurrent) {
      return _fail(action, AssistantFailure.familyChangedMessage);
    }
    action
      ..status = ActionStatus.working
      ..note = null;
    _notify();
    try {
      final successNote = await execute(familyId);
      action
        ..status = ActionStatus.done
        ..note = successNote;
      _notify();
      return (done: true, message: successNote);
    } on AssistantFailure catch (failure) {
      return _fail(action, failure.message);
    } catch (_) {
      return _fail(action, fallbackErrorMessage);
    }
  }

  /// Thêm món của [suggestion] vào lịch ăn của gia đình màn chat. Không gọi
  /// AI nên không tốn lượt hỏi.
  Future<AddToMealPlanOutcome> addToMealPlan(
    MealSuggestionView suggestion, {
    required DateTime date,
    required MealType mealType,
    bool allowUnsaved = false,
  }) async {
    final recipeId = suggestion.recipeId;
    if (!allowUnsaved && recipeId == null) return AddToMealPlanOutcome.noRecipe;
    final familyId = familyGroupId;
    if (familyId == null || !isFamilyCurrent) {
      return AddToMealPlanOutcome.familyChanged;
    }
    try {
      final result = await _mealPlans.addRecipeToMealPlan(
        familyGroupId: familyId,
        recipeId: recipeId,
        recipeName: suggestion.name,
        date: date,
        mealType: mealType,
      );
      return switch (result) {
        MealPlanAddResult.added => AddToMealPlanOutcome.added,
        MealPlanAddResult.alreadyPlanned => AddToMealPlanOutcome.alreadyPlanned,
      };
    } catch (_) {
      return AddToMealPlanOutcome.failed;
    }
  }

  /// Đánh dấu một đề xuất đã xong ở nơi khác (ví dụ sheet đi chợ hoặc việc nhà).
  void markDone(AssistantActionView action, String note) {
    action
      ..status = ActionStatus.done
      ..note = note;
    _notify();
  }

  /// Đánh dấu một đề xuất thất bại (ví dụ khi đã đổi gia đình).
  void markFailed(AssistantActionView action, String note) {
    _fail(action, note);
  }

  ActionResult _fail(AssistantActionView action, String message) {
    action
      ..status = ActionStatus.failed
      ..note = message;
    _notify();
    return (done: false, message: message);
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
