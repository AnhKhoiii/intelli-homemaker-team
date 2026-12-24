import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_handler.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/meal_plan_actions.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/recipe_actions.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/task_actions.dart';

/// Danh sách lớp xử lý đề xuất theo thứ tự.
///
/// Thứ tự là chuẩn cho `enum` trong khuôn JSON, nên đổi thứ tự là đổi nội
/// dung gửi sang AI. Tên một loại là `type.name`. Thiếu loại nào thì test
/// phát hiện, không kiểm lúc chạy.
class AssistantActionRegistry {
  AssistantActionRegistry(List<AssistantActionHandler> handlers)
    : _handlers = List.unmodifiable(handlers),
      _byName = {for (final h in handlers) h.type.name: h} {
    if (_byName.length != handlers.length) {
      final seen = <AssistantActionType>{};
      for (final h in handlers) {
        if (!seen.add(h.type)) {
          throw ArgumentError('Trùng lớp xử lý cho loại ${h.type.name}.');
        }
      }
    }
  }

  /// Mười loại đề xuất theo thứ tự gửi sang AI.
  static final AssistantActionRegistry standard = AssistantActionRegistry(
    const [
      AddToMealPlanAction(),
      UpdateMealPlanAction(),
      DeleteMealPlanAction(),
      CreateShoppingTaskAction(),
      CreateFamilyTaskAction(),
      UpdateTaskAction(),
      DeleteTaskAction(),
      CreateRecipeAction(),
      UpdateRecipeAction(),
      DeleteRecipeAction(),
    ],
  );

  final List<AssistantActionHandler> _handlers;
  final Map<String, AssistantActionHandler> _byName;

  List<AssistantActionHandler> get handlers => _handlers;

  /// Tên các loại theo thứ tự đăng ký.
  List<String> get typeNames => [for (final h in _handlers) h.type.name];

  /// Lớp xử lý của loại tên [typeName]. Tên lạ hoặc không phải chữ trả `null`.
  AssistantActionHandler? handlerFor(Object? typeName) =>
      typeName is String ? _byName[typeName] : null;
}
