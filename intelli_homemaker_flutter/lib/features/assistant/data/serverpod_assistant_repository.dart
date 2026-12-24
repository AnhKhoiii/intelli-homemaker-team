import 'package:flutter/foundation.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../../client.dart' as app_client;
import '../../meal_plan/domain/meal_type.dart';
import '../../settings/domain/recipe_ingredient.dart';
import '../domain/assistant_failure.dart';
import '../domain/chat_message.dart';
import '../domain/fridge_proposal.dart';
import '../domain/quota_status.dart';
import 'assistant_repository.dart';

/// Trợ lý bếp kết nối Serverpod (`AssistantEndpoint`).
class ServerpodAssistantRepository implements AssistantRepository {
  ServerpodAssistantRepository({
    this.client,
    this.activeFamilyGroupIdProvider,
  });

  final protocol.Client? client;
  final protocol.UuidValue? Function()? activeFamilyGroupIdProvider;

  protocol.Client get _client => client ?? app_client.client;

  @override
  bool get hasActiveFamily => activeFamilyGroupIdProvider?.call() != null;

  @override
  String? get activeFamilyId => activeFamilyGroupIdProvider?.call()?.uuid;

  @override
  Future<bool> getConsentStatus() => _client.assistant.getConsentStatus();

  @override
  Future<void> giveConsent() => _client.assistant.giveConsent();

  @override
  Future<void> revokeConsent() => _client.assistant.revokeConsent();

  @override
  Future<bool> getAllowUnsavedMealPlan() => _guard(() async {
    final result = await _client.assistant.getSettings();
    return result.allowUnsavedMealPlan;
  });

  @override
  Future<bool> updateAllowUnsavedMealPlan(bool allow) => _guard(() async {
    final result = await _client.assistant.updateSettings(allow);
    return result.allowUnsavedMealPlan;
  });

  @override
  Future<QuotaStatus> getQuota() async =>
      _quotaStatus(await _client.assistant.getQuota());

  static QuotaStatus _quotaStatus(protocol.AssistantQuota quota) => QuotaStatus(
    dailyLimit: quota.dailyLimit,
    remaining: quota.remaining,
  );

  Future<FridgeProposal?> _proposal(
    protocol.FridgeChangeProposal? proposal,
  ) async {
    if (proposal == null) return null;
    return FridgeProposal(
      units: await _units(proposal),
      familyGroupId: proposal.familyGroupId.uuid,
      applyKey: const protocol.Uuid().v4(),
      recipeName: proposal.recipeName,
      missingFromFridge: proposal.missingFromFridge,
      lines: [
        for (final line in proposal.lines)
          FridgeProposalLine(
            kind: switch (line.kind) {
              protocol.FridgeChangeKind.add => FridgeLineKind.add,
              protocol.FridgeChangeKind.deduct => FridgeLineKind.deduct,
              protocol.FridgeChangeKind.update => FridgeLineKind.update,
              protocol.FridgeChangeKind.delete => FridgeLineKind.delete,
            },
            fridgeItemId: line.fridgeItemId?.uuid,
            stockRows: [
              for (final option in line.stockOptions)
                FridgeStockRow(
                  id: option.fridgeItemId.uuid,
                  quantity: option.quantity,
                  unitId: option.measuringUnit.id!.uuid,
                  unitName: option.measuringUnit.name,
                  expiry: option.expiry,
                ),
            ],
            name: line.foodItem?.name ?? line.rawName,
            foodItemId: line.foodItem?.id?.uuid,
            quantity: line.quantity,
            unitId: line.measuringUnit?.id?.uuid,
            unitName: line.measuringUnit?.name ?? line.rawUnit,
            expiry: line.expiry,
          ),
      ],
    );
  }

  /// Mọi đơn vị, để chọn và quy đổi trên thẻ. Tải hỏng thì dùng các đơn vị đi
  /// kèm đề xuất.
  Future<FridgeUnits> _units(protocol.FridgeChangeProposal proposal) async {
    final known = [
      for (final line in proposal.lines) ...[
        ?line.measuringUnit,
        for (final option in line.stockOptions) option.measuringUnit,
      ],
    ];
    try {
      known.addAll(await _client.measuringUnit.list(limit: 100));
    } catch (_) {
      // Server vẫn tự quy đổi khi ghi.
    }
    return FridgeUnits({
      for (final unit in known)
        unit.id!.uuid: FridgeUnit(
          baseUnitId: unit.baseUnitId.uuid,
          scaleFactor: unit.scaleFactor,
          name: unit.name,
        ),
    });
  }

