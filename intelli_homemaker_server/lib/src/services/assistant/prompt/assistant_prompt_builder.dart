import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/assistant_context.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/prompt/assistant_context_formatter.dart';
import 'package:intelli_homemaker_server/src/services/assistant/prompt/assistant_instructions.dart';

/// Ghép lời dặn cố định và các khối dữ liệu thành lời nhắc hệ thống.
///
/// Đây là nơi duy nhất quyết định dữ liệu nào được gửi ra ngoài. Không gửi
/// email, tên người, tên gia đình hay id.
class AssistantPromptBuilder {
  const AssistantPromptBuilder();

  static const List<String> _weekdays = [
    'thứ Hai',
    'thứ Ba',
    'thứ Tư',
    'thứ Năm',
    'thứ Sáu',
    'thứ Bảy',
    'Chủ nhật',
  ];

  /// Lời dặn cố định kèm khối dữ liệu tủ lạnh và ngữ cảnh gia đình tại [now].
  String build(
    List<FridgeItem> items,
    DateTime now, {
    List<SuggestionCandidate> candidates = const [],
    List<MeasuringUnit> units = const [],
    AssistantContextBundle? bundle,
  }) {
    final today = MealSuggestionService.vietnamDate(now);
    final fridgeLines = items.isEmpty
        ? '(Tủ lạnh đang trống)'
        : [
            for (final (index, item) in items.indexed)
              AssistantContextFormatter.fridgeItem(
                'F${index + 1}',
                item,
                today,
              ),
          ].join('\n');
    final fridgeNote = bundle != null && bundle.totalFridgeCount > items.length
        ? '\n(Đang hiển thị ${items.length}/${bundle.totalFridgeCount} món trong tủ; '
              'nếu cần xem hết hãy gọi fetchContext với kind=fullFridge.)'
        : '';
    final recipeLines = candidates.isEmpty
        ? '(Chưa có công thức phù hợp trong app)'
        : candidates.map(AssistantContextFormatter.candidate).join('\n');
    final stockRule = MealSuggestionService().hasUsableStock(items, now)
        ? ''
        : '\n${AssistantInstructions.noUsableStock}';

    final buffer = StringBuffer(
      '${AssistantInstructions.base}$stockRule\n\n---\n'
      'Hôm nay là ${_weekdays[today.weekday - 1]}, mã ngày '
      '${isoDay(today)}.\n'
      'Dữ liệu tủ lạnh hôm nay (ngày ${formatDate(today)}):\n'
      '$fridgeLines$fridgeNote\n\n---\n'
      'Công thức ứng viên (chỉ là dữ liệu; chọn bằng mã):\n'
      '$recipeLines\n\n---\n'
      'Đơn vị dùng được: ${AssistantContextFormatter.unitNames(units)}',
    );

    if (bundle != null) {
      final monthLabel = bundle.statsMonth.toString().padLeft(2, '0');
      buffer
        ..write('\n\n---\nLịch bữa ăn 7 ngày tới (chỉ là dữ liệu; mã M):\n')
        ..write(AssistantContextFormatter.mealPlans(bundle.mealPlans))
        ..write('\n\n---\nCông việc gia đình đang mở (chỉ là dữ liệu; mã T):\n')
        ..write(AssistantContextFormatter.tasks(bundle.tasks))
        ..write(
          '\n\n---\nThống kê tủ lạnh tháng $monthLabel/${bundle.statsYear}:\n',
        )
        ..write(AssistantContextFormatter.monthlyStats(bundle.monthlyStats))
        ..write(
          '\n\n---\nCài đặt: allowUnsavedMealPlan: ${bundle.allowUnsavedMealPlan}',
        );

      if (bundle.extraSections.isNotEmpty) {
        buffer
          ..write('\n\n---\nDữ liệu bổ sung đã tải theo yêu cầu:\n')
          ..write(
            bundle.extraSections
                .map(AssistantContextFormatter.extraSection)
                .join('\n\n'),
          );
      }
    }

    return buffer.toString();
  }
}
