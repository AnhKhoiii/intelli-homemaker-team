/// Chuẩn hóa tham số phân trang do client gửi lên.
class PaginationHelper {
  static const int defaultLimit = 20;
  static const int maxLimit = 100;

  /// Trả về limit trong khoảng `1..maxLimit`; `null` dùng [defaultLimit].
  static int limit(int? value) {
    if (value == null) return defaultLimit;
    if (value < 1) return 1;
    if (value > maxLimit) return maxLimit;
    return value;
  }

  /// Trả về offset không âm; `null` hoặc số âm thành 0.
  static int offset(int? value) {
    if (value == null || value < 0) return 0;
    return value;
  }
}
