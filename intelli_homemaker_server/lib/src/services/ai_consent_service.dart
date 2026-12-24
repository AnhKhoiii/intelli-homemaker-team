import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

/// Sự đồng ý cho trợ lý AI đọc tủ lạnh ([AiConsent]), mỗi tài khoản một dòng.
class AiConsentService {
  /// Phiên bản nội dung thẻ đồng ý. Tăng lên khi dữ liệu gửi đi thay đổi,
  /// mọi người sẽ phải đồng ý lại.
  static const int currentConsentVersion = 4;

  /// `true` khi [appUserId] đã đồng ý đúng phiên bản và chưa rút lại.
  ///
  /// Đặt [lockForUpdate] là `true` bên trong transaction ghi để khóa hàng
  /// `ai_consent` với `FOR UPDATE`, tuần tự hóa với [revoke].
  Future<bool> isActive(
    Session session,
    int appUserId, {
    Transaction? transaction,
    bool lockForUpdate = false,
  }) async {
    if (lockForUpdate) {
      await session.db.unsafeQuery(
        'SELECT 1 FROM "ai_consent" WHERE "appUserId" = @appUserId FOR UPDATE',
        transaction: transaction,
        parameters: QueryParameters.named({'appUserId': appUserId}),
      );
    }
    final consent = await AiConsent.db.findFirstRow(
      session,
      where: (t) => t.appUserId.equals(appUserId),
      transaction: transaction,
    );
    return consent != null &&
        consent.revokedAt == null &&
        consent.version >= currentConsentVersion;
  }

  /// Ghi nhận đồng ý. Dùng một câu upsert để hai lời gọi cùng lúc vẫn ra
  /// đúng một dòng.
  Future<void> give(Session session, int appUserId) async {
    await session.db.unsafeExecute(
      'INSERT INTO "ai_consent" ("appUserId", "version", "consentedAt") '
      'VALUES (@appUserId, @version, @consentedAt) '
      'ON CONFLICT ("appUserId") DO UPDATE SET '
      '"version" = EXCLUDED."version", '
      '"consentedAt" = EXCLUDED."consentedAt", '
      '"revokedAt" = NULL',
      parameters: QueryParameters.named({
        'appUserId': appUserId,
        'version': currentConsentVersion,
        'consentedAt': DateTime.now().toUtc(),
      }),
    );
  }

  /// Rút lại đồng ý. Không có dòng nào thì không làm gì.
  Future<void> revoke(
    Session session,
    int appUserId, {
    Transaction? transaction,
  }) async {
    await AiConsent.db.updateWhere(
      session,
      columnValues: (t) => [t.revokedAt(DateTime.now().toUtc())],
      where: (t) => t.appUserId.equals(appUserId),
      transaction: transaction,
    );
  }
}
