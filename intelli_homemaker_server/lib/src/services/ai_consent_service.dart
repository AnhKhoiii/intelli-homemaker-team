import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_client_factory.dart';
import 'package:serverpod/serverpod.dart';

/// Sự đồng ý cho trợ lý AI đọc tủ lạnh ([AiConsent]), mỗi tài khoản một dòng.
class AiConsentService {
  /// [recipientReader] đọc nơi nhận dữ liệu hiện cấu hình (test truyền bản giả).
  AiConsentService({AiRecipient? Function(Session session)? recipientReader})
    : _recipientReader = recipientReader ?? AiClientFactory.recipientFor;

  final AiRecipient? Function(Session session) _recipientReader;

  /// Nơi nhận hiện cấu hình, hoặc `null` khi cấu hình sai.
  AiRecipient? currentRecipient(Session session) => _recipientReader(session);

  /// Phiên bản nội dung thẻ đồng ý. Tăng lên khi dữ liệu gửi đi thay đổi,
  /// mọi người sẽ phải đồng ý lại.
  static const int currentConsentVersion = 4;

  /// `true` khi [appUserId] đã đồng ý đúng phiên bản, đúng nơi nhận hiện tại
  /// và chưa rút lại.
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
    final recipient = _recipientReader(session);
    if (recipient == null) return false;
    final consent = await AiConsent.db.findFirstRow(
      session,
      where: (t) => t.appUserId.equals(appUserId),
      transaction: transaction,
    );
    return consent != null &&
        consent.revokedAt == null &&
        consent.version >= currentConsentVersion &&
        consent.recipientId == recipient.id;
  }

  /// Ghi nhận đồng ý. Dùng một câu upsert để hai lời gọi cùng lúc vẫn ra
  /// đúng một dòng.
  ///
  /// [recipientId] là nơi nhận trên thẻ người dùng đã xem. Khác nơi nhận hiện
  /// tại thì ném `recipientChanged` và không ghi gì.
  Future<void> give(
    Session session,
    int appUserId, {
    required String recipientId,
  }) async {
    final recipient = _recipientReader(session);
    if (recipient == null) {
      throw AssistantException(
        code: AssistantErrorCode.aiUnavailable,
        message: 'Trợ lý đang bận hoặc mất kết nối. Bạn thử lại nhé.',
      );
    }
    if (recipient.id != recipientId) {
      throw AssistantException(
        code: AssistantErrorCode.recipientChanged,
        message:
            'Dịch vụ AI vừa thay đổi. Bạn xem lại thông tin trước khi đồng ý nhé.',
      );
    }
    await session.db.unsafeExecute(
      'INSERT INTO "ai_consent" ("appUserId", "version", "consentedAt", '
      '"recipientId") '
      'VALUES (@appUserId, @version, @consentedAt, @recipientId) '
      'ON CONFLICT ("appUserId") DO UPDATE SET '
      '"version" = EXCLUDED."version", '
      '"recipientId" = EXCLUDED."recipientId", '
      '"consentedAt" = EXCLUDED."consentedAt", '
      '"revokedAt" = NULL',
      parameters: QueryParameters.named({
        'appUserId': appUserId,
        'version': currentConsentVersion,
        'consentedAt': DateTime.now().toUtc(),
        'recipientId': recipient.id,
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
