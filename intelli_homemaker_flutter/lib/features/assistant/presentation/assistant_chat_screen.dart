import 'dart:async';

import 'package:flutter/material.dart';

import '../../../shared/widgets/empty_state_view.dart';
import '../application/action_proposal_controller.dart';
import '../application/assistant_controller.dart';
import '../application/fridge_proposal_controller.dart';
import '../application/assistant_recipe_actions.dart';
import '../application/assistant_task_actions.dart';
import '../data/assistant_repositories.dart';
import '../domain/chat_message.dart';
import 'actions/action_proposal_registry.dart';
import 'assistant_conversations_screen.dart';
import 'widgets/assistant_chat_app_bar.dart';
import 'widgets/revoke_consent_dialog.dart';
import '../domain/assistant_failure.dart';
import 'widgets/add_to_meal_plan_sheet.dart';
import 'widgets/assistant_loading_view.dart';
import 'widgets/day_choice_chips.dart';
import 'widgets/chat_composer.dart';
import 'widgets/chat_message_list.dart';
import 'widgets/consent_card.dart';
import 'widgets/meal_suggestion_card.dart';
import 'widgets/shopping_task_sheet.dart';

/// Màn chat với trợ lý bếp. Nhận đúng các nhóm dữ liệu nó dùng, không nhận cả
/// gói `AssistantRepositories`.
class AssistantChatScreen extends StatefulWidget {
  const AssistantChatScreen({
    super.key,
    required this.consents,
    required this.chat,
    required this.conversations,
    required this.fridge,
    required this.mealPlans,
    required this.activeFamilyId,
    required this.tasks,
    required this.recipes,
    required this.onOpenRecipe,
    required this.onOpenFridge,
    required this.onGoToFamily,
    required this.onFridgeChanged,
    required this.onMealPlanChanged,
    this.familyName,
  });

  final AssistantConsentRepository consents;
  final AssistantChatRepository chat;
  final AssistantConversationRepository conversations;
  final AssistantFridgeRepository fridge;
  final AssistantMealPlanRepository mealPlans;

  /// Id gia đình đang dùng trong app. Màn chat đọc một lần lúc mở để chốt
  /// gia đình của cuộc trò chuyện, rồi so lại mỗi lần hỏi hoặc ghi.
  final String? Function() activeFamilyId;

  final AssistantTaskActions tasks;
  final AssistantRecipeActions recipes;

  /// Mở công thức của một thẻ món. [BuildContext] là của màn chat.
  final Future<void> Function(BuildContext context, String recipeId)
  onOpenRecipe;

  /// Nút "Xem tủ lạnh" trên thẻ đã ghi xong.
  final VoidCallback onOpenFridge;

  final VoidCallback onGoToFamily;

  /// Tủ của gia đình này vừa được ghi từ chat.
  final void Function(String familyGroupId) onFridgeChanged;

  /// Gọi sau khi đã thêm, sửa hoặc xóa lịch ăn, để các màn khác tải lại.
  final VoidCallback onMealPlanChanged;

  /// Tên gia đình của cuộc trò chuyện, hiện dưới tiêu đề.
  final String? familyName;

  @override
  State<AssistantChatScreen> createState() => _AssistantChatScreenState();
}

class _AssistantChatScreenState extends State<AssistantChatScreen> {
  late final AssistantController _controller = AssistantController(
    consents: widget.consents,
    chat: widget.chat,
    conversations: widget.conversations,
    activeFamilyId: widget.activeFamilyId,
  );
  late final FridgeProposalController _fridge = FridgeProposalController(
    fridge: widget.fridge,
    hasNewerProposal: _controller.hasNewerProposal,
    onFridgeChanged: widget.onFridgeChanged,
  );
  late final ActionProposalController _actions = ActionProposalController(
    mealPlans: widget.mealPlans,
    familyGroupId: _controller.familyGroupId,
    isFamilyCurrent: () => _controller.isFamilyCurrent,
  );
  late final ActionProposalRegistry _registry = ActionProposalRegistry.standard(
    actions: _actions,
    mealPlans: widget.mealPlans,
    tasks: widget.tasks,
    recipes: widget.recipes,
    onMealPlanChanged: widget.onMealPlanChanged,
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
    _actions.dispose();
    _fridge.dispose();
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
    // Nơi nhận đã đổi thì vẫn chưa đồng ý: ở lại thẻ mới.
    if (mounted && _controller.consent == ConsentState.granted) {
      await _controller.resumeAfterConsent();
    }
  }

  Future<void> _confirmRevoke() async {
    if (!await confirmRevokeConsent(context)) return;
    if (!await _controller.revokeConsent() && mounted) _showSaveError();
  }

  Future<void> _openConversations() async {
    final result = await Navigator.of(context).push<ConversationPickerResult>(
      MaterialPageRoute<ConversationPickerResult>(
        builder: (_) => AssistantConversationsScreen(
          repository: widget.conversations,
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
      await widget.onOpenRecipe(context, recipeId);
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
      final outcome = await _actions.addToMealPlan(
        suggestion,
        date: slot.date,
        mealType: slot.mealType,
      );
      // Lịch ăn đã đổi thì báo trước, dù màn chat đã đóng.
      if (outcome == AddToMealPlanOutcome.added) widget.onMealPlanChanged();
      if (!mounted) return;
      final where =
          '${slot.mealType.label.toLowerCase()} '
          '${dayPhrase(slot.date, DateTime.now())}';
      switch (outcome) {
        case AddToMealPlanOutcome.added:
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

  void _confirmAction(AssistantActionView action) {
    final handler = _registry.handlerFor(action.kind);
    if (handler != null) unawaited(handler.confirm(context, action));
  }

  Future<bool?> _openShoppingSheet(
    MealSuggestionView suggestion, {
    DateTime? initialDueDate,
  }) => showShoppingTaskSheet(
    context,
    suggestion: suggestion,
    tasks: widget.tasks,
    isFamilyCurrent: () => _controller.isFamilyCurrent,
    initialDueDate: initialDueDate,
  );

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
        recipient: _controller.recipient,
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
                    fridge: _fridge,
                    registry: _registry,
                    onOpenRecipe: _openRecipe,
                    onOpenFridge: widget.onOpenFridge,
                    onAddToShopping: _openShoppingSheet,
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_controller, _fridge, _actions]),
      builder: (context, _) => Scaffold(
        appBar: AssistantChatAppBar(
          familyName: widget.familyName,
          hasActiveFamily: _controller.hasActiveFamily,
          consentGranted: _controller.consent == ConsentState.granted,
          onOpenConversations: _openConversations,
          onStartNew: _controller.startNew,
          onRevoke: _confirmRevoke,
        ),
        body: SafeArea(child: _body()),
      ),
    );
  }
}
