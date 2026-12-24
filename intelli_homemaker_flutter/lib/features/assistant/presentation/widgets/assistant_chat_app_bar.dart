import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';

/// Thanh trên của màn chat: tên gia đình, lịch sử và menu tùy chọn.
class AssistantChatAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const AssistantChatAppBar({
    super.key,
    required this.familyName,
    required this.hasActiveFamily,
    required this.consentGranted,
    required this.onOpenConversations,
    required this.onStartNew,
    required this.onRevoke,
  });

  final String? familyName;
  final bool hasActiveFamily;
  final bool consentGranted;
  final VoidCallback onOpenConversations;
  final VoidCallback onStartNew;
  final VoidCallback onRevoke;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  Widget _title(TextTheme textTheme) {
    final name = familyName?.trim();
    if (!hasActiveFamily || name == null || name.isEmpty) {
      return const Text('Trợ lý bếp');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Trợ lý bếp'),
        Text(
          'Gia đình: $name',
          style: textTheme.bodySmall,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  PopupMenuItem<void> _item({
    required TextTheme textTheme,
    required VoidCallback onTap,
    required IconData icon,
    required String label,
    Color? color,
  }) => PopupMenuItem<void>(
    onTap: onTap,
    child: Row(
      children: [
        ExcludeSemantics(
          child: Icon(
            icon,
            size: AppIconSize.md,
            color: color ?? AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppBar(
      title: _title(textTheme),
      actions: [
        if (hasActiveFamily && consentGranted) ...[
          IconButton(
            onPressed: onOpenConversations,
            tooltip: 'Lịch sử trò chuyện',
            constraints: const BoxConstraints(
              minWidth: AppTouchTarget.min,
              minHeight: AppTouchTarget.min,
            ),
            icon: const Icon(Icons.history, size: AppIconSize.lg),
          ),
          PopupMenuButton<void>(
            tooltip: 'Tùy chọn khác',
            iconSize: AppIconSize.lg,
            style: IconButton.styleFrom(
              minimumSize: const Size(AppTouchTarget.min, AppTouchTarget.min),
            ),
            itemBuilder: (_) => <PopupMenuEntry<void>>[
              _item(
                textTheme: textTheme,
                onTap: onStartNew,
                icon: Icons.add_comment_outlined,
                label: 'Cuộc trò chuyện mới',
              ),
              const PopupMenuDivider(),
              _item(
                textTheme: textTheme,
                onTap: onRevoke,
                icon: Icons.link_off_outlined,
                label: 'Ngừng chia sẻ dữ liệu với AI',
                color: AppColors.danger,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
