import 'package:intelli_homemaker_server/src/helpers/vietnam_date_helper.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';

/// Loại dữ liệu bổ sung AI có thể yêu cầu đọc thêm ở lượt 1.
enum ContextFetchKind { fullFridge, mealPlanRange, allTasks, monthlyStats }

/// Giới hạn của yêu cầu `fetchContext`.
abstract final class ContextFetchLimits {
  static const int maxFetchRequests = 2;
  static const int maxMealPlanRangeDays = 60;
  static const int maxMonthlyStatsMonthsBack = 24;
}

/// Một yêu cầu đọc thêm ngữ cảnh đã được chuẩn hóa từ JSON của AI.
class ContextFetchRequest {
  const ContextFetchRequest({
    required this.kind,
    this.fromDate,
    this.toDate,
    this.includeCompleted,
    this.year,
    this.month,
  });

  final ContextFetchKind kind;
  final String? fromDate;
  final String? toDate;
  final bool? includeCompleted;
  final int? year;
  final int? month;
}

/// Giải mã và làm sạch danh sách yêu cầu `fetchContext` từ JSON của AI.
List<ContextFetchRequest> parseFetchRequests(
  Object? raw, {
  required DateTime now,
}) {
  if (raw is! List) return const [];
  final candidates = <ContextFetchRequest>[];
  for (final entry in raw) {
    if (entry is! Map) continue;
    final kind = switch (entry['kind']) {
      'fullFridge' => ContextFetchKind.fullFridge,
      'mealPlanRange' => ContextFetchKind.mealPlanRange,
      'allTasks' => ContextFetchKind.allTasks,
      'monthlyStats' => ContextFetchKind.monthlyStats,
      _ => null,
    };
    if (kind == null) continue;
    final sanitized = _sanitizeRequest(
      ContextFetchRequest(
        kind: kind,
        fromDate: entry['fromDate'] is String
            ? entry['fromDate'] as String
            : null,
        toDate: entry['toDate'] is String ? entry['toDate'] as String : null,
        includeCompleted: entry['includeCompleted'] is bool
            ? entry['includeCompleted'] as bool
            : null,
        year: entry['year'] is int ? entry['year'] as int : null,
        month: entry['month'] is int ? entry['month'] as int : null,
      ),
      now: now,
    );
    if (sanitized == null) continue;
    candidates.add(sanitized);
    if (candidates.length == ContextFetchLimits.maxFetchRequests) break;
  }
  return candidates;
}

List<ContextFetchRequest> sanitizeFetchRequests(
  List<ContextFetchRequest> raw, {
  required DateTime now,
}) {
  final result = <ContextFetchRequest>[];
  for (final req in raw) {
    final clean = _sanitizeRequest(req, now: now);
    if (clean == null) continue;
    result.add(clean);
    if (result.length == ContextFetchLimits.maxFetchRequests) break;
  }
  return result;
}

ContextFetchRequest? _sanitizeRequest(
  ContextFetchRequest req, {
  required DateTime now,
}) {
  switch (req.kind) {
    case ContextFetchKind.fullFridge:
      return const ContextFetchRequest(kind: ContextFetchKind.fullFridge);

    case ContextFetchKind.mealPlanRange:
      final from = parseIsoDate(req.fromDate);
      if (from == null) return null;
      final DateTime to;
      if (req.toDate == null) {
        to = from;
      } else {
        final parsedTo = parseIsoDate(req.toDate);
        if (parsedTo == null || parsedTo.isBefore(from)) return null;
        to =
            parsedTo.difference(from).inDays >
                ContextFetchLimits.maxMealPlanRangeDays
            ? from.add(
                const Duration(days: ContextFetchLimits.maxMealPlanRangeDays),
              )
            : parsedTo;
      }
      return ContextFetchRequest(
        kind: ContextFetchKind.mealPlanRange,
        fromDate: isoDay(from),
        toDate: isoDay(to),
      );

    case ContextFetchKind.allTasks:
      return ContextFetchRequest(
        kind: ContextFetchKind.allTasks,
        includeCompleted: req.includeCompleted ?? false,
      );

    case ContextFetchKind.monthlyStats:
      final year = req.year;
      final month = req.month;
      if (year == null || month == null || month < 1 || month > 12) {
        return null;
      }
      final vnNow = VietnamDateHelper.date(now);
      final diffMonths = (vnNow.year * 12 + vnNow.month) - (year * 12 + month);
      if (diffMonths < 0 ||
          diffMonths > ContextFetchLimits.maxMonthlyStatsMonthsBack) {
        return null;
      }
      return ContextFetchRequest(
        kind: ContextFetchKind.monthlyStats,
        year: year,
        month: month,
      );
  }
}
