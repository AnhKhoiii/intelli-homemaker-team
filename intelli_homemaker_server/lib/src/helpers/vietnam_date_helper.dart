/// Hạn dùng là ngày lịch theo giờ Việt Nam (UTC+7), lưu là thời điểm UTC của
/// 00:00 giờ Việt Nam ngày đó (spec 0005).
class VietnamDateHelper {
  static const Duration _offset = Duration(hours: 7);

  /// Ngày lịch Việt Nam chứa [instant], trả về dưới dạng nửa đêm UTC.
  static DateTime date(DateTime instant) {
    final local = instant.toUtc().add(_offset);
    return DateTime.utc(local.year, local.month, local.day);
  }

  /// Thời điểm 00:00 giờ Việt Nam của ngày lịch [calendarDate].
  static DateTime startOfDayOf(DateTime calendarDate) => DateTime.utc(
    calendarDate.year,
    calendarDate.month,
    calendarDate.day,
  ).subtract(_offset);

  /// Làm tròn [instant] về 00:00 giờ Việt Nam của ngày chứa nó.
  static DateTime? startOfDay(DateTime? instant) =>
      instant == null ? null : startOfDayOf(date(instant));

  /// Hai hạn dùng có cùng ngày Việt Nam không. Hai giá trị rỗng là giống nhau.
  static bool sameDay(DateTime? a, DateTime? b) =>
      startOfDay(a) == startOfDay(b);
}
