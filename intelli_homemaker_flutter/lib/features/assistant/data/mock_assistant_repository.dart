import '../../meal_plan/domain/meal_type.dart';
import '../../settings/domain/recipe_ingredient.dart';
import '../domain/assistant_failure.dart';
import '../domain/chat_message.dart';
import '../domain/fridge_proposal.dart';
import '../domain/quota_status.dart';
import 'assistant_repository.dart';

class _MockConversation {
  _MockConversation({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.order,
    required this.messages,
  });

  final String id;
  final String title;
  DateTime updatedAt;
  int order;
  final List<ChatMessage> messages;
}

/// Bản giả dùng khi không có server và trong test.
class MockAssistantRepository implements AssistantRepository {
  MockAssistantRepository({this.consented = false, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  bool consented;
  final DateTime Function() _now;

  static const int _dailyLimit = 20;
  static const int _maxTitleLength = 60;
  int _used = 0;
  int _nextId = 1;
  int _nextOrder = 0;
  bool _allowUnsavedMealPlan = false;
  final Map<String, _MockConversation> _conversations = {};

  QuotaStatus get _quota =>
      QuotaStatus(dailyLimit: _dailyLimit, remaining: _dailyLimit - _used);

  @override
  Future<QuotaStatus> getQuota() async => _quota;

  @override
  bool hasActiveFamily = true;

  /// Đổi giá trị này để giả lập đổi gia đình đang dùng.
  String familyId = 'mock-family';

  /// Các món đã thêm vào lịch, dạng `gia đình|ngày|bữa|công thức`.
  final Set<String> plannedMeals = {};

  @override
  String? get activeFamilyId => hasActiveFamily ? familyId : null;

  @override
  Future<bool> getConsentStatus() async => consented;

  @override
  Future<void> giveConsent() async => consented = true;

  @override
  Future<void> revokeConsent() async {
    consented = false;
    _conversations.clear();
  }

  static const List<FridgeFood> _foods = [
    (id: 'mock-food', name: 'Thịt heo'),
    (id: 'mock-egg', name: 'Trứng gà'),
    (id: 'mock-tomato', name: 'Cà chua'),
  ];

  @override
  Future<List<FridgeFood>> searchFoods(String query) async => [
    for (final food in _foods)
      if (food.name.toLowerCase().contains(query.toLowerCase())) food,
  ];

  @override
  Future<FridgeApplyResult> applyFridgeChanges(FridgeProposal proposal) async {
    final sendable = proposal.sendableLines;
    return FridgeApplyResult(
      addedCount: sendable.where((l) => l.kind == FridgeLineKind.add).length,
      deductedCount: sendable
          .where((l) => l.kind == FridgeLineKind.deduct)
          .length,
      updatedCount: sendable
          .where((l) => l.kind == FridgeLineKind.update)
          .length,
      removedCount: sendable
          .where((l) => l.kind == FridgeLineKind.delete)
          .length,
    );
  }

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) async {
    if (_quota.isExhausted) {
      throw AssistantFailure(AssistantFailureKind.quotaExceeded, _quota.line);
    }
    _MockConversation? existing;
    if (conversationId != null) {
      existing = _conversations[conversationId];
      if (existing == null) {
        throw const AssistantFailure(
          AssistantFailureKind.conversationNotFound,
          AssistantFailure.conversationNotFoundMessage,
        );
      }
    }

    _used++;
    final lower = question.toLowerCase();
    final proposal = lower.contains('mua')
        ? FridgeProposal(
            familyGroupId: 'mock-family',
            applyKey: 'mock-key-$_used',
            units: const FridgeUnits({
              'mock-unit': FridgeUnit(baseUnitId: 'mock-unit', name: 'kg'),
            }),
            lines: [
              FridgeProposalLine(
                name: 'Thịt heo',
                foodItemId: 'mock-food',
                quantity: 1,
                unitId: 'mock-unit',
                unitName: 'kg',
              ),
            ],
          )
        : null;
    final wantsRecipeDraft =
        lower.contains('bản nháp công thức') || lower.contains('lưu món');
    final actions = wantsRecipeDraft
        ? [
            AssistantActionView(
              kind: AssistantActionKind.createRecipe,
              meal: const MealSuggestionView(name: 'Trứng chiên hành'),
              recipeDraft: const AssistantRecipeDraft(
                name: 'Trứng chiên hành',
                description: 'Món ăn nhanh gọn, thơm béo.',
                mealType: 'breakfast',
                prepTimeMinutes: 10,
                servings: 2,
                ingredients: [
                  RecipeIngredient(
                    foodItemId: 'mock-egg',
                    name: 'Trứng gà',
                    quantity: 3,
                    measuringUnitId: 'mock-unit-qua',
                    unitName: 'quả',
                  ),
                ],
                unmatchedIngredients: ['Hành lá'],
                steps: [
                  'Đánh tan trứng với gia vị và hành lá thái nhỏ.',
                  'Đun nóng chảo dầu, đổ trứng vào chiên vàng hai mặt.',
                ],
              ),
            ),
          ]
        : const <AssistantActionView>[];
    final suggestions =
        proposal == null && !wantsRecipeDraft && lower.contains('nấu')
        ? const [
            MealSuggestionView(
              recipeId: 'mock-recipe',
              name: 'Canh chua cá',
              reason: 'Dùng cá trước khi hết hạn.',
              useSoon: ['Cá basa'],
              have: ['Cá basa', 'Cà chua'],
              missing: ['Dứa'],
              missingItems: [
                MissingItemView(
                  foodItemId: 'mock-food-dua',
                  name: 'Dứa',
                  quantity: 0.5,
                  unitId: 'mock-unit-qua',
                  unitName: 'quả',
                ),
              ],
            ),
            MealSuggestionView(
              name: 'Trứng chiên hành',
              reason: 'Nhanh và dễ làm.',
              have: ['Trứng', 'Hành lá'],
            ),
          ]
        : const <MealSuggestionView>[];
    final replyText = proposal != null
        ? 'Bạn xem thẻ rồi xác nhận nhé.'
        : actions.isNotEmpty
        ? 'Mình đã soạn bản nháp công thức, bạn kiểm tra rồi lưu nhé.'
        : suggestions.isEmpty
        ? 'Đây là câu trả lời mẫu khi chưa kết nối máy chủ.'
        : 'Bạn thử Canh chua cá hoặc Trứng chiên hành nhé.';

    final now = _now();
    final order = ++_nextOrder;
    final _MockConversation target;
    if (existing != null) {
      target = existing;
    } else {
      final id = 'mock-conv-${_nextId++}';
      target = _conversations[id] = _MockConversation(
        id: id,
        title: _cutTitle(question),
        updatedAt: now,
        order: order,
        messages: [],
      );
    }
    target
      ..updatedAt = now
      ..order = order
      ..messages.addAll([
        ChatMessage(role: ChatRole.user, text: question.trim()),
        ChatMessage(
          role: ChatRole.assistant,
          text: replyText,
          suggestions: suggestions,
        ),
      ]);

    return AssistantAnswer(
      text: replyText,
      quota: _quota,
      suggestions: suggestions,
      fridgeProposal: proposal,
      actions: actions,
      conversationId: target.id,
    );
  }

  @override
  Future<List<ConversationSummary>> listConversations() async {
    final sorted = _conversations.values.toList()
      ..sort((a, b) {
        final byTime = b.updatedAt.compareTo(a.updatedAt);
        if (byTime != 0) return byTime;
        return b.order.compareTo(a.order);
      });
    return [
      for (final c in sorted)
        ConversationSummary(id: c.id, title: c.title, updatedAt: c.updatedAt),
    ];
  }

  @override
  Future<ConversationDetail> loadConversation(String id) async {
    final conv = _conversations[id];
    if (conv == null) {
      throw const AssistantFailure(
        AssistantFailureKind.conversationNotFound,
        AssistantFailure.conversationNotFoundMessage,
      );
    }
    return ConversationDetail(
      id: conv.id,
      title: conv.title,
      messages: [
        for (final m in conv.messages)
          ChatMessage(
            role: m.role,
            text: m.text,
            suggestions: m.suggestions,
            allergyApplied: m.allergyApplied,
          ),
      ],
    );
  }

  @override
  Future<void> deleteConversation(String id) async {
    if (_conversations.remove(id) == null) {
      throw const AssistantFailure(
        AssistantFailureKind.conversationNotFound,
        AssistantFailure.conversationNotFoundMessage,
      );
    }
  }

  static String _cutTitle(String text) {
    final singleLine = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    final runes = singleLine.runes;
    if (runes.length <= _maxTitleLength) return singleLine;
    return '${String.fromCharCodes(runes.take(_maxTitleLength - 1))}…';
  }

  @override
  Future<MealPlanAddResult> addRecipeToMealPlan({
    required String familyGroupId,
    String? recipeId,
    required String recipeName,
    required DateTime date,
    required MealType mealType,
  }) async {
    final day = '${date.year}-${date.month}-${date.day}';
    final mealKey = recipeId ?? 'unsaved:${recipeName.trim().toLowerCase()}';
    final key = '$familyGroupId|$day|${mealType.name}|$mealKey';
    return plannedMeals.add(key)
        ? MealPlanAddResult.added
        : MealPlanAddResult.alreadyPlanned;
  }

  @override
  Future<void> updateMealPlanEntry({
    required String familyGroupId,
    required String entryId,
    required DateTime date,
    MealType? mealType,
    String? recipeId,
    String? dishName,
    bool isUnsavedMeal = false,
  }) async {
    final day = '${date.year}-${date.month}-${date.day}';
    final mealKey = recipeId ?? 'unsaved:${(dishName ?? entryId).trim()}';
    plannedMeals.add(
      '$familyGroupId|$day|${mealType?.name ?? 'meal'}|$mealKey',
    );
  }

  @override
  Future<void> deleteMealPlanEntry({
    required String familyGroupId,
    required String entryId,
  }) async {}

  @override
  Future<bool> getAllowUnsavedMealPlan() async => _allowUnsavedMealPlan;

  @override
  Future<bool> updateAllowUnsavedMealPlan(bool allow) async {
    _allowUnsavedMealPlan = allow;
    return _allowUnsavedMealPlan;
  }
}
