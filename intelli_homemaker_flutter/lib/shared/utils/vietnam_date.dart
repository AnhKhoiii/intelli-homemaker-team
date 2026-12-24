/// Hạn dùng là ngày lịch theo giờ Việt Nam (UTC+7), spec 0005.
///
/// Trong app, một "ngày lịch" là `DateTime.utc(y, m, d)`. Các hàm ở đây không
/// phụ thuộc múi giờ của máy.
library;

const Duration _vietnamOffset = Duration(hours: 7);

/// Ngày lịch Việt Nam chứa thời điểm [instant].
DateTime vietnamCalendarDate(DateTime instant) =>
    _dateOnly(instant.toUtc().add(_vietnamOffset));

/// Thời điểm 00:00 giờ Việt Nam của ngày lịch [calendarDate].
DateTime vietnamStartOfDay(DateTime calendarDate) =>
    _dateOnly(calendarDate).subtract(_vietnamOffset);

/// Hôm nay theo giờ Việt Nam.
DateTime vietnamToday({DateTime? now}) =>
    vietnamCalendarDate(now ?? DateTime.now());

DateTime addCalendarDays(DateTime calendarDate, int days) => DateTime.utc(
  calendarDate.year,
  calendarDate.month,
  calendarDate.day + days,
);

/// Số ngày lịch từ [from] tới [to], chỉ đọc năm, tháng, ngày.
int daysBetween(DateTime from, DateTime to) =>
    _dateOnly(to).difference(_dateOnly(from)).inDays;

/// `dd/MM/yyyy`.
String formatVietnamDate(DateTime calendarDate) =>
    '${calendarDate.day.toString().padLeft(2, '0')}/'
    '${calendarDate.month.toString().padLeft(2, '0')}/${calendarDate.year}';

bool isVietnamOffset(Duration offset) => offset == _vietnamOffset;

DateTime _dateOnly(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);
