import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/vietnam_date.dart';

/// Nhắc rằng ngày hạn tính theo giờ Việt Nam, chỉ hiện trên máy ở múi giờ khác.
class VietnamDateHint extends StatelessWidget {
  const VietnamDateHint({super.key, this.offset});

  /// Độ lệch múi giờ của máy; để trống thì đọc từ đồng hồ.
  final Duration? offset;

  @override
  Widget build(BuildContext context) {
    if (isVietnamOffset(offset ?? DateTime.now().timeZoneOffset)) {
      return const SizedBox.shrink();
    }
    return const Padding(
      padding: EdgeInsets.only(top: 4),
      child: Text(
        'Ngày tính theo giờ Việt Nam',
        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
    );
  }
}
