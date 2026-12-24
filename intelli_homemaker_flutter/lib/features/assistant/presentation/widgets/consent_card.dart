import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/consent_status.dart';

/// Thẻ xin đồng ý trước khi gửi dữ liệu tủ lạnh cho dịch vụ AI.
class ConsentCard extends StatelessWidget {
  const ConsentCard({
    super.key,
    this.recipient = AssistantRecipient.gemini,
    required this.onAccept,
    required this.onLater,
  });

  /// Nơi nhận dữ liệu do máy chủ cấu hình.
  final AssistantRecipient recipient;
  final VoidCallback onAccept;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: AppIconSize.xl + AppSpacing.md,
                      height: AppIconSize.xl + AppSpacing.md,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const ExcludeSemantics(
                        child: Icon(
                          Icons.chat_bubble_outline,
                          size: AppIconSize.lg + AppSpacing.xs,
                          color: AppColors.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Cho phép trợ lý đọc tủ lạnh?',
                    textAlign: TextAlign.center,
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ConsentSection(
                    icon: Icons.cloud_upload_outlined,
                    title: consentRecipientTitle(recipient),
                    body: '$_dataList ${consentRecipientUsage(recipient)}',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const _ConsentSection(
                    icon: Icons.shield_outlined,
                    title: 'Không gửi thông tin cá nhân',
                    body:
                        'Không gửi email, tên thành viên, tên gia đình hay '
                        'thông tin tài khoản.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const _ConsentSection(
                    icon: Icons.history_toggle_off_outlined,
                    title: 'Lưu trữ và quyền kiểm soát',
                    body:
                        'Câu hỏi và câu trả lời được lưu trên máy chủ để bạn '
                        'mở lại sau, và tự động xóa nếu không dùng quá 30 '
                        'ngày. Bạn có thể ngừng chia sẻ bất cứ lúc nào trong '
                        'menu — toàn bộ lịch sử trò chuyện sẽ bị xóa ngay lập '
                        'tức.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(label: 'Đồng ý', onPressed: onAccept),
                  const SizedBox(height: AppSpacing.xs),
                  TextButton(
                    onPressed: onLater,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      minimumSize: const Size.fromHeight(AppTouchTarget.min),
                    ),
                    child: const Text('Để sau'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const String _dataList =
    'Dữ liệu của gia đình đang chọn gồm: thực phẩm trong tủ lạnh (tên, số '
    'lượng, đơn vị, hạn dùng), công thức nấu ăn bạn được xem, lịch bữa ăn, '
    'công việc gia đình, thống kê tiêu thụ tháng và lịch sử trò chuyện (tối '
    'đa 6 tin gần nhất cùng câu hỏi của bạn).';

/// Tiêu đề thẻ theo nơi nhận dữ liệu.
String consentRecipientTitle(AssistantRecipient recipient) =>
    switch (recipient.kind) {
      AssistantRecipientKind.gemini => 'Dữ liệu gửi cho Google Gemini',
      AssistantRecipientKind.openai => 'Dữ liệu gửi cho OpenAI',
      AssistantRecipientKind.custom =>
        'Dữ liệu gửi cho máy chủ AI ${recipient.host ?? ''}'.trimRight(),
    };

/// Câu về cách nơi nhận dùng dữ liệu.
String consentRecipientUsage(AssistantRecipient recipient) =>
    switch (recipient.kind) {
      AssistantRecipientKind.gemini =>
        'Trợ lý dùng gói miễn phí của Gemini, nên Google có thể dùng nội dung '
            'này để cải thiện sản phẩm của họ.',
      AssistantRecipientKind.openai =>
        'Theo chính sách API của OpenAI, nội dung này mặc định không dùng để '
            'huấn luyện mô hình, nhưng có thể được lưu tới 30 ngày để phát '
            'hiện lạm dụng.',
      AssistantRecipientKind.custom =>
        'Ứng dụng không biết máy chủ này lưu hay dùng dữ liệu ra sao. Chỉ '
            'đồng ý khi bạn tin người vận hành.',
    };

class _ConsentSection extends StatelessWidget {
  const _ConsentSection({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: ExcludeSemantics(
              child: Icon(
                icon,
                size: AppIconSize.md,
                color: AppColors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  body,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
