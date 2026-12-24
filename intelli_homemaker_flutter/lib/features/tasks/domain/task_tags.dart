const int maxTaskDescriptionLength = 1000;
const String taskDoneTag = '[DONE]';
const String taskPersonalTag = '[PERSONAL]';

final RegExp _taskControlTagPattern = RegExp(
  r'\[(personal|done)\]',
  caseSensitive: false,
);

/// Gỡ các thẻ điều khiển `[PERSONAL]`/`[DONE]` (không phân biệt hoa thường) và gom khoảng trắng.
String stripTaskControlTags(String value) => value
    .replaceAll(_taskControlTagPattern, '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Cắt ngắn chuỗi theo giới hạn ký tự UTF-16 mà không tách đôi cặp surrogate.
String truncateTaskText(String value, int maxLength) {
  final trimmed = value.trim();
  if (trimmed.length <= maxLength) return trimmed;
  var end = maxLength - 1;
  if (end > 0 && (trimmed.codeUnitAt(end - 1) & 0xFC00) == 0xD800) end--;
  return '${trimmed.substring(0, end).trimRight()}…';
}

/// Thêm hoặc gỡ thẻ trạng thái ([taskDoneTag], [taskPersonalTag]) mà không phụ thuộc dấu cách thừa sau khi server trim.
String applyTaskTag(String description, String tag, bool present) {
  final cleaned = description
      .replaceAll(RegExp(RegExp.escape(tag), caseSensitive: false), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (!present) return cleaned;
  return cleaned.isEmpty ? tag : '$tag $cleaned';
}
