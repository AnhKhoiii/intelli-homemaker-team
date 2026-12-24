import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_handler.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_limits.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';

/// Tạo việc đi chợ mua đồ còn thiếu.
class CreateShoppingTaskAction implements AssistantActionHandler {
  const CreateShoppingTaskAction();

  @override
  AssistantActionType get type => AssistantActionType.createShoppingTask;

  @override
  ParsedAction? parse(
    Map<Object?, Object?> entry,
    ActionParseContext context,
  ) {
    final date = parseActionDate(entry['date'], context.today);
    if (date == null) return null;

    final MealSuggestion meal;
    final ref = entry['ref'];
    if (ref == null) {
      final name = readDishName(entry['name']);
      final missing = cleanNames(entry['missing']);
      if (name.isEmpty || missing.isEmpty) return null;
      meal = placeholderMeal(name, missing: missing);
    } else {
      final candidate = context.candidatesByRef[ref];
      if (candidate == null || candidate.missing.isEmpty) return null;
      meal = mealFromCandidate(candidate);
    }

    return ParsedAction(AssistantAction(type: type, meal: meal, date: date));
  }
}

/// Tạo công việc chung của gia đình.
class CreateFamilyTaskAction implements AssistantActionHandler {
  const CreateFamilyTaskAction();

  @override
  AssistantActionType get type => AssistantActionType.createFamilyTask;

  @override
  ParsedAction? parse(
    Map<Object?, Object?> entry,
    ActionParseContext context,
  ) {
    final title =
        cleanTaskText(
          entry['title'],
          maxLength: AssistantLimits.maxTaskTitleLength,
        ) ??
        cleanTaskText(
          entry['name'],
          maxLength: AssistantLimits.maxTaskTitleLength,
        );
    if (title == null) return null;

    final date = parseOptionalActionDate(entry['date'], context.today);
    if (date == null) return null;

    final description = cleanTaskText(
      entry['description'],
      maxLength: AssistantLimits.maxTaskDescriptionLength,
      flattenBullets: false,
    );

    return ParsedAction(
      AssistantAction(
        type: type,
        meal: placeholderMeal(title),
        date: date,
        title: title,
        description: description,
      ),
    );
  }
}

/// Sửa một công việc (mã `T`).
///
/// Chỉ giữ đề xuất có thay đổi thật: tên, mô tả, ngày hoặc trạng thái khác
/// với đang lưu. `missing` không tính, vì app không ghi trường này khi sửa.
class UpdateTaskAction implements AssistantActionHandler {
  const UpdateTaskAction();

  @override
  AssistantActionType get type => AssistantActionType.updateTask;

  @override
  ParsedAction? parse(
    Map<Object?, Object?> entry,
    ActionParseContext context,
  ) {
    final target = resolveTargetRef(entry);
    if (target == null) return null;
    final indexed = context.tasksByRef[target.ref];
    final targetId = indexed?.task.id;
    if (indexed == null || targetId == null) return null;
    final task = indexed.task;

    final date = _newDate(entry['date'], task, context.today);
    final targetLabel = task.name ?? '';
    final rawTitle = cleanTaskText(
      entry['title'],
      maxLength: AssistantLimits.maxTaskTitleLength,
    );
    final title = rawTitle == targetLabel.trim() ? null : rawTitle;
    final rawDescription = cleanTaskText(
      entry['description'],
      maxLength: AssistantLimits.maxTaskDescriptionLength,
      flattenBullets: false,
    );
    final description =
        rawDescription != null &&
            _sameText(rawDescription, indexed.cleanDescription)
        ? null
        : rawDescription;
    final missing = cleanNames(entry['missing']);
    final rawCompleted = entry['isCompleted'] is bool
        ? entry['isCompleted'] as bool
        : null;
    final isCompleted = rawCompleted == indexed.isCompleted
        ? null
        : rawCompleted;

    if (title == null &&
        description == null &&
        date.isEmpty &&
        isCompleted == null) {
      return null;
    }

    return ParsedAction(
      AssistantAction(
        type: type,
        meal: placeholderMeal(title ?? targetLabel, missing: missing),
        date: date,
        targetId: targetId,
        targetLabel: targetLabel,
        title: title,
        description: description,
        isCompleted: isCompleted,
      ),
    );
  }

  /// Ngày mới cho công việc, hoặc `''` khi không đổi hạn: AI không ghi, ghi
  /// đúng hạn đang lưu (theo ngày Việt Nam), hoặc ghi ngày không hợp lệ.
  static String _newDate(Object? raw, FamilyTask task, DateTime today) {
    final date = parseActionDate(raw, today);
    if (date == null) return '';
    final due = task.dueDate;
    if (due != null && isoDay(MealSuggestionService.vietnamDate(due)) == date) {
      return '';
    }
    return date;
  }

  static bool _sameText(String a, String b) =>
      flattenText(a, maxLength: 100000) == flattenText(b, maxLength: 100000);
}

/// Xóa một công việc (mã `T`). Xóa không cần ngày, nên không đọc `date`:
/// công việc quá hạn vẫn hiện thẻ bất kể AI ghi ngày gì.
class DeleteTaskAction implements AssistantActionHandler {
  const DeleteTaskAction();

  @override
  AssistantActionType get type => AssistantActionType.deleteTask;

  @override
  ParsedAction? parse(
    Map<Object?, Object?> entry,
    ActionParseContext context,
  ) {
    final target = resolveTargetRef(entry);
    if (target == null) return null;
    final indexed = context.tasksByRef[target.ref];
    final targetId = indexed?.task.id;
    if (indexed == null || targetId == null) return null;

    final targetLabel = indexed.task.name ?? '';
    return ParsedAction(
      AssistantAction(
        type: type,
        meal: placeholderMeal(targetLabel),
        date: '',
        targetId: targetId,
        targetLabel: targetLabel,
      ),
    );
  }
}
