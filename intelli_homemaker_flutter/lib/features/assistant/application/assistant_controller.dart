import 'package:flutter/foundation.dart';

import '../../meal_plan/domain/meal_type.dart';
import '../data/assistant_repository.dart';
import '../domain/assistant_failure.dart';
import '../domain/chat_message.dart';
import '../domain/fridge_proposal.dart';
import '../domain/quota_status.dart';

enum ConsentState { loading, loadFailed, required, granted }

/// Kết quả bấm "Thêm vào lịch ăn" trên một thẻ món.
enum AddToMealPlanOutcome {
  added,
  alreadyPlanned,

  /// Món AI tự nghĩ, chưa có công thức trong app.
  noRecipe,

  /// Gia đình đang dùng đã đổi sau khi mở màn chat.
  familyChanged,
  failed,
}

/// Trạng thái một màn chat với trợ lý bếp, đồng bộ cuộc trò chuyện với máy chủ.
class AssistantController extends ChangeNotifier {
  /// Gia đình của màn chat được chốt ngay lúc tạo controller, tức lúc mở màn.
  AssistantController({required this._repository, this.onFridgeChanged})
    : familyGroupId = _repository.activeFamilyId;

  /// Gia đình mà mọi câu hỏi và thao tác của màn chat này thuộc về. `null`
  /// khi mở màn lúc chưa chọn gia đình.
  final String? familyGroupId;

  /// Gọi sau khi tủ của gia đình đó đã được ghi, kể cả khi đã rời màn chat.
  final void Function(String familyGroupId)? onFridgeChanged;

  static const int maxQuestionLength = 500;
  static const int _maxRecentRecipes = 5;
  static const String loadFailedMessage =
      'Không tải được cuộc trò chuyện. Thử lại nhé.';

  final AssistantRepository _repository;
  final List<ChatMessage> _messages = [];
  ConsentState _consent = ConsentState.loading;
  bool _isSending = false;
  bool _isLoadingConversation = false;
  bool _isDisposed = false;
  String? _conversationId;
  String? _notice;

  /// `null` khi chưa biết số lượt.
  QuotaStatus? _quota;

  /// Câu server gửi kèm khi hết lượt, chỉ dùng khi chưa biết [_quota].
  String? _quotaBlockedMessage;

  /// Tăng mỗi khi server trả lời về lượt, để bỏ kết quả `getQuota` cũ.
  int _answerSeq = 0;

  /// Tăng mỗi khi đổi hoặc xóa phiên trò chuyện để bỏ kết quả tải/hỏi cũ.
  int _conversationSeq = 0;

  bool get hasActiveFamily => familyGroupId != null;

  /// Gia đình đang dùng trong app vẫn là gia đình của màn chat.
  bool get isFamilyCurrent =>
      familyGroupId != null && familyGroupId == _repository.activeFamilyId;
  ConsentState get consent => _consent;
  bool get isSending => _isSending;
  bool get isLoadingConversation => _isLoadingConversation;
  String? get conversationId => _conversationId;
  String? get notice => _notice;
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  QuotaStatus? get quota => _quota;

  /// Hết lượt hoặc trợ lý đang tạm dừng.
  bool get isQuotaBlocked => switch (_quota) {
    final quota? => quota.isPaused || quota.isExhausted,
    null => _quotaBlockedMessage != null,
  };

  bool get canSend => !_isSending && !_isLoadingConversation && !isQuotaBlocked;

  /// Câu dưới ô nhập. `null` thì không hiện.
  String? get quotaLine => _quota?.line ?? _quotaBlockedMessage;

  void clearNotice() {
    if (_notice == null) return;
    _notice = null;
    _notify();
  }

  /// Lỗi ở đây không chặn việc hỏi: số lượt hiện lại sau câu trả lời.
  Future<void> loadQuota() async {
    if (!hasActiveFamily) return;
    final sentAt = _answerSeq;
    try {
      final quota = await _repository.getQuota();
      if (sentAt != _answerSeq) return;
      _quota = quota;
      _quotaBlockedMessage = null;
      _notify();
    } catch (_) {
      // Giữ số đang biết.
    }
  }

  Future<void> loadConsent() async {
    if (!hasActiveFamily) return;
    _consent = ConsentState.loading;
    _notify();
    try {
      _consent = await _repository.getConsentStatus()
          ? ConsentState.granted
          : ConsentState.required;
    } catch (_) {
      _consent = ConsentState.loadFailed;
    }
    _notify();
  }

