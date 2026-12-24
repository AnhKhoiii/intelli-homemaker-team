import 'package:intelli_homemaker_server/src/services/assistant/assistant_limits.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';

/// Hàm thuần xử lý chữ và ngày cho trợ lý: cắt chữ, làm sạch chữ, gỡ thẻ,
/// đọc và viết ngày, tên bữa ăn. Không đọc database, không biết về AI.

/// Thẻ điều khiển `[PERSONAL]`, `[DONE]` trong mô tả công việc.
final RegExp controlTagPattern = RegExp(
  r'\[(personal|done)\]',
  caseSensitive: false,
);

final RegExp _isoDatePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// Cắt theo ký tự (runes), kết quả kèm "…" không vượt quá [max].
String cut(String text, int max) => text.runes.length <= max
    ? text
    : '${String.fromCharCodes(text.runes.take(max - 1))}…';

/// Gộp khoảng trắng và dấu `•` thành một dấu cách rồi cắt còn [maxLength].
String flattenText(String text, {required int maxLength}) {
  final flat = text.replaceAll(RegExp(r'[\s•]+'), ' ').trim();
  if (flat.runes.length <= maxLength) return flat;
  return '${String.fromCharCodes(flat.runes.take(maxLength - 1)).trimRight()}…';
}

String? cleanSingleLineText(Object? raw, int maxLength) {
  if (raw is! String) return null;
  final cleaned = raw.replaceAll(RegExp(r'[\s•]+'), ' ').trim();
  if (cleaned.isEmpty) return null;
  return cut(cleaned, maxLength);
}

String? cleanMultiWordText(Object? raw, int maxLength) {
  if (raw is! String) return null;
  final cleaned = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (cleaned.isEmpty) return null;
  return cut(cleaned, maxLength);
}

/// Làm sạch tiêu đề hoặc mô tả công việc: gỡ thẻ điều khiển, gộp khoảng trắng.
String? cleanTaskText(
  Object? raw, {
  required int maxLength,
  bool flattenBullets = true,
}) {
  if (raw is! String) return null;
  final pattern = flattenBullets ? RegExp(r'[\s•]+') : RegExp(r'\s+');
  final cleaned = raw
      .replaceAll(controlTagPattern, '')
      .replaceAll(pattern, ' ')
      .trim();
  if (cleaned.isEmpty) return null;
  return cut(cleaned, maxLength);
}

/// Danh sách tên đã làm phẳng, bỏ tên rỗng, tối đa
/// [AssistantLimits.maxIngredientNames].
List<String> cleanNames(Object? value) {
  if (value is! List) return [];
  return value
      .whereType<String>()
      .map(MealSuggestionService.flattenName)
      .where((name) => name.isNotEmpty)
      .take(AssistantLimits.maxIngredientNames)
      .toList();
}

/// Tên bữa ăn tiếng Việt, hoặc `null` khi giá trị lạ hay trống.
String? mealSlotLabel(String? value) => switch (value?.trim().toLowerCase()) {
  'breakfast' => 'bữa sáng',
  'lunch' => 'bữa trưa',
  'dinner' => 'bữa tối',
  'snack' => 'bữa phụ',
  _ => null,
};

/// Đọc ngày `yyyy-MM-dd` có thật thành nửa đêm UTC đại diện ngày lịch.
DateTime? parseIsoDate(String? raw) {
  if (raw == null) return null;
  final match = _isoDatePattern.firstMatch(raw.trim());
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  final date = DateTime.utc(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  return date;
}

/// `yyyy-MM-dd` của một ngày lịch.
String isoDay(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// `dd/MM/yyyy` của một ngày lịch.
String formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/'
    '${date.year}';

/// Định dạng số lượng gọn kiểu Việt Nam (dấu phẩy).
String formatQuantity(double quantity) {
  var text = quantity.toStringAsFixed(2);
  text = text.replaceFirst(RegExp(r'\.?0+$'), '');
  return text.replaceAll('.', ',');
}

/// Ngày `yyyy-MM-dd` có thật, trong khoảng [today] tới
/// [AssistantLimits.maxActionDaysAhead] ngày sau. Ngược lại `null`.
String? parseActionDate(Object? raw, DateTime today) {
  if (raw is! String) return null;
  final date = parseIsoDate(raw);
  if (date == null) return null;
  final diff = date.difference(today).inDays;
  if (diff < 0 || diff > AssistantLimits.maxActionDaysAhead) return null;
  return isoDay(date);
}

/// Như [parseActionDate] nhưng cho phép trống: `null` hoặc chuỗi rỗng là `''`.
String? parseOptionalActionDate(Object? raw, DateTime today) {
  if (raw == null) return '';
  if (raw is String && raw.trim().isEmpty) return '';
  return parseActionDate(raw, today);
}

/// Kiểm tra nhãn `[DONE]` trong mô tả công việc.
bool isTaskCompleted(String? description) =>
    (description ?? '').toUpperCase().contains('[DONE]');

/// Độ dài tối đa của mô tả công việc gửi cho AI.
const int maxTaskDescriptionForPrompt = 150;

/// Gỡ `[PERSONAL]`, `[DONE]` và làm phẳng khoảng trắng/ký tự đầu dòng.
String cleanTaskDescription(String? description) {
  if (description == null || description.trim().isEmpty) return '';
  return flattenText(
    description.replaceAll(controlTagPattern, ''),
    maxLength: maxTaskDescriptionForPrompt,
  );
}
