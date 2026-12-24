import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

/// `Client` giả giữ dữ liệu trong bộ nhớ, dùng cho test của lớp Serverpod
/// của trợ lý (spec 0008). Mỗi nhóm API được thêm vào khi có test cần tới.
class FakeMealPlanEntryEndpoint extends Fake
    implements protocol.EndpointMealPlanEntry {
  final List<protocol.MealPlanEntry> entries = [];
  int _nextId = 1;

  /// Khác `null` thì mọi lời gọi ném lỗi này.
  Object? error;

  /// Số lần `create`, `update`, `delete` đã chạy.
  int writes = 0;

  /// Các `limit` mà `listByFamily` đã nhận, theo thứ tự.
  final List<int?> listLimits = [];

  static protocol.UuidValue idOf(int n) => protocol.UuidValue.fromString(
    '018e0000-0000-7000-8000-${n.toString().padLeft(12, '0')}',
  );

  protocol.MealPlanEntry seed(protocol.MealPlanEntry entry) {
    final saved = entry.id == null
        ? entry.copyWith(id: idOf(_nextId++))
        : entry;
    entries.add(saved);
    return saved;
  }

  void _check() {
    final failure = error;
    if (failure != null) throw failure;
  }

  @override
  Future<List<protocol.MealPlanEntry>> listByFamily(
    protocol.UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    _check();
    listLimits.add(limit);
    final rows = [
      for (final e in entries)
        if (e.familyGroupId == familyGroupId) e,
    ];
    final start = offset ?? 0;
    if (start >= rows.length) return const [];
    final end = limit == null ? rows.length : (start + limit);
    return rows.sublist(start, end > rows.length ? rows.length : end);
  }

  @override
  Future<protocol.MealPlanEntry> getById(protocol.UuidValue id) async {
    _check();
    return entries.firstWhere((e) => e.id == id);
  }

  @override
  Future<protocol.MealPlanEntry> create(protocol.MealPlanEntry entry) async {
    _check();
    writes++;
    final saved = entry.copyWith(id: idOf(_nextId++));
    entries.add(saved);
    return saved;
  }

  @override
  Future<protocol.MealPlanEntry> update(protocol.MealPlanEntry entry) async {
    _check();
    writes++;
    final index = entries.indexWhere((e) => e.id == entry.id);
    if (index == -1) throw StateError('không có bản ghi');
    entries[index] = entry;
    return entry;
  }

  /// Các lần `applyChange` và `removeDish` đã nhận. Việc ghép món là của máy
  /// chủ, nên bản giả chỉ ghi lại lời gọi.
  final List<protocol.MealPlanChange> changes = [];
  final List<({protocol.UuidValue entryId, protocol.MealDishRef dish})>
  removedDishes = [];

  /// Giá trị `merged` mà `applyChange` trả về.
  bool mergedResult = false;

  @override
  Future<protocol.MealPlanChangeResult> applyChange(
    protocol.MealPlanChange change,
  ) async {
    _check();
    changes.add(change);
    return protocol.MealPlanChangeResult(merged: mergedResult);
  }

  @override
  Future<void> removeDish(
    protocol.UuidValue familyGroupId,
    protocol.UuidValue entryId,
    protocol.MealDishRef dish,
  ) async {
    _check();
    removedDishes.add((entryId: entryId, dish: dish));
  }

  @override
  Future<bool> delete(protocol.UuidValue id) async {
    _check();
    writes++;
    final before = entries.length;
    entries.removeWhere((e) => e.id == id);
    return entries.length < before;
  }
}

/// Một cuộc trò chuyện trong [FakeAssistantEndpoint].
class _FakeConversation {
  _FakeConversation(this.id, this.familyId, this.title, this.updatedAt);
  final protocol.UuidValue id;
  final protocol.UuidValue familyId;
  final String title;
  DateTime updatedAt;
  final List<protocol.AssistantConversationMessage> messages = [];
}

/// `AssistantEndpoint` giả giữ đồng ý, cài đặt, lượt hỏi và cuộc trò chuyện
/// trong bộ nhớ, đủ để chạy bộ test chung của spec 0008.
class FakeAssistantEndpoint extends Fake implements protocol.EndpointAssistant {
  static const int dailyLimit = 20;

