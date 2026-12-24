import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../tasks/domain/task_assignee.dart';
import '../../../tasks/domain/task_draft.dart';
import '../../../tasks/presentation/widgets/task_assignee_dropdown.dart';
import '../../application/assistant_task_actions.dart';
import '../../domain/assistant_failure.dart';
import '../../domain/chat_message.dart';
import '../../domain/shopping_task.dart';

/// Mở sheet tạo việc đi chợ cho [suggestion]. Kiểm lại gia đình lúc bấm lưu,
/// vì người dùng có thể đổi gia đình trong lúc sheet đang mở. Trả `true` khi
/// đã tạo.
Future<bool?> showShoppingTaskSheet(
  BuildContext context, {
  required MealSuggestionView suggestion,
  required AssistantTaskActions tasks,
  required bool Function() isFamilyCurrent,
  DateTime? initialDueDate,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ShoppingTaskSheet(
      suggestion: suggestion,
      onCreateTask: (draft) async {
        if (!isFamilyCurrent()) throw const AssistantFailure.familyChanged();
        await tasks.create(draft);
      },
      onLoadAssignees: tasks.loadAssignees,
      initialDueDate: initialDueDate,
    ),
  );
}

/// Bottom sheet xác nhận tạo công việc đi chợ từ nguyên liệu thiếu của thẻ món.
class ShoppingTaskSheet extends StatefulWidget {
  const ShoppingTaskSheet({
    super.key,
    required this.suggestion,
    required this.onCreateTask,
    this.onLoadAssignees,
    this.initialDueDate,
  });

  /// Hạn chót điền sẵn, ví dụ ngày trợ lý đề xuất. `null` là không có hạn.
  final DateTime? initialDueDate;

  final MealSuggestionView suggestion;
  final Future<void> Function(TaskDraft draft) onCreateTask;
  final Future<List<TaskAssignee>> Function()? onLoadAssignees;

  @override
  State<ShoppingTaskSheet> createState() => _ShoppingTaskSheetState();
}

class _ShoppingTaskSheetState extends State<ShoppingTaskSheet> {
  late final TextEditingController _titleController = TextEditingController(
    text: defaultShoppingTitle(widget.suggestion),
  );
  late final Set<int> _selectedIndices = {
    for (var i = 0; i < widget.suggestion.missingItems.length; i++) i,
  };
  late final List<String> _unmatched = unmatchedMissingNames(widget.suggestion);

  List<TaskAssignee> _assignees = const [];
  TaskAssignee? _selectedAssignee;
  late DateTime? _selectedDate = widget.initialDueDate;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    unawaited(_loadAssignees());
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _loadAssignees() async {
    final loader = widget.onLoadAssignees;
    if (loader == null) return;
    try {
      final loaded = await loader();
      if (!mounted || loaded.isEmpty) return;
      setState(() {
        _assignees = loaded;
        _selectedAssignee ??= loaded.first;
      });
    } on Exception {
      // Nếu không tải được danh sách thành viên, vẫn cho phép tạo với mặc định.
    }
  }

  bool get _hasTitle => stripTaskControlTags(_titleController.text).isNotEmpty;
  bool get _hasAnyItem => _selectedIndices.isNotEmpty || _unmatched.isNotEmpty;