  /// Mở một cuộc trò chuyện cụ thể, hoặc cuộc gần nhất của gia đình đang chọn
  /// khi [conversationId] là `null`. Nếu chưa có cuộc nào thì mở khung trống.
  Future<void> open({String? conversationId}) async {
    if (!hasActiveFamily) return;
    if (!isFamilyCurrent) {
      _notice = AssistantFailure.familyChangedMessage;
      _notify();
      return;
    }
    final seq = ++_conversationSeq;
    _isLoadingConversation = true;
    _isSending = false;
    _notice = null;
    _notify();
    try {
      String? targetId = conversationId;
      if (targetId == null) {
        final list = await _repository.listConversations();
        if (seq != _conversationSeq) return;
        if (list.isEmpty) {
          _conversationId = null;
          _messages.clear();
          return;
        }
        targetId = list.first.id;
      }

      final detail = await _repository.loadConversation(targetId);
      if (seq != _conversationSeq) return;
      _conversationId = detail.id;
      _messages
        ..clear()
        ..addAll(detail.messages);
    } on AssistantFailure catch (failure) {
      if (seq != _conversationSeq) return;
      if (failure.kind == AssistantFailureKind.conversationNotFound) {
        _conversationId = null;
        _messages.clear();
        _notice = failure.message;
      } else {
        _notice = loadFailedMessage;
      }
    } catch (_) {
      if (seq != _conversationSeq) return;
      _notice = loadFailedMessage;
    } finally {
      if (seq == _conversationSeq) {
        _isLoadingConversation = false;
        _notify();
      }
    }
  }

  void _resetConversation() {
    _conversationSeq++;
    _conversationId = null;
    _messages.clear();
    _isLoadingConversation = false;
    _isSending = false;
    _notice = null;
  }

  /// Bắt đầu một cuộc trò chuyện mới trống.
  void startNew() {
    _resetConversation();
    _notify();
  }

  /// `false` khi không lưu được sự đồng ý.
  Future<bool> giveConsent() async {
    try {
      await _repository.giveConsent();
    } catch (_) {
      return false;
    }
    _consent = ConsentState.granted;
    _notify();
    return true;
  }

  /// `false` khi không rút lại được.
  Future<bool> revokeConsent() async {
    try {
      await _repository.revokeConsent();
    } catch (_) {
      return false;
    }
    _consent = ConsentState.required;
    _resetConversation();
    _notify();
    return true;
  }

  static bool isValidQuestion(String text) {
    final length = text.trim().runes.length;
    return length > 0 && length <= maxQuestionLength;
  }

  /// Gửi câu hỏi mới. `false` khi không gửi (đang bận, hết lượt hoặc câu
  /// không hợp lệ).
  Future<bool> send(String text) async {
    if (!canSend || !isValidQuestion(text)) return false;
    await _ask(ChatMessage(role: ChatRole.user, text: text.trim()));
    return true;
  }

  /// Gửi lại một câu hỏi bị lỗi, không để nó xuất hiện hai lần.
  Future<void> retry(ChatMessage message) async {
    if (!canSend || !message.canRetry || !_messages.remove(message)) return;
    await _ask(ChatMessage(role: ChatRole.user, text: message.text));
  }

  Future<void> _ask(ChatMessage question) async {
    final seq = _conversationSeq;
    final recentRecipeIds = _recentRecipeIds();
    _messages.add(question);
    if (!isFamilyCurrent) {
      // Không hỏi gia đình mới trong cuộc trò chuyện của gia đình cũ.
      question
        ..error = AssistantFailure.familyChangedMessage
        ..canRetry = false;
      _notify();
      return;
    }
    _isSending = true;
    _notify();
    try {
      final reply = await _repository.ask(
        conversationId: _conversationId,
        question: question.text,
        recentRecipeIds: recentRecipeIds,
      );
      _answerSeq++;
      _quota = reply.quota ?? _quota;
      if (seq != _conversationSeq) {
        if (reply.quota != null) _notify();
        return;
      }
      if (reply.conversationId != null) {
        _conversationId = reply.conversationId;
      }
      // Chỉ thẻ mới nhất xác nhận được.
      if (reply.fridgeProposal != null) {
        for (final message in _messages) {
          final old = message.fridgeProposal;
          if (old != null && old.isEditing) {
            old.status = FridgeProposalStatus.superseded;
          }
        }
      }
      _messages.add(
        ChatMessage(
          role: ChatRole.assistant,
          text: reply.text,
          suggestions: reply.suggestions,
          allergyApplied: reply.allergyApplied,
          fridgeProposal: reply.fridgeProposal,
          actions: reply.actions,
        ),
      );
    } on AssistantFailure catch (failure) {
      if (seq != _conversationSeq) return;
      if (failure.kind == AssistantFailureKind.conversationNotFound) {
        _conversationId = null;
        _messages.clear();
        _notice = failure.message;
      } else {
        question.error = failure.message;
        question.canRetry =
            failure.kind == AssistantFailureKind.unavailable ||
            failure.kind == AssistantFailureKind.consentRequired;
        if (failure.kind == AssistantFailureKind.consentRequired) {
          _consent = ConsentState.required;
        }
        if (failure.kind == AssistantFailureKind.quotaExceeded) {
          _markExhausted(failure.message);
        }
      }
    } catch (_) {
      if (seq != _conversationSeq) return;
      question
        ..error = AssistantFailure.unavailableMessage
        ..canRetry = true;
    } finally {
      if (seq == _conversationSeq) {
        _isSending = false;
        _notify();
      }
    }
  }

