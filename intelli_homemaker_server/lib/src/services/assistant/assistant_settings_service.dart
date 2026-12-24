import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

/// Quản lý cài đặt trợ lý AI theo từng tài khoản ([AssistantSettings]).
class AssistantSettingsService {
  /// Đọc cài đặt hiện tại của [appUserId], mặc định `allowUnsavedMealPlan` là `false`.
  Future<AssistantSettingsView> getForUser(
    Session session,
    int appUserId,
  ) async {
    final row = await AssistantSettings.db.findFirstRow(
      session,
      where: (t) => t.appUserId.equals(appUserId),
    );
    return AssistantSettingsView(
      allowUnsavedMealPlan: row?.allowUnsavedMealPlan ?? false,
    );
  }

  /// Lưu cài đặt cho [appUserId] bằng upsert theo `appUserId`.
  Future<AssistantSettingsView> updateForUser(
    Session session,
    int appUserId, {
    required bool allowUnsavedMealPlan,
  }) async {
    await session.db.unsafeExecute(
      'INSERT INTO "assistant_settings" ("appUserId", "allowUnsavedMealPlan", "updatedAt") '
      'VALUES (@appUserId, @allowUnsavedMealPlan, @updatedAt) '
      'ON CONFLICT ("appUserId") DO UPDATE SET '
      '"allowUnsavedMealPlan" = EXCLUDED."allowUnsavedMealPlan", '
      '"updatedAt" = EXCLUDED."updatedAt"',
      parameters: QueryParameters.named({
        'appUserId': appUserId,
        'allowUnsavedMealPlan': allowUnsavedMealPlan,
        'updatedAt': DateTime.now().toUtc(),
      }),
    );
    return AssistantSettingsView(
      allowUnsavedMealPlan: allowUnsavedMealPlan,
    );
  }
}
