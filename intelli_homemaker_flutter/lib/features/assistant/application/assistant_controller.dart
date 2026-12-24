import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/assistant_chat_repository.dart';
import '../data/assistant_consent_repository.dart';
import '../data/assistant_conversation_repository.dart';
import '../domain/assistant_failure.dart';
import '../domain/chat_message.dart';
import '../domain/consent_status.dart';
import '../domain/fridge_proposal.dart';
import '../domain/quota_status.dart';

enum ConsentState { loading, loadFailed, required, granted }

/// Trạng thái một màn chat với trợ lý bếp: đồng ý, tin nhắn, cuộc trò chuyện
/// và lượt hỏi, đồng bộ với máy chủ. Thẻ tủ lạnh và các đề xuất do
/// `FridgeProposalController` và `ActionProposalController` giữ.
class AssistantController extends ChangeNotifier {
  /// Gia đình của màn chat được chốt ngay lúc tạo controller, tức lúc mở màn.
  AssistantController({
    required this._consents,
    required this._chat,
    required this._conversations,
    required this._activeFamilyId,
  }) : familyGroupId = _activeFamilyId();

  /// Gia đình mà mọi câu hỏi và thao tác của màn chat này thuộc về. `null`
  /// khi mở màn lúc chưa chọn gia đình.
  final String? familyGroupId;

  static const int maxQuestionLength = 500;
  static const int _maxRecentRecipes = 5;
  static const String loadFailedMessage =
      'Không tải được cuộc trò chuyện. Thử lại nhé.';

  final AssistantConsentRepository _consents;
  final AssistantChatRepository _chat;
  final AssistantConversationRepository _conversations;
  final String? Function() _activeFamilyId;
  final List<ChatMessage> _messages = [];
  ConsentState _consent = ConsentState.loading;
  AssistantRecipient _recipient = AssistantRecipient.gemini;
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
      familyGroupId != null && familyGroupId == _activeFamilyId();
  ConsentState get consent => _consent;

  /// Nơi nhận dữ liệu máy chủ đang cấu hình, để `ConsentCard` nêu đúng.
  AssistantRecipient get recipient => _recipient;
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

  /// Đã có thẻ tủ lạnh mới hơn [proposal] trong cuộc trò chuyện. Thẻ không
  /// còn trong danh sách thì trả `false`.
  bool hasNewerProposal(FridgeProposal proposal) {
    final cards = [for (final message in _messages) ?message.fridgeProposal];
    final index = cards.indexOf(proposal);
    return index >= 0 && index < cards.length - 1;
  }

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
      final quota = await _chat.getQuota();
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
      _applyConsent(await _consents.getConsentStatus());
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
        final list = await _conversations.listConversations();
        if (seq != _conversationSeq) return;
        if (list.isEmpty) {
          _conversationId = null;
          _messages.clear();
          return;
        }
        targetId = list.first.id;
      }

      final detail = await _conversations.loadConversation(targetId);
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

  /// Mở lại màn chat sau khi người dùng vừa đồng ý.
  ///
  /// Câu hỏi bị từ chối vì chưa đồng ý không có trong lịch sử ở máy chủ, nên
  /// được giữ lại ở đúng cuộc trò chuyện của nó để người dùng gửi lại.
  Future<void> resumeAfterConsent() async {
    final last = _messages.lastOrNull;
    if (last == null || !last.canRetry) return open();
    final id = _conversationId;
    // Cuộc mới chưa được lưu: không có gì để tải.
    if (id == null) return;
    final seq = _conversationSeq + 1;
    await open(conversationId: id);
    if (seq != _conversationSeq || _messages.contains(last)) return;
    _messages.add(last);
    _notify();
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

  void _applyConsent(ConsentStatus status) {
    _recipient = status.recipient;
    _consent = status.granted ? ConsentState.granted : ConsentState.required;
  }

  /// Tải lại nơi nhận mà không che màn chat. Lỗi thì giữ thẻ đang có.
  Future<void> _refreshConsent() async {
    try {
      _applyConsent(await _consents.getConsentStatus());
    } catch (_) {
      return;
    }
    _notify();
  }

  /// `false` khi không lưu được sự đồng ý. Nơi nhận đã đổi thì không lưu gì,
  /// thẻ được thay bằng thẻ mới kèm một câu báo, và kết quả là `true` vì
  /// việc này đã được xử lý.
  Future<bool> giveConsent() async {
    try {
      await _consents.giveConsent(_recipient.id);
    } on AssistantFailure catch (failure) {
      if (failure.kind != AssistantFailureKind.recipientChanged) return false;
      _notice = failure.message;
      await _refreshConsent();
      _notify();
      return true;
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
      await _consents.revokeConsent();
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
      final reply = await _chat.ask(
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
      _reloadQuotaAfterUnavailable(failure.kind);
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
          // Nơi nhận có thể đã đổi: lấy lại để thẻ nêu đúng.
          unawaited(_refreshConsent());
        }
        if (failure.kind == AssistantFailureKind.quotaExceeded) {
          _markExhausted(failure.message);
        }
      }
    } catch (_) {
      _reloadQuotaAfterUnavailable(AssistantFailureKind.unavailable);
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

  /// Sau lỗi kết nối hoặc lỗi AI, máy chủ có thể đã trả lại lượt (hoặc vẫn
  /// đang trả lời), nên đọc lại số lượt. Làm cả khi người dùng đã sang cuộc
  /// trò chuyện khác. Số này có thể cũ tới câu hỏi sau, và điều đó chấp nhận
  /// được.
  void _reloadQuotaAfterUnavailable(AssistantFailureKind kind) {
    if (kind == AssistantFailureKind.unavailable) unawaited(loadQuota());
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