  void removeProposalLine(FridgeProposal proposal, FridgeProposalLine line) {
    if (!proposal.isEditing) return;
    proposal
      ..lines.remove(line)
      ..failedLines.remove(line)
      ..error = null;
    _notify();
  }

  /// Áp [change] lên một dòng của thẻ còn sửa được.
  void editLine(
    FridgeProposal proposal,
    FridgeProposalLine line,
    VoidCallback change,
  ) {
    if (!proposal.isEditing) return;
    change();
    proposal
      ..failedLines.remove(line)
      ..error = null;
    _notify();
  }

  Future<List<FridgeFood>> searchFoods(String query) =>
      _repository.searchFoods(query);

  /// Đổi dòng tủ bắt đầu trừ.
  void selectStockRow(
    FridgeProposal proposal,
    FridgeProposalLine line,
    String rowId,
  ) => editLine(proposal, line, () => line.fridgeItemId = rowId);

  void dismissProposal(FridgeProposal proposal) {
    if (!proposal.isEditing) return;
    proposal.status = FridgeProposalStatus.dismissed;
    _notify();
  }

  /// Ghi vào tủ. Trạng thái `sending` chặn việc bấm hai lần.
  Future<void> confirmProposal(FridgeProposal proposal) async {
    if (!proposal.canConfirm) return;
    final sent = proposal.sendableLines;
    proposal
      ..failedLines.clear()
      ..status = FridgeProposalStatus.sending
      ..error = null;
    _notify();
    try {
      proposal.result = await _repository.applyFridgeChanges(proposal);
      proposal.status = FridgeProposalStatus.applied;
      onFridgeChanged?.call(proposal.familyGroupId);
    } on FridgeApplyFailure catch (failure) {
      proposal
        ..failedLines.addAll([
          for (final index in failure.lineIndexes)
            if (index >= 0 && index < sent.length) sent[index],
        ])
        ..status = _statusAfterFailure(proposal)
        ..error = failure.message;
    } catch (_) {
      proposal
        ..status = _statusAfterFailure(proposal)
        ..error = FridgeApplyFailure.retryMessage;
    }
    _notify();
  }

  /// Trong lúc chờ server mà đã có thẻ mới hơn thì thẻ này không mở lại.
  FridgeProposalStatus _statusAfterFailure(FridgeProposal proposal) {
    final cards = [for (final message in _messages) ?message.fridgeProposal];
    final index = cards.indexOf(proposal);
    return index >= 0 && index < cards.length - 1
        ? FridgeProposalStatus.superseded
        : FridgeProposalStatus.editing;
  }

  /// Thêm món của [suggestion] vào lịch ăn của gia đình màn chat. Không gọi
  /// AI nên không tốn lượt hỏi.
  Future<AddToMealPlanOutcome> addToMealPlan(
    MealSuggestionView suggestion, {
    required DateTime date,
    required MealType mealType,
    bool allowUnsaved = false,
  }) async {
    final recipeId = suggestion.recipeId;
    if (!allowUnsaved && recipeId == null) return AddToMealPlanOutcome.noRecipe;
    final familyId = familyGroupId;
    if (familyId == null || !isFamilyCurrent) {
      return AddToMealPlanOutcome.familyChanged;
    }
    try {
      final result = await _repository.addRecipeToMealPlan(
        familyGroupId: familyId,
        recipeId: recipeId,
        recipeName: suggestion.name,
        date: date,
        mealType: mealType,
      );
      return switch (result) {
        MealPlanAddResult.added => AddToMealPlanOutcome.added,
        MealPlanAddResult.alreadyPlanned => AddToMealPlanOutcome.alreadyPlanned,
      };
    } catch (_) {
      return AddToMealPlanOutcome.failed;
    }
  }

