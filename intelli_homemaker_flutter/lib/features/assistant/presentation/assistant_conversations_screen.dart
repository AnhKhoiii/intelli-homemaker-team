import 'dart:async';

import 'package:flutter/material.dart';

import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/widgets/app_badge.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../data/assistant_conversation_repository.dart';
import '../domain/chat_message.dart';
import 'widgets/assistant_loading_view.dart';

/// Kết quả trả về từ màn danh sách cuộc trò chuyện.
class ConversationPickerResult {
  const ConversationPickerResult.open(this.conversationId) : startNew = false;
  const ConversationPickerResult.startNew()
    : conversationId = null,
      startNew = true;

  final String? conversationId;
  final bool startNew;
}

/// Màn danh sách các cuộc trò chuyện đã lưu với trợ lý bếp.
///
/// Gọi thẳng [AssistantConversationRepository] từ [State], không tách controller riêng.
class AssistantConversationsScreen extends StatefulWidget {
  const AssistantConversationsScreen({
    super.key,
    required this.repository,
    this.currentConversationId,
    this.onDeleted,
  });

  final AssistantConversationRepository repository;
  final String? currentConversationId;
  final ValueChanged<String>? onDeleted;

  @override
  State<AssistantConversationsScreen> createState() =>
      _AssistantConversationsScreenState();
}

class _AssistantConversationsScreenState
    extends State<AssistantConversationsScreen> {
  List<ConversationSummary> _items = const [];
  final Set<String> _deletingIds = {};
  bool _isLoading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });
    try {
      final list = await widget.repository.listConversations();
      if (!mounted) return;
      setState(() {
        _items = list;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadFailed = true;
      });
    }
  }

  void _removeItem(String id) {
    if (!mounted) return;
    setState(() {
      _deletingIds.remove(id);
      _items = _items.where((c) => c.id != id).toList();
    });
  }

  Future<bool> _confirmAndDelete(
    ConversationSummary item, {
    required bool removeOnSuccess,
  }) async {
    if (_deletingIds.contains(item.id)) return false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa cuộc trò chuyện?'),
        content: Text('Xóa "${item.title}"? Hành động này không thể hoàn tác.'),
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
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true || _deletingIds.contains(item.id)) return false;

    if (mounted) {
      setState(() => _deletingIds.add(item.id));
    }
    try {
      await widget.repository.deleteConversation(item.id);
    } catch (_) {
      if (mounted) {
        setState(() => _deletingIds.remove(item.id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không xóa được cuộc trò chuyện. Bạn thử lại nhé.'),
          ),
        );
      }
      return false;
    }

    widget.onDeleted?.call(item.id);
    if (removeOnSuccess) {
      _removeItem(item.id);
    }
    return true;
  }

  String _formatDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final date = DateTime.utc(local.year, local.month, local.day);
    final diffDays = today.difference(date).inDays;
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    if (diffDays == 0) return 'Hôm nay, $hh:$mm';
    if (diffDays == 1) return 'Hôm qua, $hh:$mm';
    final dd = local.day.toString().padLeft(2, '0');
    final mo = local.month.toString().padLeft(2, '0');
    return '$dd/$mo/${local.year}';
  }

  Widget _body(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    if (_isLoading) {
      return const AssistantLoadingView(
        label: 'Đang tải lịch sử trò chuyện...',
      );
    }
    if (_loadFailed) {
      return EmptyStateView(
        icon: Icons.cloud_off_outlined,
        title: 'Không tải được lịch sử trò chuyện.',
        actionLabel: 'Thử lại',
        onActionPressed: _load,
      );
    }
    if (_items.isEmpty) {
      return EmptyStateView(
        icon: Icons.chat_bubble_outline,
        title: 'Chưa có cuộc trò chuyện nào',
        description: 'Bắt đầu hỏi trợ lý để lưu lại cuộc trò chuyện.',
        actionLabel: 'Cuộc trò chuyện mới',
        onActionPressed: () => Navigator.of(
          context,
        ).pop(const ConversationPickerResult.startNew()),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      itemCount: _items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = _items[index];
        final isCurrent = item.id == widget.currentConversationId;
        final isDeleting = _deletingIds.contains(item.id);
        return Dismissible(
          key: ValueKey(item.id),
          direction: isDeleting
              ? DismissDirection.none
              : DismissDirection.endToStart,
          confirmDismiss: (_) =>
              _confirmAndDelete(item, removeOnSuccess: false),
          onDismissed: (_) => _removeItem(item.id),
          background: Container(
            color: AppColors.danger,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Xóa',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                const ExcludeSemantics(
                  child: Icon(
                    Icons.delete_outline,
                    color: AppColors.onPrimary,
                    size: AppIconSize.lg,
                  ),
                ),
              ],
            ),
          ),
          child: ListTile(
            tileColor: isCurrent
                ? AppColors.primaryContainer.withValues(alpha: 0.45)
                : null,
            minTileHeight: AppTouchTarget.min,
            contentPadding: const EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.xs,
              top: AppSpacing.xxs,
              bottom: AppSpacing.xxs,
            ),
            leading: ExcludeSemantics(
              child: Icon(
                isCurrent ? Icons.chat_bubble : Icons.chat_bubble_outline,
                size: AppIconSize.lg,
                color: isCurrent
                    ? AppColors.onPrimaryContainer
                    : AppColors.textSecondary,
              ),
            ),
            title: Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _formatDate(item.updatedAt),
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (isCurrent)
                    const AppBadge(
                      label: 'Đang mở',
                      variant: AppBadgeVariant.primary,
                    ),
                ],
              ),
            ),
            trailing: IconButton(
              onPressed: isDeleting
                  ? null
                  : () => unawaited(
                      _confirmAndDelete(item, removeOnSuccess: true),
                    ),
              tooltip: 'Xóa cuộc trò chuyện',
              constraints: const BoxConstraints(
                minWidth: AppTouchTarget.min,
                minHeight: AppTouchTarget.min,
              ),
              icon: const Icon(
                Icons.delete_outline,
                size: AppIconSize.md,
                color: AppColors.textSecondary,
              ),
            ),
            onTap: isDeleting
                ? null
                : () => Navigator.of(
                    context,
                  ).pop(ConversationPickerResult.open(item.id)),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actionForeground =
        theme.appBarTheme.foregroundColor ?? theme.colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử trò chuyện'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(
              context,
            ).pop(const ConversationPickerResult.startNew()),
            style: TextButton.styleFrom(
              foregroundColor: actionForeground,
              minimumSize: const Size(AppTouchTarget.min, AppTouchTarget.min),
            ),
            icon: const ExcludeSemantics(
              child: Icon(Icons.add, size: AppIconSize.md),
            ),
            label: const Text('Cuộc trò chuyện mới'),
          ),
        ],
      ),
      body: SafeArea(child: _body(context)),
    );
  }
}
