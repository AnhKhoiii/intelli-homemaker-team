import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';

/// Hỏi lại trước khi ngừng chia sẻ dữ liệu với AI. `true` khi người dùng đồng ý.
Future<bool> confirmRevokeConsent(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Ngừng chia sẻ?'),
      content: const Text(
        'Trợ lý sẽ không đọc tủ lạnh nữa cho tới khi bạn đồng ý lại, '
        'và toàn bộ lịch sử trò chuyện của bạn sẽ bị xóa.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          style: TextButton.styleFrom(
            minimumSize: const Size(AppTouchTarget.min, AppTouchTarget.min),
          ),
          child: const Text('Hủy'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.danger,
            minimumSize: const Size(AppTouchTarget.min, AppTouchTarget.min),
          ),
          child: const Text('Ngừng chia sẻ'),
        ),
      ],
    ),
  );
  return confirmed == true;
}