  bool consented = false;

  /// Nơi nhận mà "máy chủ" đang cấu hình.
  protocol.AiRecipient recipient = protocol.AiRecipient(
    id: 'gemini',
    kind: protocol.AiRecipientKind.gemini,
  );
  bool allowUnsavedMealPlan = false;
  int used = 0;

  /// Khác `null` thì mọi lời gọi ném lỗi này.
  Object? error;

  /// Trả về cho lời gọi `ask` kế tiếp, nếu có. Dùng cho test cần câu trả lời có
  /// thẻ đề xuất.
  protocol.AssistantReply? nextReply;

  final Map<String, _FakeConversation> _conversations = {};
  int _nextId = 1;
  int _tick = 0;

  void _check() {
    final failure = error;
    if (failure != null) throw failure;
  }

  protocol.AssistantQuota get _quota => protocol.AssistantQuota(
    dailyLimit: dailyLimit,
    remaining: dailyLimit - used,
  );

  static protocol.AssistantException _exception(
    protocol.AssistantErrorCode code,
  ) => protocol.AssistantException(code: code, message: code.name);

  @override
  Future<protocol.AssistantConsentView> getConsentStatus() async {
    _check();
    return protocol.AssistantConsentView(
      granted: consented,
      recipient: recipient,
    );
  }

  @override
  Future<void> giveConsent(String recipientId) async {
    _check();
    if (recipientId != recipient.id) {
      throw _exception(protocol.AssistantErrorCode.recipientChanged);
    }
    consented = true;
  }

  @override
  Future<void> revokeConsent() async {
    _check();
    consented = false;
    _conversations.clear();
  }

  @override
  Future<protocol.AssistantSettingsView> getSettings() async {
    _check();
    return protocol.AssistantSettingsView(
      allowUnsavedMealPlan: allowUnsavedMealPlan,
    );
  }

  @override
  Future<protocol.AssistantSettingsView> updateSettings(
    bool allowUnsavedMealPlan,
  ) async {
    _check();
    this.allowUnsavedMealPlan = allowUnsavedMealPlan;
    return protocol.AssistantSettingsView(
      allowUnsavedMealPlan: allowUnsavedMealPlan,
    );
  }

  @override
  Future<protocol.AssistantQuota> getQuota() async {
    _check();
    return _quota;
  }

  @override
  Future<protocol.AssistantReply> ask(
    protocol.UuidValue familyGroupId,
    protocol.UuidValue? conversationId,
    String question, {
    List<protocol.UuidValue>? recentRecipeIds,
  }) async {
    _check();
    final scripted = nextReply;
    if (scripted != null) {
      nextReply = null;
      return scripted;
    }
    if (used >= dailyLimit) {
      throw _exception(protocol.AssistantErrorCode.quotaExceeded);
    }
    _FakeConversation? target;
    if (conversationId != null) {
      target = _conversations[conversationId.uuid];
      if (target == null) {
        throw _exception(protocol.AssistantErrorCode.conversationNotFound);
      }
    }
    used++;
    final now = DateTime.utc(2026, 1, 1).add(Duration(minutes: ++_tick));
    if (target == null) {
      final id = protocol.UuidValue.fromString(
        '018e0000-0000-7000-8000-${(_nextId++).toString().padLeft(12, '9')}',
      );
      target = _conversations[id.uuid] = _FakeConversation(
        id,
        familyGroupId,
        question,
        now,
      );
    }
    target.updatedAt = now;
    for (final entry in [
      (protocol.AssistantRole.user, question),
      (protocol.AssistantRole.assistant, 'Trả lời mẫu'),
    ]) {
      target.messages.add(
        protocol.AssistantConversationMessage(
          conversationId: target.id,
          role: entry.$1,
          text: entry.$2,
          suggestions: const [],
          allergyApplied: false,
          createdAt: now,
        ),
      );
    }
    return protocol.AssistantReply(
      text: 'Trả lời mẫu',
      suggestions: const [],
      allergyApplied: false,
      actions: const [],
      quota: _quota,
      conversationId: target.id,
    );
  }