  /// Thực thi các đề xuất thao tác lịch ăn (`addToMealPlan`, `updateMealPlan`,
  /// `deleteMealPlan`) sau khi người dùng bấm xác nhận.
  Future<({bool done, String message})> confirmMealPlanAction(
    AssistantActionView action,
  ) async {
    if (action.status == ActionStatus.working ||
        action.status == ActionStatus.done) {
      return (done: false, message: '');
    }

    switch (action.kind) {
      case AssistantActionKind.addToMealPlan:
        final date = action.date;
        if (date == null) {
          return _failAction(action, AssistantFailure.mealPlanFailedMessage);
        }
        action
          ..status = ActionStatus.working
          ..note = null;
        _notify();
        final outcome = await addToMealPlan(
          action.meal,
          date: date,
          mealType: action.mealType ?? MealType.lunch,
          allowUnsaved: action.isUnsavedMeal,
        );
        final (done, message) = switch (outcome) {
          AddToMealPlanOutcome.added => (true, 'Đã thêm vào lịch ăn.'),
          AddToMealPlanOutcome.alreadyPlanned => (
            true,
            'Món này đã có trong lịch ăn.',
          ),
          AddToMealPlanOutcome.noRecipe => (
            false,
            'Món này chưa có công thức để thêm vào lịch ăn.',
          ),
          AddToMealPlanOutcome.familyChanged => (
            false,
            AssistantFailure.familyChangedMessage,
          ),
          AddToMealPlanOutcome.failed => (
            false,
            AssistantFailure.mealPlanFailedMessage,
          ),
        };
        action
          ..status = done ? ActionStatus.done : ActionStatus.failed
          ..note = message;
        _notify();
        return (done: done, message: message);

      case AssistantActionKind.updateMealPlan:
        final entryId = action.targetId;
        final date = action.date;
        if (entryId == null || date == null) {
          return _failAction(
            action,
            AssistantFailure.mealPlanUpdateFailedMessage,
          );
        }
        return _runConfirmedAction(
          action,
          fallbackErrorMessage: AssistantFailure.mealPlanUpdateFailedMessage,
          execute: (familyId) async {
            await _repository.updateMealPlanEntry(
              familyGroupId: familyId,
              entryId: entryId,
              date: date,
              mealType: action.mealType,
              recipeId: action.meal.recipeId,
              dishName: action.meal.name,
              isUnsavedMeal: action.isUnsavedMeal,
            );
            return 'Đã cập nhật lịch ăn.';
          },
        );

      case AssistantActionKind.deleteMealPlan:
        final entryId = action.targetId;
        if (entryId == null) {
          return _failAction(
            action,
            AssistantFailure.mealPlanDeleteFailedMessage,
          );
        }
        return _runConfirmedAction(
          action,
          fallbackErrorMessage: AssistantFailure.mealPlanDeleteFailedMessage,
          execute: (familyId) async {
            await _repository.deleteMealPlanEntry(
              familyGroupId: familyId,
              entryId: entryId,
            );
            return 'Đã xóa lịch ăn.';
          },
        );

      case AssistantActionKind.createShoppingTask:
      case AssistantActionKind.createFamilyTask:
      case AssistantActionKind.updateTask:
      case AssistantActionKind.deleteTask:
      case AssistantActionKind.createRecipe:
      case AssistantActionKind.updateRecipe:
      case AssistantActionKind.deleteRecipe:
        return (done: false, message: '');
    }
  }

  /// Thực thi đề xuất cập nhật công việc sau khi người dùng xác nhận.
  Future<({bool done, String message})> confirmUpdateTaskAction(
    AssistantActionView action,
    Future<void> Function(AssistantActionView action) onUpdateTask,
  ) {
    if (action.kind != AssistantActionKind.updateTask ||
        action.targetId == null) {
      return Future.value((done: false, message: ''));
    }
    return _runConfirmedAction(
      action,
      fallbackErrorMessage: AssistantFailure.taskUpdateFailedMessage,
      execute: (_) async {
        await onUpdateTask(action);
        return action.isCompleted == true
            ? 'Đã đánh dấu hoàn thành.'
            : 'Đã cập nhật công việc.';
      },
    );
  }

