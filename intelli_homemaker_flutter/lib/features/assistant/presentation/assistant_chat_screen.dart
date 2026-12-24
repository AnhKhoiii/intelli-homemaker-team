import 'dart:async';

import 'package:flutter/material.dart';

import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../settings/domain/recipe_draft.dart';
import '../../tasks/domain/task_assignee.dart';
import '../../tasks/domain/task_draft.dart';
import '../application/assistant_controller.dart';
import '../data/assistant_repository.dart';
import '../domain/chat_message.dart';
import 'assistant_conversations_screen.dart';
import '../domain/assistant_failure.dart';
import 'widgets/add_to_meal_plan_sheet.dart';
import 'widgets/assistant_loading_view.dart';
import 'widgets/day_choice_chips.dart';
import 'widgets/family_task_sheet.dart';
import 'widgets/chat_composer.dart';
import 'widgets/chat_message_list.dart';
import 'widgets/consent_card.dart';
import 'widgets/meal_suggestion_card.dart';
import 'widgets/recipe_proposal_sheet.dart';
import 'widgets/shopping_task_sheet.dart';

/// Màn chat với trợ lý bếp.
class AssistantChatScreen extends StatefulWidget {
  const AssistantChatScreen({
    super.key,
    required this.repository,
    required this.onGoToFamily,
    this.onOpenRecipe,
    this.onFridgeChanged,
    this.onOpenFridge,
    this.onCreateTask,
    this.onUpdateTask,
    this.onDeleteTask,
    this.onCreateRecipe,
    this.onUpdateRecipe,
    this.onDeleteRecipe,
    this.onLoadAssignees,
    this.familyName,
    this.onMealPlanChanged,
  });

  /// Gọi sau khi đã thêm, sửa hoặc xóa lịch ăn, để các màn khác tải lại.
  final VoidCallback? onMealPlanChanged;

  /// Tên gia đình của cuộc trò chuyện, hiện dưới tiêu đề.
  final String? familyName;

  /// Nút "Xem tủ lạnh" trên thẻ đã ghi xong.
  final VoidCallback? onOpenFridge;

  /// Tủ của gia đình này vừa được ghi từ chat.
  final void Function(String familyGroupId)? onFridgeChanged;

  final AssistantRepository repository;
  final VoidCallback onGoToFamily;

  /// Mở công thức của một thẻ món. [BuildContext] là của màn chat.
  final Future<void> Function(BuildContext context, String recipeId)?
  onOpenRecipe;

  /// Tạo công việc đi chợ hoặc việc nhà sau khi người dùng xác nhận trong bottom sheet.
  final Future<void> Function(TaskDraft draft)? onCreateTask;

  /// Cập nhật công việc gia đình sau khi người dùng xác nhận trên thẻ đề xuất.
  final Future<void> Function({
    required String taskId,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  })?
  onUpdateTask;

  /// Xóa công việc gia đình sau khi người dùng xác nhận trong hộp thoại xóa.
  final Future<void> Function(String taskId)? onDeleteTask;

  /// Tạo công thức mới sau khi người dùng xác nhận trong [RecipeProposalSheet].
  final Future<void> Function(RecipeDraft draft)? onCreateRecipe;

  /// Cập nhật công thức sau khi người dùng xác nhận trong [RecipeProposalSheet].
  final Future<void> Function({
    required String recipeId,
    required RecipeProposalSubmit draft,
  })?
  onUpdateRecipe;

  /// Xóa công thức sau khi người dùng xác nhận trong hộp thoại xóa.
  final Future<void> Function(String recipeId)? onDeleteRecipe;

  /// Tải danh sách thành viên để chọn người thực hiện công việc.
  final Future<List<TaskAssignee>> Function()? onLoadAssignees;

  @override
  State<AssistantChatScreen> createState() => _AssistantChatScreenState();
}

class _AssistantChatScreenState extends State<AssistantChatScreen> {
  late final AssistantController _controller = AssistantController(
    repository: widget.repository,
    onFridgeChanged: widget.onFridgeChanged,
  );