  @override
  Future<List<protocol.AssistantConversationSummary>> listConversations(
    protocol.UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    _check();
    final rows = [
      for (final c in _conversations.values)
        if (c.familyId == familyGroupId) c,
    ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return [
      for (final c in rows)
        protocol.AssistantConversationSummary(
          id: c.id,
          title: c.title,
          updatedAt: c.updatedAt,
        ),
    ];
  }

  @override
  Future<protocol.AssistantConversationView> getConversation(
    protocol.UuidValue id,
  ) async {
    _check();
    final c = _conversations[id.uuid];
    if (c == null) {
      throw _exception(protocol.AssistantErrorCode.conversationNotFound);
    }
    return protocol.AssistantConversationView(
      id: c.id,
      title: c.title,
      messages: List.of(c.messages),
    );
  }

  @override
  Future<void> deleteConversation(protocol.UuidValue id) async {
    _check();
    if (_conversations.remove(id.uuid) == null) {
      throw _exception(protocol.AssistantErrorCode.conversationNotFound);
    }
  }
}

/// `FoodItemEndpoint` giả: tìm theo tên trong một danh sách cố định.
class FakeFoodItemEndpoint extends Fake implements protocol.EndpointFoodItem {
  Object? error;

  final List<protocol.FoodItem> foods = [
    protocol.FoodItem(
      id: protocol.UuidValue.fromString(
        '018e0000-0000-7000-8000-0000000000f1',
      ),
      name: 'Thịt heo',
    ),
    protocol.FoodItem(
      id: protocol.UuidValue.fromString(
        '018e0000-0000-7000-8000-0000000000f2',
      ),
      name: 'Trứng gà',
    ),
  ];

  @override
  Future<List<protocol.FoodItem>> search({
    String? query,
    int? limit,
    int? offset,
  }) async {
    final failure = error;
    if (failure != null) throw failure;
    final q = (query ?? '').toLowerCase();
    return [
      for (final food in foods)
        if (food.name.toLowerCase().contains(q)) food,
    ];
  }
}

/// `FridgeItemEndpoint` giả: ghi nhận lời gọi, hoặc ném [error].
class FakeFridgeItemEndpoint extends Fake
    implements protocol.EndpointFridgeItem {
  Object? error;

  @override
  Future<protocol.FridgeChangeResult> applyChanges(
    protocol.UuidValue familyGroupId,
    protocol.UuidValue applyKey,
    List<protocol.FridgeChangeInput> lines,
  ) async {
    final failure = error;
    if (failure != null) throw failure;
    return protocol.FridgeChangeResult(
      addedCount: lines.length,
      deductedCount: 0,
      removedCount: 0,
      updatedCount: 0,
      alreadyApplied: false,
    );
  }
}

/// `MeasuringUnitEndpoint` giả không có đơn vị nào.
class FakeMeasuringUnitEndpoint extends Fake
    implements protocol.EndpointMeasuringUnit {
  @override
  Future<List<protocol.MeasuringUnit>> list({
    String? query,
    protocol.UuidValue? baseUnitId,
    int? limit,
    int? offset,
  }) async => const [];
}

class FakeClient extends Fake implements protocol.Client {
  FakeClient({
    FakeMealPlanEntryEndpoint? mealPlanEntry,
    FakeAssistantEndpoint? assistant,
    FakeFoodItemEndpoint? foodItem,
    FakeFridgeItemEndpoint? fridgeItem,
    FakeMeasuringUnitEndpoint? measuringUnit,
  }) : mealPlanEntry = mealPlanEntry ?? FakeMealPlanEntryEndpoint(),
       assistant = assistant ?? FakeAssistantEndpoint(),
       foodItem = foodItem ?? FakeFoodItemEndpoint(),
       fridgeItem = fridgeItem ?? FakeFridgeItemEndpoint(),
       measuringUnit = measuringUnit ?? FakeMeasuringUnitEndpoint();

  @override
  final FakeMealPlanEntryEndpoint mealPlanEntry;
  @override
  final FakeAssistantEndpoint assistant;
  @override
  final FakeFoodItemEndpoint foodItem;
  @override
  final FakeFridgeItemEndpoint fridgeItem;
  @override
  final FakeMeasuringUnitEndpoint measuringUnit;
}
