/// Lượt hỏi trợ lý trong ngày.
class QuotaStatus {
  const QuotaStatus({required this.dailyLimit, required this.remaining});

  static const String pausedMessage =
      'Trợ lý đang tạm dừng nhận câu hỏi. Bạn quay lại sau nhé.';

  final int dailyLimit;
  final int remaining;

  /// Server đang tạm dừng trợ lý cho mọi người.
  bool get isPaused => dailyLimit <= 0;
  bool get isExhausted => remaining <= 0;

  /// Câu hiện dưới ô nhập.
  String get line {
    if (isPaused) return pausedMessage;
    if (isExhausted) {
      return 'Bạn đã dùng hết $dailyLimit lượt hỏi hôm nay. '
          'Lượt mới có từ 0 giờ.';
    }
    return 'Còn $remaining/$dailyLimit lượt hôm nay';
  }
}
