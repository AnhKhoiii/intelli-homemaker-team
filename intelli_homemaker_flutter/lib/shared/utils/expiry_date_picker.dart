import 'package:flutter/material.dart';

import 'vietnam_date.dart';

/// Lịch chọn hạn dùng. Nhận và trả về ngày lịch (`DateTime.utc(y, m, d)`).
///
/// Giới hạn từ [today] trừ 365 ngày tới [today] cộng 3 năm, nới ra để luôn
/// chứa ngày [selected] đang có.
Future<DateTime?> pickExpiryDate(
  BuildContext context, {
  required DateTime? selected,
  required DateTime today,
}) async {
  final initial = selected ?? today;
  final earliest = addCalendarDays(today, -365);
  final latest = addCalendarDays(today, 365 * 3);
  // Lịch của Flutter làm việc với ngày theo giờ máy.
  DateTime local(DateTime date) => DateTime(date.year, date.month, date.day);

  final picked = await showDatePicker(
    context: context,
    initialDate: local(initial),
    firstDate: local(initial.isBefore(earliest) ? initial : earliest),
    lastDate: local(initial.isAfter(latest) ? initial : latest),
    currentDate: local(today),
  );
  return picked == null
      ? null
      : DateTime.utc(picked.year, picked.month, picked.day);
}
