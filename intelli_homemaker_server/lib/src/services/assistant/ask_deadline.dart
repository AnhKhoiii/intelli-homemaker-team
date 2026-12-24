import 'package:intelli_homemaker_server/src/services/assistant/assistant_limits.dart';

/// Hạn chung cho mọi lượt gọi AI của một câu hỏi, đếm từ lúc tạo.
///
/// Test truyền đồng hồ giả qua [clock].
class AskDeadline {
  AskDeadline({
    this.budget = AssistantLimits.askBudget,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _start = _clock();
  }

  /// Tổng thời gian cho cả câu hỏi.
  final Duration budget;
  final DateTime Function() _clock;
  late final DateTime _start;

  /// Thời gian còn lại, không bao giờ âm.
  Duration get remaining {
    final left = budget - _clock().difference(_start);
    return left.isNegative ? Duration.zero : left;
  }
}
