import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_colors.dart';

/// Hai công tắc chia sẻ công thức: với gia đình và công khai.
class RecipeShareSwitches extends StatelessWidget {
  const RecipeShareSwitches({
    super.key,
    required this.shareWithFamily,
    required this.isPublic,
    required this.onShareWithFamilyChanged,
    required this.onPublicChanged,
  });

  final bool shareWithFamily;
  final bool isPublic;
  final ValueChanged<bool> onShareWithFamilyChanged;
  final ValueChanged<bool> onPublicChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Column(
        children: [
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Chia sẻ với gia đình'),
            subtitle: const Text(
              'Thành viên trong nhóm gia đình hiện tại đều xem được',
            ),
            value: shareWithFamily,
            activeTrackColor: AppColors.primary,
            onChanged: onShareWithFamilyChanged,
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Công khai cho cộng đồng'),
            subtitle: const Text(
              'Hiển thị trong mục Khám phá công thức',
            ),
            value: isPublic,
            activeTrackColor: AppColors.primary,
            onChanged: onPublicChanged,
          ),
        ],
      ),
    );
  }
}