  bool _isOpeningRecipe = false;
  bool _isAddingToMealPlan = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleControllerNotice);
    unawaited(_initChat());
    unawaited(_controller.loadQuota());
    // Sang ngày mới trong lúc app ở nền thì hỏi lại số lượt.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_controller.loadQuota()),
    );
  }

  Future<void> _initChat() async {
    await _controller.loadConsent();
    if (mounted && _controller.consent == ConsentState.granted) {
      await _controller.open();
    }
  }

  void _handleControllerNotice() {
    final message = _controller.notice;
    if (message == null || !mounted) return;
    _controller.clearNotice();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerNotice);
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _showSaveError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chưa lưu được lựa chọn. Bạn thử lại nhé.'),
      ),
    );
  }

  Future<void> _giveConsent() async {
    if (!await _controller.giveConsent()) {
      if (mounted) _showSaveError();
      return;
    }
    if (mounted) {
      await _controller.open();
    }
  }

  Future<void> _confirmRevoke() async {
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
    if (confirmed != true) return;
    if (!await _controller.revokeConsent() && mounted) _showSaveError();
  }

  Future<void> _openConversations() async {
    final result = await Navigator.of(context).push<ConversationPickerResult>(
      MaterialPageRoute<ConversationPickerResult>(
        builder: (_) => AssistantConversationsScreen(
          repository: widget.repository,
          currentConversationId: _controller.conversationId,
          onDeleted: (deletedId) {
            if (_controller.conversationId == deletedId) {
              _controller.startNew();
            }
          },
        ),
      ),
    );
    if (!mounted || result == null) return;
    if (result.startNew) {
      _controller.startNew();
    } else if (result.conversationId != null) {
      await _controller.open(conversationId: result.conversationId);
    }
  }

  /// Bấm hai lần liên tiếp không mở hai màn công thức.
  Future<void> _openRecipe(String recipeId) async {
    if (_isOpeningRecipe) return;
    _isOpeningRecipe = true;
    try {
      final open = widget.onOpenRecipe;
      if (open != null) {
        await open(context, recipeId);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(recipeUnavailableMessage)),
        );
      }
    } finally {
      _isOpeningRecipe = false;
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Bấm hai lần liên tiếp không mở hai sheet.
  Future<void> _addToMealPlan(MealSuggestionView suggestion) async {
    if (_isAddingToMealPlan) return;
    _isAddingToMealPlan = true;
    try {
      final slot = await showAddToMealPlanSheet(
        context,
        dishName: suggestion.name,
      );
      if (slot == null || !mounted) return;
      final outcome = await _controller.addToMealPlan(
        suggestion,
        date: slot.date,
        mealType: slot.mealType,
      );
      if (!mounted) return;
      final where =
          '${slot.mealType.label.toLowerCase()} '
          '${dayPhrase(slot.date, DateTime.now())}';
      switch (outcome) {
        case AddToMealPlanOutcome.added:
          widget.onMealPlanChanged?.call();
          _showMessage('Đã thêm "${suggestion.name}" vào $where.');
        case AddToMealPlanOutcome.alreadyPlanned:
          _showMessage('"${suggestion.name}" đã có trong $where rồi.');
        case AddToMealPlanOutcome.noRecipe:
          _showMessage(recipeUnavailableMessage);
        case AddToMealPlanOutcome.familyChanged:
          _showMessage(AssistantFailure.familyChangedMessage);
        case AddToMealPlanOutcome.failed:
          _showMessage(AssistantFailure.mealPlanFailedMessage);
      }
    } finally {
      _isAddingToMealPlan = false;
    }
  }

  Future<void> _confirmAction(AssistantActionView action) async {
    switch (action.kind) {
      case AssistantActionKind.addToMealPlan:
      case AssistantActionKind.updateMealPlan:
      case AssistantActionKind.deleteMealPlan:
        final result = await _controller.confirmMealPlanAction(action);
        if (!mounted || result.message.isEmpty) return;
        if (result.done) widget.onMealPlanChanged?.call();
        _showMessage(result.message);
      case AssistantActionKind.createShoppingTask:
        if (!_controller.isFamilyCurrent) {
          _controller.markActionFailed(
            action,
            AssistantFailure.familyChangedMessage,
          );
          _showMessage(AssistantFailure.familyChangedMessage);
          return;
        }
        final created = await _openShoppingSheet(
          action.meal,
          initialDueDate: action.date,
        );
        if (created == true && mounted) {
          _controller.markActionDone(action, 'Đã tạo việc đi chợ.');
        }
      case AssistantActionKind.createFamilyTask:
        if (!_controller.isFamilyCurrent) {
          _controller.markActionFailed(
            action,
            AssistantFailure.familyChangedMessage,
          );
          _showMessage(AssistantFailure.familyChangedMessage);
          return;
        }
        final created = await _openFamilyTaskSheet(action);
        if (created == true && mounted) {
          _controller.markActionDone(action, 'Đã tạo công việc.');
        }
      case AssistantActionKind.updateTask:
        final updateTask = widget.onUpdateTask;
        if (updateTask == null) {
          _controller.markActionFailed(
            action,
            AssistantFailure.taskUpdateFailedMessage,
          );
          _showMessage(AssistantFailure.taskUpdateFailedMessage);
          return;
        }
        final result = await _controller.confirmUpdateTaskAction(
          action,
          (a) => updateTask(
            taskId: a.targetId!,
            title: a.title,
            description: a.description,
            dueDate: a.date,
            isCompleted: a.isCompleted,
          ),
        );
        if (!mounted || result.message.isEmpty) return;
        _showMessage(result.message);
      case AssistantActionKind.deleteTask:
        final deleteTask = widget.onDeleteTask;
        if (deleteTask == null) {
          _controller.markActionFailed(
            action,
            AssistantFailure.taskDeleteFailedMessage,
          );
          _showMessage(AssistantFailure.taskDeleteFailedMessage);
          return;
        }
        final result = await _controller.confirmDeleteTaskAction(
          action,
          deleteTask,
        );
        if (!mounted || result.message.isEmpty) return;
        _showMessage(result.message);
      case AssistantActionKind.createRecipe:
        if (!_controller.isFamilyCurrent) {
          _controller.markActionFailed(
            action,
            AssistantFailure.familyChangedMessage,
          );
          _showMessage(AssistantFailure.familyChangedMessage);
          return;
        }
        final createRecipe = widget.onCreateRecipe;
        final draft = action.recipeDraft;
        if (createRecipe == null || draft == null) {
          _controller.markActionFailed(
            action,
            AssistantFailure.recipeCreateFailedMessage,
          );
          _showMessage(AssistantFailure.recipeCreateFailedMessage);
          return;
        }
        final created = await _openRecipeProposalSheet(
          draft: draft,
          isEditing: false,
          onSave: (submit) async {
            if (!_controller.isFamilyCurrent) {
              throw const AssistantFailure(
                AssistantFailureKind.notMember,
                AssistantFailure.familyChangedMessage,
              );
            }
            await createRecipe(
              RecipeDraft(
                name: submit.name,
                description: submit.description,
                mealType: _mealTypeForDraft(submit.mealType),
                prepTimeMinutes: submit.prepTimeMinutes,
                servings: submit.servings,
                shareWithFamily: submit.shareWithFamily,
                isPublic: submit.isPublic,
                ingredients: submit.ingredients
                    .map((i) => i.displayLabel)
                    .toList(),
                structuredIngredients: submit.ingredients,
                instructions: submit.steps,
              ),
            );
          },
        );
        if (created == true && mounted) {
          _controller.markActionDone(action, 'Đã lưu công thức.');
          _showMessage('Đã lưu công thức.');
        }
      case AssistantActionKind.updateRecipe:
        if (!_controller.isFamilyCurrent) {
          _controller.markActionFailed(
            action,
            AssistantFailure.familyChangedMessage,
          );
          _showMessage(AssistantFailure.familyChangedMessage);
          return;
        }
        final updateRecipe = widget.onUpdateRecipe;
        final targetId = action.targetId;
        final draft = action.recipeDraft;
        if (updateRecipe == null || targetId == null || draft == null) {
          _controller.markActionFailed(
            action,
            AssistantFailure.recipeUpdateFailedMessage,
          );
          _showMessage(AssistantFailure.recipeUpdateFailedMessage);
          return;
        }
        final updated = await _openRecipeProposalSheet(
          draft: draft,
          isEditing: true,
          onSave: (submit) async {
            if (!_controller.isFamilyCurrent) {
              throw const AssistantFailure(
                AssistantFailureKind.notMember,
                AssistantFailure.familyChangedMessage,
              );
            }
            await updateRecipe(recipeId: targetId, draft: submit);
          },
        );
        if (updated == true && mounted) {
          _controller.markActionDone(action, 'Đã cập nhật công thức.');
          _showMessage('Đã cập nhật công thức.');
        }
      case AssistantActionKind.deleteRecipe:
        final deleteRecipe = widget.onDeleteRecipe;
        if (deleteRecipe == null) {
          _controller.markActionFailed(
            action,
            AssistantFailure.recipeDeleteFailedMessage,
          );
          _showMessage(AssistantFailure.recipeDeleteFailedMessage);
          return;
        }
        final result = await _controller.confirmDeleteRecipeAction(
          action,
          deleteRecipe,
        );
        if (!mounted || result.message.isEmpty) return;
        _showMessage(result.message);
    }
  }

  static String _mealTypeForDraft(String? raw) {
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
        return (trimmed == null || trimmed.isEmpty) ? 'Bữa tối' : trimmed;
    }
  }

  Future<bool?> _openRecipeProposalSheet({
    required AssistantRecipeDraft draft,
    required bool isEditing,
    required Future<void> Function(RecipeProposalSubmit submit) onSave,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RecipeProposalSheet(
        draft: draft,
        isEditing: isEditing,
        hasFamily: _controller.hasActiveFamily,
        onSave: onSave,
      ),
    );
  }

  Future<bool?> _openShoppingSheet(
    MealSuggestionView suggestion, {
    DateTime? initialDueDate,
  }) async {
    final createTask = widget.onCreateTask;
    if (createTask == null) return null;
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ShoppingTaskSheet(
        suggestion: suggestion,
        onCreateTask: (draft) async {
          if (!_controller.isFamilyCurrent) {
            throw const AssistantFailure(
              AssistantFailureKind.notMember,
              AssistantFailure.familyChangedMessage,
            );
          }
          await createTask(draft);
        },
        onLoadAssignees: widget.onLoadAssignees,
        initialDueDate: initialDueDate,
      ),
    );
  }

  Future<bool?> _openFamilyTaskSheet(AssistantActionView action) async {
    final createTask = widget.onCreateTask;
    if (createTask == null) return null;
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FamilyTaskSheet(
        initialTitle: action.title ?? action.meal.name,
        initialDescription: action.description,
        initialDueDate: action.date,
        onSaveTask: (draft) async {
          if (!_controller.isFamilyCurrent) {
            throw const AssistantFailure(
              AssistantFailureKind.notMember,
              AssistantFailure.familyChangedMessage,
            );
          }
          await createTask(draft);
        },
        onLoadAssignees: widget.onLoadAssignees,
      ),
    );
  }

  Widget _body() {
    if (!_controller.hasActiveFamily) {
      return EmptyStateView(
        icon: Icons.groups_outlined,
        title: 'Bạn cần tạo hoặc chọn một gia đình để trợ lý đọc được tủ lạnh.',
        actionLabel: 'Về trang Gia đình',
        onActionPressed: widget.onGoToFamily,
      );
    }
    return switch (_controller.consent) {
      ConsentState.loading => const AssistantLoadingView(
        label: 'Đang kiểm tra trợ lý...',
      ),
      ConsentState.loadFailed => EmptyStateView(
        icon: Icons.cloud_off_outlined,
        title: 'Không tải được trợ lý. Kiểm tra kết nối rồi thử lại.',
        actionLabel: 'Thử lại',
        onActionPressed: _initChat,
      ),
      ConsentState.required => ConsentCard(
        onAccept: _giveConsent,
        onLater: () => Navigator.of(context).pop(),
      ),
      ConsentState.granted => Column(
        children: [
          Expanded(
            child: _controller.isLoadingConversation
                ? const AssistantLoadingView(
                    label: 'Đang tải cuộc trò chuyện...',
                  )
                : ChatMessageList(
                    controller: _controller,
                    onOpenRecipe: _openRecipe,
                    onOpenFridge: widget.onOpenFridge,
                    onAddToShopping: widget.onCreateTask != null
                        ? _openShoppingSheet
                        : null,
                    onAddToMealPlan: _addToMealPlan,
                    onSaveRecipe: (suggestion) => unawaited(
                      _controller.send(
                        'Tạo bản nháp công thức chi tiết để lưu món ${suggestion.name}',
                      ),
                    ),
                    onConfirmAction: _confirmAction,
                  ),
          ),
          ChatComposer(controller: _controller),
        ],
      ),
    };
  }

  Widget _title(TextTheme textTheme) {
    final name = widget.familyName?.trim();
    if (!_controller.hasActiveFamily || name == null || name.isEmpty) {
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

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: _title(textTheme),
          actions: [
            if (_controller.hasActiveFamily &&
                _controller.consent == ConsentState.granted) ...[
              IconButton(
                onPressed: _openConversations,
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
                  minimumSize: const Size(
                    AppTouchTarget.min,
                    AppTouchTarget.min,
                  ),
                ),
                itemBuilder: (_) => <PopupMenuEntry<void>>[
                  PopupMenuItem<void>(
                    onTap: _controller.startNew,
                    child: Row(
                      children: [
                        const ExcludeSemantics(
                          child: Icon(
                            Icons.add_comment_outlined,
                            size: AppIconSize.md,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'Cuộc trò chuyện mới',
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem<void>(
                    onTap: _confirmRevoke,
                    child: Row(
                      children: [
                        const ExcludeSemantics(
                          child: Icon(
                            Icons.link_off_outlined,
                            size: AppIconSize.md,
                            color: AppColors.danger,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'Ngừng chia sẻ dữ liệu với AI',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        body: SafeArea(child: _body()),
      ),
    );
  }
}