  bool get _canSubmit => !_isSubmitting && _hasTitle && _hasAnyItem;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _selectedDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  String get _formattedDate {
    final date = _selectedDate;
    if (date == null) return 'Không có hạn';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final chosen = [
      for (var i = 0; i < widget.suggestion.missingItems.length; i++)
        if (_selectedIndices.contains(i)) widget.suggestion.missingItems[i],
    ];
    final draft = shoppingTaskFrom(
      widget.suggestion,
      chosen: chosen,
      title: _titleController.text,
      assignee: _selectedAssignee,
      dueDate: _selectedDate,
    );

    try {
      await widget.onCreateTask(draft);
      if (!mounted) return;
      navigator.pop(true);
      messenger?.showSnackBar(
        const SnackBar(content: Text('Đã thêm vào công việc')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = 'Không thể tạo công việc. Bạn thử lại nhé.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.suggestion.missingItems;
    final textTheme = Theme.of(context).textTheme;
    final sectionLabelStyle = textTheme.labelMedium?.copyWith(
      color: AppColors.textPrimary,
    );

    return Material(
      color: AppColors.surface,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadii.sheet),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: ExcludeSemantics(
                    child: Container(
                      width: AppSpacing.xl + AppSpacing.xs,
                      height: AppSpacing.xxs,
                      decoration: BoxDecoration(
                        color: AppColors.outline,
                        borderRadius: BorderRadius.circular(AppRadii.xs),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Thêm vào đi chợ',
                        style: textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(false),
                      tooltip: 'Đóng',
                      constraints: const BoxConstraints(
                        minWidth: AppTouchTarget.min,
                        minHeight: AppTouchTarget.min,
                      ),
                      icon: const Icon(
                        Icons.close,
                        size: AppIconSize.lg,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('Tên công việc', style: sectionLabelStyle),
                const SizedBox(height: AppSpacing.xs),
                TextField(
                  controller: _titleController,
                  enabled: !_isSubmitting,
                  maxLength: maxShoppingTaskTitleLength,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Ví dụ: Đi chợ: Canh chua cá',
                    counterText: '',
                    errorText: _hasTitle ? null : 'Vui lòng nhập tên công việc',
                  ),
                ),
                if (items.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text('Nguyên liệu cần mua', style: sectionLabelStyle),
                  const SizedBox(height: AppSpacing.xxs),
                  for (var i = 0; i < items.length; i++)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      minTileHeight: AppTouchTarget.min,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _selectedIndices.contains(i),
                      title: Text(
                        formatMissingItemLabel(items[i]),
                        style: textTheme.bodyMedium,
                      ),
                      onChanged: _isSubmitting
                          ? null
                          : (checked) {
                              setState(() {
                                if (checked ?? false) {
                                  _selectedIndices.add(i);
                                } else {
                                  _selectedIndices.remove(i);
                                }
                              });
                            },
                    ),
                ],
                if (!_hasAnyItem)
                  Semantics(
                    liveRegion: true,
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xxs),
                      child: Row(
                        children: [
                          const ExcludeSemantics(
                            child: Icon(
                              Icons.info_outline,
                              size: AppIconSize.sm,
                              color: AppColors.danger,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              'Chọn ít nhất 1 nguyên liệu để tạo công việc.',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_unmatched.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Cần mua thêm (ghi vào mô tả): ${_unmatched.join(', ')}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (_assignees.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text('Người thực hiện', style: sectionLabelStyle),
                  const SizedBox(height: AppSpacing.xs),
                  TaskAssigneeDropdown(
                    key: ValueKey(_selectedAssignee?.id),
                    selectedAssignee: _selectedAssignee,
                    assignees: _assignees,
                    onChanged: _isSubmitting
                        ? null
                        : (val) {
                            if (val != null) {
                              setState(() => _selectedAssignee = val);
                            }
                          },
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Hạn hoàn thành (tùy chọn)',
                      style: sectionLabelStyle,
                    ),
                    if (_selectedDate != null)
                      TextButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => setState(() => _selectedDate = null),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          minimumSize: const Size(
                            AppTouchTarget.min,
                            AppTouchTarget.min,
                          ),
                        ),
                        child: const Text('Xóa ngày'),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                TextFormField(
                  key: ValueKey(_formattedDate),
                  initialValue: _formattedDate,
                  enabled: !_isSubmitting,
                  readOnly: true,
                  onTap: _isSubmitting ? null : _pickDate,
                  decoration: const InputDecoration(
                    suffixIcon: ExcludeSemantics(
                      child: Icon(
                        Icons.calendar_today_outlined,
                        size: AppIconSize.md,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                if (_submitError != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Semantics(
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.dangerContainer,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: Row(
                        children: [
                          const ExcludeSemantics(
                            child: Icon(
                              Icons.error_outline,
                              size: AppIconSize.md,
                              color: AppColors.danger,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              _submitError!,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            AppTouchTarget.min,
                          ),
                        ),
                        child: const Text('Hủy'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _canSubmit ? _submit : null,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            AppTouchTarget.min,
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: AppIconSize.md,
                                height: AppIconSize.md,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.onPrimary,
                                ),
                              )
                            : const Text('Tạo công việc'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
