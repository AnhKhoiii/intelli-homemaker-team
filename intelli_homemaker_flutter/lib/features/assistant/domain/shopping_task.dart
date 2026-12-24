import '../../tasks/domain/task_assignee.dart';
import '../../tasks/domain/task_draft.dart';
import '../../tasks/domain/task_item.dart';
import 'chat_message.dart';

const int maxShoppingTaskTitleLength = 150;

/// Tiêu đề mặc định cho công việc đi chợ từ một thẻ gợi ý món.
String defaultShoppingTitle(MealSuggestionView suggestion) => truncateTaskText(
  'Đi chợ: ${stripTaskControlTags(suggestion.name)}',
  maxShoppingTaskTitleLength,
);

/// Tên các nguyên liệu còn thiếu nhưng không khớp mục nào trong danh mục.
List<String> unmatchedMissingNames(MealSuggestionView suggestion) {
  if (suggestion.recipeId != null) return const [];
  final matched = {
    for (final item in suggestion.missingItems)
      _normalizeName(stripTaskControlTags(item.name)),
  };
  final seen = <String>{};
  final result = <String>[];
  for (final raw in suggestion.missing) {
    final cleaned = stripTaskControlTags(raw);
    if (cleaned.isEmpty) continue;
    final normalized = _normalizeName(cleaned);
    if (matched.contains(normalized) || !seen.add(normalized)) continue;
    result.add(cleaned);
  }
  return result;
}

/// Định dạng tên nguyên liệu kèm số lượng và đơn vị khi số lượng lớn hơn 0.
String formatMissingItemLabel(MissingItemView item) {
  final name = stripTaskControlTags(item.name);
  if (name.isEmpty) return '';
  if (!item.quantity.isFinite || item.quantity <= 0) return name;
  final qtyText = item.quantity
      .toStringAsFixed(3)
      .replaceFirst(RegExp(r'\.?0+$'), '')
      .replaceAll('.', ',');
  if (qtyText == '0') return name;
  final unit = item.unitName == null
      ? ''
      : stripTaskControlTags(item.unitName!);
  if (unit.isNotEmpty) {
    return '$name ($qtyText $unit)';
  }
  return '$name ($qtyText)';
}

/// Tạo bản nháp công việc gia đình (đi chợ) từ thẻ gợi ý và các nguyên liệu đã chọn.
TaskDraft shoppingTaskFrom(
  MealSuggestionView s, {
  required List<MissingItemView> chosen,
  String? title,
  TaskAssignee? assignee,
  DateTime? dueDate,
}) {
  final cleanedTitle = title == null ? '' : stripTaskControlTags(title);
  final rawTitle = cleanedTitle.isNotEmpty
      ? cleanedTitle
      : defaultShoppingTitle(s);
  final unmatched = unmatchedMissingNames(s);
  final buyList = <String>[
    for (final item in chosen)
      if (formatMissingItemLabel(item) case final label when label.isNotEmpty)
        label,
    ...unmatched,
  ];
  final description = buyList.isEmpty
      ? null
      : truncateTaskText(
          'Cần mua: ${buyList.join(', ')}',
          maxTaskDescriptionLength,
        );

  return TaskDraft(
    title: truncateTaskText(rawTitle, maxShoppingTaskTitleLength),
    scope: TaskScope.family,
    dueDate: dueDate,
    assignee: assignee,
    description: description,
    items: [
      for (final item in chosen)
        TaskDraftItem(
          foodItemId: item.foodItemId,
          name: item.name,
          quantity: item.quantity,
          measuringUnitId: item.unitId,
          unitName: item.unitName,
        ),
    ],
  );
}

String _normalizeName(String value) {
  const vietnameseMap = {
    'a': 'áàảãạăắằẳẵặâấầẩẫậ',
    'e': 'éèẻẽẹêếềểễệ',
    'i': 'íìỉĩị',
    'o': 'óòỏõọôốồổỗộơớờởỡợ',
    'u': 'úùủũụưứừửữự',
    'y': 'ýỳỷỹỵ',
    'd': 'đ',
  };
  var result = value.toLowerCase();
  vietnameseMap.forEach((plain, diacritics) {
    for (var i = 0; i < diacritics.length; i++) {
      result = result.replaceAll(diacritics[i], plain);
    }
  });
  return result.replaceAll(RegExp(r'\s+'), ' ').trim();
}
