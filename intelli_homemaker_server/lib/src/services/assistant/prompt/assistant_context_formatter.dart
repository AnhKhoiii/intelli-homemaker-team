import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/vietnam_date_helper.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_limits.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/assistant_context.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';

/// Viết dữ liệu ngữ cảnh thành chữ cho lời nhắc. Hàm thuần, không chứa tên
/// người, email, tên gia đình hay UUID.
abstract final class AssistantContextFormatter {
  /// Định dạng danh sách lịch bữa ăn (`M1..Mn`).
  static String mealPlans(
    List<IndexedMealPlan> plans, {
    String emptyText = '(Chưa có lịch bữa ăn nào trong 7 ngày tới)',
  }) {
    if (plans.isEmpty) return emptyText;
    final lines = <String>[];
    for (final item in plans) {
      final entry = item.entry;
      final datePart = entry.scheduledAt == null
          ? 'chưa rõ ngày'
          : () {
              final d = VietnamDateHelper.date(entry.scheduledAt!);
              return '${isoDay(d)} (${formatDate(d)})';
            }();
      final mealLabel = _slotLabel(entry.description);
      final dishNames = [
        for (final m in entry.meals ?? const <MealRecipe>[])
          if (MealSuggestionService.flattenName(m.name).isNotEmpty)
            MealSuggestionService.flattenName(m.name),
      ];
      final dishesText = dishNames.isEmpty
          ? '(chưa ghi món)'
          : dishNames.join(', ');
      lines.add('${item.ref}. $datePart - $mealLabel: $dishesText');
    }
    return lines.join('\n');
  }

  /// Tên bữa ăn: giá trị lạ giữ chữ gốc đã làm phẳng tối đa 60 ký tự.
  static String _slotLabel(String? description) {
    final raw = description?.trim() ?? '';
    if (raw.isEmpty) return 'bữa ăn';
    return mealSlotLabel(raw) ?? flattenText(raw, maxLength: 60);
  }

  /// Định dạng danh sách công việc (`T1..Tn`).
  static String tasks(
    List<IndexedFamilyTask> tasks, {
    String emptyText = '(Không có công việc nào đang mở)',
  }) {
    if (tasks.isEmpty) return emptyText;
    final lines = <String>[];
    for (final item in tasks) {
      final task = item.task;
      final status = item.isCompleted ? 'đã xong' : 'đang mở';
      final title = MealSuggestionService.flattenName(task.name ?? '');
      final safeTitle = title.isEmpty ? 'Công việc' : title;
      final parts = <String>['${item.ref}. [$status] $safeTitle'];
      if (task.dueDate != null) {
        final due = VietnamDateHelper.date(task.dueDate!);
        parts.add('(hạn ${isoDay(due)})');
      }
      if (item.cleanDescription.isNotEmpty) {
        parts.add('— ${item.cleanDescription}');
      }
      if (task.items.isNotEmpty) {
        final itemNames = [
          for (final fi in task.items)
            if (fi.foodItem != null &&
                MealSuggestionService.flattenName(
                  fi.foodItem!.name,
                ).isNotEmpty)
              _taskFoodItem(fi),
        ];
        if (itemNames.isNotEmpty) {
          parts.add('[đồ: ${itemNames.join(', ')}]');
        }
      }
      lines.add(parts.join(' '));
    }
    return lines.join('\n');
  }

  static String _taskFoodItem(FoodItemInstance fi) {
    final name = MealSuggestionService.flattenName(fi.foodItem!.name);
    if (fi.quantity <= 0) return name;
    final qty = formatQuantity(fi.quantity);
    final unit = fi.measuringUnit?.name;
    if (unit == null || unit.trim().isEmpty) return '$name ($qty)';
    return '$name ($qty ${MealSuggestionService.flattenName(unit)})';
  }

  /// Định dạng thống kê tủ lạnh theo tháng.
  static String monthlyStats(List<FridgeFoodMonthlyStat> stats) {
    if (stats.isEmpty) return '(Chưa có biến động tủ lạnh trong tháng này)';
    return [
      for (final s in stats)
        '• ${MealSuggestionService.flattenName(s.foodItem.name)} '
            '(${MealSuggestionService.flattenName(s.unitName)}): '
            'đầu kỳ ${formatQuantity(s.openingQuantity)}, '
            'thêm ${formatQuantity(s.totalAdded)}, '
            'dùng ${formatQuantity(s.totalConsumed)}, '
            'cuối kỳ ${formatQuantity(s.closingQuantity)}',
    ].join('\n');
  }

  /// Một phần dữ liệu bổ sung, dòng đầu là tiêu đề của phần.
  static String extraSection(ExtraContextSection section) => switch (section) {
    MealPlanRangeSection() =>
      'Lịch bữa ăn từ ${section.fromDate} đến ${section.toDate}:\n'
          '${mealPlans(section.plans, emptyText: '(Không có lịch bữa ăn nào trong khoảng này)')}',
    TaskListSection() =>
      'Danh sách công việc'
          '${section.includeCompleted ? ' (gồm cả đã xong)' : ' (đang mở)'}:\n'
          '${tasks(section.tasks, emptyText: '(Không có công việc nào)')}',
    MonthlyStatsSection() =>
      'Thống kê tủ lạnh tháng '
          '${section.month.toString().padLeft(2, '0')}/${section.year}:\n'
          '${monthlyStats(section.stats)}',
  };

  /// Tên các đơn vị dùng được, tối đa [AssistantLimits.maxUnitNames].
  static String unitNames(List<MeasuringUnit> units) => units
      .take(AssistantLimits.maxUnitNames)
      .map((u) => MealSuggestionService.flattenName(u.name))
      .join(', ');

  /// Một dòng tủ lạnh có mã [ref], kèm số lượng và hạn so với [today].
  static String fridgeItem(String ref, FridgeItem item, DateTime today) {
    final line = StringBuffer(
      '$ref. ${MealSuggestionService.flattenName(item.foodItem?.name ?? '')}',
    );

    final quantity = item.quantity;
    if (quantity != null) {
      line.write(': ${formatQuantity(quantity)}');
      final unit = item.measuringUnit?.name;
      if (unit != null) {
        line.write(' ${MealSuggestionService.flattenName(unit)}');
      }
    }

    final expiry = item.expiry;
    if (expiry == null) {
      line.write(' (không ghi hạn)');
    } else {
      final date = MealSuggestionService.vietnamDate(expiry);
      final days = date.difference(today).inDays;
      final remaining = switch (days) {
        0 => 'hết hạn hôm nay',
        > 0 => 'còn $days ngày',
        _ => 'đã quá hạn ${-days} ngày',
      };
      line.write(', hạn ${formatDate(date)} ($remaining)');
    }
    return line.toString();
  }

  /// Một dòng công thức ứng viên, kèm nhãn `[có quyền sửa/xóa]` khi sửa được.
  static String candidate(SuggestionCandidate candidate) {
    final recipe = candidate.recipe;
    final mealType = mealSlotLabel(recipe.mealType);
    final minutes = recipe.prepTimeMinutes;
    final details = [?mealType, if (minutes != null) '$minutes phút'];
    final suffix = details.isEmpty ? '' : ' (${details.join(', ')})';
    final editableTag = candidate.isEditable ? ' [có quyền sửa/xóa]' : '';
    final ingredients = candidate.ingredientLabels
        .map((i) => '${i.name} [${i.state.label}]')
        .join(', ');
    return '${candidate.ref}. '
        '${MealSuggestionService.flattenName(recipe.name)}$suffix: '
        '$ingredients$editableTag';
  }
}