  /// Thực thi đề xuất xóa công việc sau khi người dùng xác nhận trong hộp thoại.
  Future<({bool done, String message})> confirmDeleteTaskAction(
    AssistantActionView action,
    Future<void> Function(String taskId) onDeleteTask,
  ) {
    final targetId = action.targetId;
    if (action.kind != AssistantActionKind.deleteTask || targetId == null) {
      return Future.value((done: false, message: ''));
    }
    return _runConfirmedAction(
      action,
      fallbackErrorMessage: AssistantFailure.taskDeleteFailedMessage,
      execute: (_) async {
        await onDeleteTask(targetId);
        return 'Đã xóa công việc.';
      },
    );
  }

  /// Thực thi đề xuất tạo công thức mới sau khi người dùng xác nhận trong sheet.
  Future<({bool done, String message})> confirmCreateRecipeAction(
    AssistantActionView action,
    Future<void> Function() onCreateRecipe,
  ) {
    if (action.kind != AssistantActionKind.createRecipe) {
      return Future.value((done: false, message: ''));
    }
    return _runConfirmedAction(
      action,
      fallbackErrorMessage: AssistantFailure.recipeCreateFailedMessage,
      execute: (_) async {
        await onCreateRecipe();
        return 'Đã lưu công thức.';
      },
    );
  }

  /// Thực thi đề xuất cập nhật công thức sau khi người dùng xác nhận trong sheet.
  Future<({bool done, String message})> confirmUpdateRecipeAction(
    AssistantActionView action,
    Future<void> Function(String recipeId) onUpdateRecipe,
  ) {
    final targetId = action.targetId;
    if (action.kind != AssistantActionKind.updateRecipe || targetId == null) {
      return Future.value((done: false, message: ''));
    }
    return _runConfirmedAction(
      action,
      fallbackErrorMessage: AssistantFailure.recipeUpdateFailedMessage,
      execute: (_) async {
        await onUpdateRecipe(targetId);
        return 'Đã cập nhật công thức.';
      },
    );
  }

  /// Thực thi đề xuất xóa công thức sau khi người dùng xác nhận trong hộp thoại.
  Future<({bool done, String message})> confirmDeleteRecipeAction(
    AssistantActionView action,
    Future<void> Function(String recipeId) onDeleteRecipe,
  ) {
    final targetId = action.targetId;
    if (action.kind != AssistantActionKind.deleteRecipe || targetId == null) {
      return Future.value((done: false, message: ''));
    }
    return _runConfirmedAction(
      action,
      fallbackErrorMessage: AssistantFailure.recipeDeleteFailedMessage,
      execute: (_) async {
        await onDeleteRecipe(targetId);
        return 'Đã xóa công thức.';
      },
    );
  }

  Future<({bool done, String message})> _runConfirmedAction(
    AssistantActionView action, {
    required Future<String> Function(String familyId) execute,
    required String fallbackErrorMessage,
  }) async {
    if (action.status == ActionStatus.working ||
        action.status == ActionStatus.done) {
      return (done: false, message: '');
    }
    final familyId = familyGroupId;
    if (familyId == null || !isFamilyCurrent) {
      return _failAction(action, AssistantFailure.familyChangedMessage);
    }
    action
      ..status = ActionStatus.working
      ..note = null;
    _notify();
    try {
      final successNote = await execute(familyId);
      action
        ..status = ActionStatus.done
        ..note = successNote;
      _notify();
      return (done: true, message: successNote);
    } on AssistantFailure catch (failure) {
      return _failAction(action, failure.message);
    } catch (_) {
      return _failAction(action, fallbackErrorMessage);
    }
  }

  ({bool done, String message}) _failAction(
    AssistantActionView action,
    String message,
  ) {
    action
      ..status = ActionStatus.failed
      ..note = message;
    _notify();
    return (done: false, message: message);
  }

  /// Đánh dấu một đề xuất đã xong ở nơi khác (ví dụ sheet đi chợ / việc nhà).
  void markActionDone(AssistantActionView action, String note) {
    action
      ..status = ActionStatus.done
      ..note = note;
    _notify();
  }

  /// Đánh dấu một đề xuất thất bại (ví dụ khi đã đổi gia đình).
  void markActionFailed(AssistantActionView action, String note) {
    _failAction(action, note);
  }

  void _markExhausted(String message) {
    _answerSeq++;
    final known = _quota;
    if (known == null) {
      _quotaBlockedMessage = message;
    } else {
      _quota = QuotaStatus(dailyLimit: known.dailyLimit, remaining: 0);
    }
  }

  /// Công thức của các thẻ món đang hiện, mới nhất trước, để trợ lý hiểu
  /// "món bạn gợi ý".
  List<String> _recentRecipeIds() => {
    for (final message in _messages.reversed)
      for (final suggestion in message.suggestions) ?suggestion.recipeId,
  }.take(_maxRecentRecipes).toList();

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
