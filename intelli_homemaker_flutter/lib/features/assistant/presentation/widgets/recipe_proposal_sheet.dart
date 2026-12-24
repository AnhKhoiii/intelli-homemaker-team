import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../settings/domain/recipe_ingredient.dart';
import '../../domain/assistant_failure.dart';
import '../../domain/chat_message.dart';

/// Dữ liệu người dùng xác nhận từ [RecipeProposalSheet].
class RecipeProposalSubmit {
  const RecipeProposalSubmit({
    required this.name,
    this.description,
    required this.shareWithFamily,
    required this.isPublic,
    this.mealType,
    this.prepTimeMinutes,
    this.servings,
    required this.ingredients,
    required this.steps,
  });

  final String name;
  final String? description;
  final bool shareWithFamily;
  final bool isPublic;
  final String? mealType;
  final int? prepTimeMinutes;
  final int? servings;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;
}

/// Bottom sheet xem trước và chỉnh sửa bản nháp công thức từ trợ lý AI.
class RecipeProposalSheet extends StatefulWidget {
  const RecipeProposalSheet({
    super.key,
    required this.draft,
    required this.onSave,
    this.isEditing = false,
    this.hasFamily = true,
    this.initialShareWithFamily = false,
    this.initialIsPublic = false,
  });

  final AssistantRecipeDraft draft;
  final Future<void> Function(RecipeProposalSubmit result) onSave;
  final bool isEditing;
  final bool hasFamily;
  final bool initialShareWithFamily;
  final bool initialIsPublic;

  @override
  State<RecipeProposalSheet> createState() => _RecipeProposalSheetState();
}

class _RecipeProposalSheetState extends State<RecipeProposalSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.draft.name,
  );
  late final TextEditingController _descriptionController =
      TextEditingController(text: widget.draft.description ?? '');

  late bool _shareWithFamily =
      widget.hasFamily && widget.initialShareWithFamily;
  late bool _isPublic = widget.initialIsPublic;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  static String? _mealTypeLabel(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'breakfast':
      case 'bữa sáng':
        return 'Bữa sáng';
      case 'lunch':
      case 'bữa trưa':
        return 'Bữa trưa';
      case 'dinner':
      case 'bữa tối':
        return 'Bữa tối';
      case 'snack':
      case 'ăn vặt':
        return 'Ăn vặt';
      default:
        final trimmed = raw?.trim();
        return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final navigator = Navigator.of(context);
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final cleanName = _nameController.text.trim();
    final cleanDescription = _descriptionController.text.trim();
    final submit = RecipeProposalSubmit(
      name: cleanName,
      description: cleanDescription.isEmpty ? null : cleanDescription,
      shareWithFamily: _shareWithFamily,
      isPublic: _isPublic,
      mealType: widget.draft.mealType,
      prepTimeMinutes: widget.draft.prepTimeMinutes,
      servings: widget.draft.servings,
      ingredients: widget.draft.ingredients,
      steps: widget.draft.steps,
    );

    try {
      await widget.onSave(submit);
      if (!mounted) return;
      navigator.pop(true);
    } on AssistantFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = failure.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = widget.isEditing
            ? AssistantFailure.recipeUpdateFailedMessage
            : AssistantFailure.recipeCreateFailedMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final sectionLabelStyle = textTheme.labelMedium?.copyWith(
      color: AppColors.textPrimary,
    );
    final mealTypeLabel = _mealTypeLabel(widget.draft.mealType);
    final metaParts = <String>[
      ?mealTypeLabel,
      if (widget.draft.servings != null) '${widget.draft.servings} khẩu phần',
      if (widget.draft.prepTimeMinutes != null)
        '${widget.draft.prepTimeMinutes} phút',
    ];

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
            child: Form(
              key: _formKey,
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
                          widget.isEditing
                              ? 'Sửa công thức'
                              : 'Lưu công thức mới',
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
                  Text('Tên món', style: sectionLabelStyle),
                  const SizedBox(height: AppSpacing.xs),
                  TextFormField(
                    controller: _nameController,
                    enabled: !_isSubmitting,
                    decoration: const InputDecoration(
                      hintText: 'Ví dụ: Trứng chiên hành',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập tên món';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Mô tả ngắn (tùy chọn)', style: sectionLabelStyle),
                  const SizedBox(height: AppSpacing.xs),
                  TextFormField(
                    controller: _descriptionController,
                    enabled: !_isSubmitting,
                    maxLines: 3,
                    minLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Ghi chú hương vị hoặc cách thưởng thức...',
                    ),
                  ),
                  if (!widget.isEditing) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text('Phạm vi lưu', style: sectionLabelStyle),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        ChoiceChip(
                          label: const Text('Của tôi'),
                          selected: !_shareWithFamily,
                          onSelected: _isSubmitting
                              ? null
                              : (_) => setState(() => _shareWithFamily = false),
                        ),
                        if (widget.hasFamily)
                          ChoiceChip(
                            label: const Text('Gia đình'),
                            selected: _shareWithFamily,
                            onSelected: _isSubmitting
                                ? null
                                : (_) =>
                                      setState(() => _shareWithFamily = true),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Chia sẻ công khai'),
                      subtitle: const Text(
                        'Mọi người đều có thể xem trong mục Khám phá',
                      ),
                      value: _isPublic,
                      onChanged: _isSubmitting
                          ? null
                          : (value) => setState(() => _isPublic = value),
                    ),
                  ],
                  if (metaParts.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final part in metaParts)
                          Chip(
                            label: Text(part),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Nguyên liệu (${widget.draft.ingredients.length})',
                    style: sectionLabelStyle,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (widget.draft.ingredients.isEmpty)
                    Text(
                      'Chưa có nguyên liệu khớp danh mục hệ thống.',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    )
                  else
                    for (final item in widget.draft.ingredients)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                        child: Text(
                          '• ${item.displayLabel}',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                  if (widget.draft.unmatchedIngredients.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.warningContainer,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: ExcludeSemantics(
                              child: Icon(
                                Icons.warning_amber_rounded,
                                size: AppIconSize.md,
                                color: AppColors.warning,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              'Nguyên liệu chưa có trong danh mục (chưa tự gắn): '
                              '${widget.draft.unmatchedIngredients.join(', ')}',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Các bước chế biến (${widget.draft.steps.length})',
                    style: sectionLabelStyle,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (widget.draft.steps.isEmpty)
                    Text(
                      'Chưa có mô tả bước chế biến.',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    )
                  else
                    for (var i = 0; i < widget.draft.steps.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                        child: Text(
                          '${i + 1}. ${widget.draft.steps[i]}',
                          style: textTheme.bodyMedium,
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
                        child: FilledButton(
                          onPressed: _isSubmitting ? null : _submit,
                          style: FilledButton.styleFrom(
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
                              : Text(
                                  widget.isEditing
                                      ? 'Lưu thay đổi'
                                      : 'Lưu công thức',
                                ),
                        ),
                      ),
                    ],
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