  @override
  Future<List<FridgeFood>> searchFoods(String query) async => [
    for (final food in await _client.foodItem.search(query: query, limit: 8))
      (id: food.id!.uuid, name: food.name),
  ];

  @override
  Future<FridgeApplyResult> applyFridgeChanges(FridgeProposal proposal) async {
    try {
      final result = await _client.fridgeItem.applyChanges(
        protocol.UuidValue.fromString(proposal.familyGroupId),
        protocol.UuidValue.fromString(proposal.applyKey),
        [
          for (final line in proposal.sendableLines)
            protocol.FridgeChangeInput(
              kind: switch (line.kind) {
                FridgeLineKind.add => protocol.FridgeChangeKind.add,
                FridgeLineKind.deduct => protocol.FridgeChangeKind.deduct,
                FridgeLineKind.update => protocol.FridgeChangeKind.update,
                FridgeLineKind.delete => protocol.FridgeChangeKind.delete,
              },
              fridgeItemId: line.kind == FridgeLineKind.add
                  ? null
                  : protocol.UuidValue.fromString(line.fridgeItemId!),
              foodItemId: protocol.UuidValue.fromString(line.foodItemId!),
              quantity: line.kind == FridgeLineKind.delete
                  ? (line.quantity ?? 0)
                  : line.quantity!,
              measuringUnitId: protocol.UuidValue.fromString(
                line.unitId ??
                    proposal.units.byId.keys.firstOrNull ??
                    '00000000-0000-0000-0000-000000000000',
              ),
              expiry: line.expiry,
            ),
        ],
      );
      return FridgeApplyResult(
        addedCount: result.addedCount,
        deductedCount: result.deductedCount,
        removedCount: result.removedCount,
        updatedCount: result.updatedCount,
      );
    } on protocol.FridgeChangeException catch (e) {
      throw FridgeApplyFailure(e.message, e.lineIndexes);
    } catch (_) {
      throw const FridgeApplyFailure();
    }
  }

  static List<MealSuggestionView> _mapSuggestions(
    List<protocol.MealSuggestion> suggestions,
  ) => [
    for (final s in suggestions)
      MealSuggestionView(
        recipeId: s.recipeId?.uuid,
        name: s.name,
        reason: s.reason,
        useSoon: s.useSoon,
        have: s.have,
        missing: s.missing,
        missingItems: [
          for (final item in s.missingItems)
            if (item.foodItem?.id != null)
              MissingItemView(
                foodItemId: item.foodItem!.id!.uuid,
                name: item.foodItem!.name,
                quantity: item.quantity,
                unitId: item.measuringUnit?.id?.uuid,
                unitName: item.measuringUnit?.name,
              ),
        ],
      ),
  ];

  static AssistantFailure _mapException(protocol.AssistantException e) =>
      switch (e.code) {
        protocol.AssistantErrorCode.consentRequired => AssistantFailure(
          AssistantFailureKind.consentRequired,
          e.message,
        ),
        protocol.AssistantErrorCode.notMember => const AssistantFailure(
          AssistantFailureKind.notMember,
          AssistantFailure.notMemberMessage,
        ),
        protocol.AssistantErrorCode.invalidInput => AssistantFailure(
          AssistantFailureKind.invalidInput,
          e.message,
        ),
        protocol.AssistantErrorCode.quotaExceeded => AssistantFailure(
          AssistantFailureKind.quotaExceeded,
          e.message,
        ),
        protocol.AssistantErrorCode.conversationNotFound => AssistantFailure(
          AssistantFailureKind.conversationNotFound,
          e.message,
        ),
        protocol.AssistantErrorCode.aiUnavailable => const AssistantFailure(
          AssistantFailureKind.unavailable,
        ),
      };

