import 'dart:math';

import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';
import 'package:serverpod/serverpod.dart';

/// Một lượt đã giữ chỗ trước khi gọi AI.
class QuotaReservation {
  const QuotaReservation({
    required this.appUserId,
    required this.usageDate,
    required this.count,
    required this.limit,
  });

  final int appUserId;
  final String usageDate;
  final int count;
  final int limit;

  int get remaining => max(0, limit - count);

  AssistantQuota get quota =>
      AssistantQuota(dailyLimit: limit, remaining: remaining);
}

/// Giới hạn lượt hỏi trợ lý theo người, theo ngày giờ Việt Nam.
class AssistantQuotaService {
  /// [limitReader] thay cách đọc giới hạn từ cấu hình (test truyền hằng số).
  AssistantQuotaService({this._limitReader});

  final int Function(Session session)? _limitReader;
  int? _cachedLimit;

  static const int defaultDailyLimit = 20;
  static const String limitKey = 'assistantDailyLimit';
  static const String pausedMessage =
      'Trợ lý đang tạm dừng nhận câu hỏi. Bạn quay lại sau nhé.';

  static String exceededMessage(int limit) => limit <= 0
      ? pausedMessage
      : 'Bạn đã dùng hết $limit lượt hỏi hôm nay. Lượt mới có từ 0 giờ.';

  /// Giới hạn từ cấu hình. Thiếu thì dùng mặc định, sai thì trả `null`.
  static int? parseLimit(String? raw) {
    if (raw == null) return defaultDailyLimit;
    final value = int.tryParse(raw.trim());
    return value == null || value < 0 ? null : value;
  }

  /// Giới hạn lượt hiện hành. Không có `limitReader` thì đọc cấu hình một lần
  /// rồi nhớ trong đối tượng này.
  int limit(Session session) {
    final reader = _limitReader;
    if (reader != null) return reader(session);
    final cached = _cachedLimit;
    if (cached != null) return cached;
    final parsed = parseLimit(session.passwords[limitKey]);
    if (parsed == null) _warnInvalidLimit(session.serverpod);
    return _cachedLimit = parsed ?? defaultDailyLimit;
  }

  /// Ghi qua session nội bộ vì endpoint trợ lý tắt log session.
  static void _warnInvalidLimit(Serverpod serverpod) {
    Future<void> write() async {
      final logSession = await serverpod.createSession();
      try {
        logSession.log(
          'assistant.quota cấu hình $limitKey không hợp lệ',
          level: LogLevel.warning,
        );
      } finally {
        await logSession.close();
      }
    }

    // Ghi log hỏng không được làm hỏng câu hỏi.
    write().ignore();
  }

  static String dayKey(DateTime now) {
    final day = MealSuggestionService.vietnamDate(now);
    String pad(int value, int width) => '$value'.padLeft(width, '0');
    return '${pad(day.year, 4)}-${pad(day.month, 2)}-${pad(day.day, 2)}';
  }

  Future<AssistantQuota> current(
    Session session,
    int appUserId, {
    required int limit,
    DateTime? now,
  }) async {
    if (limit <= 0) return AssistantQuota(dailyLimit: 0, remaining: 0);
    final usageDate = dayKey(now ?? DateTime.now());
    final row = await AssistantDailyUsage.db.findFirstRow(
      session,
      where: (t) =>
          t.appUserId.equals(appUserId) & t.usageDate.equals(usageDate),
    );
    return AssistantQuota(
      dailyLimit: limit,
      remaining: max(0, limit - (row?.usedCount ?? 0)),
    );
  }

  /// Giữ chỗ một lượt bằng một câu SQL, nên gọi song song cũng không vượt
  /// [limit]. `null` khi đã hết lượt.
  Future<QuotaReservation?> reserve(
    Session session,
    int appUserId, {
    required int limit,
    DateTime? now,
  }) async {
    if (limit <= 0) return null;
    final usageDate = dayKey(now ?? DateTime.now());
    final rows = await session.db.unsafeQuery(
      'INSERT INTO "assistant_daily_usage" ("appUserId", "usageDate", "count") '
      'VALUES (@appUserId, @usageDate, 1) '
      'ON CONFLICT ("appUserId", "usageDate") DO UPDATE '
      'SET "count" = "assistant_daily_usage"."count" + 1 '
      'WHERE "assistant_daily_usage"."count" < @limit::bigint '
      'RETURNING "count"',
      parameters: QueryParameters.named({
        'appUserId': appUserId,
        'usageDate': usageDate,
        'limit': limit,
      }),
    );
    if (rows.isEmpty) return null;
    return QuotaReservation(
      appUserId: appUserId,
      usageDate: usageDate,
      count: rows.first.toColumnMap()['count'] as int,
      limit: limit,
    );
  }

  /// Trả lại lượt đã giữ, đúng ngày lúc giữ chỗ.
  Future<void> release(Session session, QuotaReservation reservation) async {
    await session.db.unsafeExecute(
      'UPDATE "assistant_daily_usage" SET "count" = "count" - 1 '
      'WHERE "appUserId" = @appUserId AND "usageDate" = @usageDate '
      'AND "count" > 0',
      parameters: QueryParameters.named({
        'appUserId': reservation.appUserId,
        'usageDate': reservation.usageDate,
      }),
    );
  }
}