  protocol.UuidValue _requireFamilyId() {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) {
      throw const AssistantFailure(
        AssistantFailureKind.notMember,
        AssistantFailure.notMemberMessage,
      );
    }
    return familyId;
  }

  static protocol.UuidValue _parseConversationId(String id) {
    try {
      return protocol.UuidValue.fromString(id);
    } catch (_) {
      throw const AssistantFailure(
        AssistantFailureKind.conversationNotFound,
        AssistantFailure.conversationNotFoundMessage,
      );
    }
  }

  static Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on protocol.AssistantException catch (e) {
      throw _mapException(e);
    } catch (_) {
      throw const AssistantFailure(AssistantFailureKind.unavailable);
    }
  }

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) {
    final familyId = _requireFamilyId();
    final parsedConversationId = conversationId == null
        ? null
        : _parseConversationId(conversationId);
    return _guard(() async {
      final reply = await _client.assistant.ask(
        familyId,
        parsedConversationId,
        question,
        recentRecipeIds: [
          for (final id in recentRecipeIds) protocol.UuidValue.fromString(id),
        ],
      );
      return AssistantAnswer(
        text: reply.text,
        suggestions: _mapSuggestions(reply.suggestions),
        allergyApplied: reply.allergyApplied,
        fridgeProposal: await _proposal(reply.fridgeProposal),
        quota: reply.quota == null ? null : _quotaStatus(reply.quota!),
        conversationId: reply.conversationId?.uuid,
        actions: [for (final a in reply.actions) ?_actionView(a)],
      );
    });
  }

  @override
  Future<List<ConversationSummary>> listConversations() {
    final familyId = _requireFamilyId();
    return _guard(() async {
      final rows = await _client.assistant.listConversations(familyId);
      return [
        for (final row in rows)
          ConversationSummary(
            id: row.id.uuid,
            title: row.title,
            updatedAt: row.updatedAt,
          ),
      ];
    });
  }

  @override
  Future<ConversationDetail> loadConversation(String id) {
    final parsedId = _parseConversationId(id);
    return _guard(() async {
      final view = await _client.assistant.getConversation(parsedId);
      return ConversationDetail(
        id: view.id.uuid,
        title: view.title,
        messages: [
          for (final message in view.messages)
            ChatMessage(
              role: message.role == protocol.AssistantRole.user
                  ? ChatRole.user
                  : ChatRole.assistant,
              text: message.text,
              suggestions: _mapSuggestions(message.suggestions),
              allergyApplied: message.allergyApplied,
            ),
        ],
      );
    });
  }

  @override
  Future<void> deleteConversation(String id) {
    final parsedId = _parseConversationId(id);
    return _guard(() => _client.assistant.deleteConversation(parsedId));
  }

  /// Giữ đúng quy ước của màn Lịch ăn: mỗi (ngày, bữa) là một
  /// `MealPlanEntry` với `description` là tên bữa và giờ là 12:00.
  @override
  Future<MealPlanAddResult> addRecipeToMealPlan({
    required String familyGroupId,
    String? recipeId,
    required String recipeName,
    required DateTime date,
    required MealType mealType,
  }) async {
    final protocol.UuidValue familyId;
    try {
      familyId = protocol.UuidValue.fromString(familyGroupId);
    } catch (_) {
      throw const AssistantFailure(
        AssistantFailureKind.notMember,
        AssistantFailure.notMemberMessage,
      );
    }
    final day = DateTime(date.year, date.month, date.day);
    try {
      final entries = await _listMealPlanEntries(familyId);
      protocol.MealPlanEntry? slot;
      for (final entry in entries) {
        final scheduledAt = entry.scheduledAt;
        if (scheduledAt == null) continue;
        final local = scheduledAt.toLocal();
        if (DateTime(local.year, local.month, local.day) == day &&
            MealType.fromDescription(entry.description) == mealType) {
          slot = entry;
          break;
        }
      }

      final recipe = protocol.MealRecipe(
        id: recipeId == null ? null : protocol.UuidValue.fromString(recipeId),
        name: recipeName,
        ingredients: const [],
        step: const [],
      );
      if (slot != null) {
        final meals = slot.meals ?? const <protocol.MealRecipe>[];
        final alreadyExists = recipeId != null
            ? meals.any((m) => m.id?.uuid == recipeId)
            : meals.any(
                (m) =>
                    m.id == null &&
                    m.name.trim().toLowerCase() ==
                        recipeName.trim().toLowerCase(),
              );
        if (alreadyExists) {
          return MealPlanAddResult.alreadyPlanned;
        }
        await _client.mealPlanEntry.update(
          slot.copyWith(meals: [...meals, recipe]),
        );
      } else {
        await _client.mealPlanEntry.create(
          protocol.MealPlanEntry(
            familyGroupId: familyId,
            description: mealType.name,
            scheduledAt: DateTime(day.year, day.month, day.day, 12),
            meals: [recipe],
          ),
        );
      }
      return MealPlanAddResult.added;
    } catch (_) {
      throw const AssistantFailure(
        AssistantFailureKind.unavailable,
        AssistantFailure.mealPlanFailedMessage,
      );
    }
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
    final protocol.UuidValue familyId;
    final protocol.UuidValue targetUuid;
    try {
      familyId = protocol.UuidValue.fromString(familyGroupId);
      targetUuid = protocol.UuidValue.fromString(entryId);
    } catch (_) {
      throw const AssistantFailure(
        AssistantFailureKind.notMember,
        AssistantFailure.notMemberMessage,
      );
    }
    final day = DateTime(date.year, date.month, date.day);
    try {
      final existing = await _client.mealPlanEntry.getById(targetUuid);
      if (existing.familyGroupId != familyId) {
        throw const AssistantFailure(
          AssistantFailureKind.notMember,
          AssistantFailure.notMemberMessage,
        );
      }
      final nextMealType =
          mealType ?? MealType.fromDescription(existing.description);
      final existingMeals = existing.meals ?? const <protocol.MealRecipe>[];
      final List<protocol.MealRecipe> nextMeals;
      if (isUnsavedMeal && dishName != null && dishName.trim().isNotEmpty) {
        nextMeals = [
          protocol.MealRecipe(
            id: null,
            name: dishName.trim(),
            ingredients: const [],
            step: const [],
          ),
        ];
      } else if (recipeId != null) {
        final keepSingle =
            existingMeals.length == 1 &&
            existingMeals.single.id?.uuid == recipeId;
        nextMeals = keepSingle
            ? existingMeals
            : [
                protocol.MealRecipe(
                  id: protocol.UuidValue.fromString(recipeId),
                  name: dishName ?? '',
                  ingredients: const [],
                  step: const [],
                ),
              ];
      } else {
        nextMeals = existingMeals;
      }
      await _client.mealPlanEntry.update(
        existing.copyWith(
          description: nextMealType.name,
          scheduledAt: DateTime(day.year, day.month, day.day, 12),
          meals: nextMeals,
        ),
      );
    } on AssistantFailure {
      rethrow;
    } catch (_) {
      throw const AssistantFailure(
        AssistantFailureKind.unavailable,
        AssistantFailure.mealPlanUpdateFailedMessage,
      );
    }
  }

  @override
  Future<void> deleteMealPlanEntry({
    required String familyGroupId,
    required String entryId,
  }) async {
    final protocol.UuidValue familyId;
    final protocol.UuidValue targetUuid;
    try {
      familyId = protocol.UuidValue.fromString(familyGroupId);
      targetUuid = protocol.UuidValue.fromString(entryId);
    } catch (_) {
      throw const AssistantFailure(
        AssistantFailureKind.notMember,
        AssistantFailure.notMemberMessage,
      );
    }
    try {
      final existing = await _client.mealPlanEntry.getById(targetUuid);
      if (existing.familyGroupId != familyId) {
        throw const AssistantFailure(
          AssistantFailureKind.notMember,
          AssistantFailure.notMemberMessage,
        );
      }
      await _client.mealPlanEntry.delete(targetUuid);
    } on AssistantFailure {
      rethrow;
    } catch (_) {
      throw const AssistantFailure(
        AssistantFailureKind.unavailable,
        AssistantFailure.mealPlanDeleteFailedMessage,
      );
    }
  }

  Future<List<protocol.MealPlanEntry>> _listMealPlanEntries(
    protocol.UuidValue familyId,
  ) async {
    const pageSize = 100;
    final entries = <protocol.MealPlanEntry>[];
    var offset = 0;
    while (true) {
      final batch = await _client.mealPlanEntry.listByFamily(
        familyId,
        limit: pageSize,
        offset: offset,
      );
      entries.addAll(batch);
      if (batch.length < pageSize) break;
      offset += batch.length;
    }
    return entries;
  }

  @visibleForTesting
  static AssistantActionView? mapActionView(protocol.AssistantAction action) =>
      _actionView(action);

  static ({bool valid, DateTime? date}) _parseOptionalActionDate(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return (valid: true, date: null);
    final parts = trimmed.split('-');
    if (parts.length != 3) return (valid: false, date: null);
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      return (valid: false, date: null);
    }
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return (valid: false, date: null);
    }
    return (valid: true, date: parsed);
  }

  /// `null` khi ngày hỏng hoặc thiếu targetId, để không hiện đề xuất sai.
  static AssistantActionView? _actionView(protocol.AssistantAction action) {
    final parsed = _parseOptionalActionDate(action.date);
    if (!parsed.valid) return null;
    final date = parsed.date;
    final meal = _mapSuggestions([action.meal]).first;
    final mealType = action.mealType == null
        ? null
        : MealType.fromDescription(action.mealType);
    final targetId = action.targetId?.uuid;

    return switch (action.type) {
      protocol.AssistantActionType.addToMealPlan =>
        date == null
            ? null
            : AssistantActionView(
                kind: AssistantActionKind.addToMealPlan,
                meal: meal,
                date: date,
                mealType: mealType ?? MealType.lunch,
                isUnsavedMeal: action.isUnsavedMeal ?? (meal.recipeId == null),
              ),
      protocol.AssistantActionType.updateMealPlan =>
        date == null || targetId == null
            ? null
            : AssistantActionView(
                kind: AssistantActionKind.updateMealPlan,
                meal: meal,
                date: date,
                mealType: mealType,
                targetId: targetId,
                targetLabel: action.targetLabel,
                isUnsavedMeal: action.isUnsavedMeal ?? false,
              ),
      protocol.AssistantActionType.deleteMealPlan =>
        targetId == null
            ? null
            : AssistantActionView(
                kind: AssistantActionKind.deleteMealPlan,
                meal: meal,
                date: date,
                mealType: mealType,
                targetId: targetId,
                targetLabel: action.targetLabel,
              ),
      protocol.AssistantActionType.createShoppingTask =>
        date == null
            ? null
            : AssistantActionView(
                kind: AssistantActionKind.createShoppingTask,
                meal: meal,
                date: date,
              ),
      protocol.AssistantActionType.createFamilyTask => AssistantActionView(
        kind: AssistantActionKind.createFamilyTask,
        meal: meal,
        date: date,
        title: action.title,
        description: action.description,
      ),
      protocol.AssistantActionType.updateTask =>
        targetId == null
            ? null
            : AssistantActionView(
                kind: AssistantActionKind.updateTask,
                meal: meal,
                date: date,
                targetId: targetId,
                targetLabel: action.targetLabel,
                title: action.title,
                description: action.description,
                isCompleted: action.isCompleted,
              ),
      protocol.AssistantActionType.deleteTask =>
        targetId == null
            ? null
            : AssistantActionView(
                kind: AssistantActionKind.deleteTask,
                meal: meal,
                date: date,
                targetId: targetId,
                targetLabel: action.targetLabel,
              ),
      protocol.AssistantActionType.createRecipe =>
        action.recipeDraft == null || action.recipeDraft!.name.trim().isEmpty
            ? null
            : AssistantActionView(
                kind: AssistantActionKind.createRecipe,
                meal: meal,
                date: date,
                recipeDraft: _mapRecipeDraft(action.recipeDraft!),
              ),
      protocol.AssistantActionType.updateRecipe =>
        targetId == null ||
                action.recipeDraft == null ||
                action.recipeDraft!.name.trim().isEmpty
            ? null
            : AssistantActionView(
                kind: AssistantActionKind.updateRecipe,
                meal: meal,
                date: date,
                targetId: targetId,
                targetLabel: action.targetLabel,
                recipeDraft: _mapRecipeDraft(action.recipeDraft!),
              ),
      protocol.AssistantActionType.deleteRecipe =>
        targetId == null
            ? null
            : AssistantActionView(
                kind: AssistantActionKind.deleteRecipe,
                meal: meal,
                date: date,
                targetId: targetId,
                targetLabel: action.targetLabel,
              ),
    };
  }

  static AssistantRecipeDraft _mapRecipeDraft(
    protocol.RecipeDraftProposal draft,
  ) => AssistantRecipeDraft(
    name: draft.name,
    description: draft.description,
    mealType: draft.mealType,
    prepTimeMinutes: draft.prepTimeMinutes,
    servings: draft.servings,
    ingredients: [
      for (final item in draft.ingredients)
        if (item.foodItem != null)
          RecipeIngredient(
            foodItemId: item.foodItem!.id?.uuid,
            name: item.foodItem!.name,
            quantity: item.quantity > 0 ? item.quantity : 1.0,
            measuringUnitId: item.measuringUnit?.id?.uuid,
            unitName: item.measuringUnit?.name,
          ),
    ],
    unmatchedIngredients: List<String>.unmodifiable(draft.unmatchedIngredients),
    steps: List<String>.unmodifiable(draft.steps),
  );
}
