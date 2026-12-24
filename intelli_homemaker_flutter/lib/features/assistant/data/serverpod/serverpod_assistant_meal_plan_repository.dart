import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../../meal_plan/domain/meal_type.dart';
import '../../domain/assistant_action.dart';
import '../../domain/assistant_failure.dart';
import '../assistant_meal_plan_repository.dart';
import 'meal_plan_entry_rules.dart';

/// Ghi lịch ăn theo đề xuất của trợ lý, qua `MealPlanEntryEndpoint`.
///
/// Giữ đúng quy ước của màn Lịch ăn: mỗi (ngày, bữa) là một `MealPlanEntry`
/// với `description` là tên bữa và giờ là 12:00. Luật tìm bữa và ghép món nằm
/// ở `meal_plan_entry_rules.dart`.
class ServerpodAssistantMealPlanRepository
    implements AssistantMealPlanRepository {
  const ServerpodAssistantMealPlanRepository({required this.client});

  final protocol.Client client;

  static const _notMember = AssistantFailure(
    AssistantFailureKind.notMember,
    AssistantFailure.notMemberMessage,
  );

  @override
  Future<MealPlanAddResult> addRecipeToMealPlan({
    required String familyGroupId,
    String? recipeId,
    required String recipeName,
    required DateTime date,
    required MealType mealType,
  }) async {
    final familyId = _uuid(familyGroupId);
    try {
      final entries = await _listEntries(familyId);
      final slot = findMealSlot(entries, date, mealType);
      final dish = plannedDish(recipeId: recipeId, name: recipeName);
      if (slot != null) {
        final meals = slot.meals ?? const <protocol.MealRecipe>[];
        if (isDishPlanned(meals, recipeId: recipeId, recipeName: recipeName)) {
          return MealPlanAddResult.alreadyPlanned;
        }
        await client.mealPlanEntry.update(
          slot.copyWith(meals: [...meals, dish]),
        );
      } else {
        await client.mealPlanEntry.create(
          protocol.MealPlanEntry(
            familyGroupId: familyId,
            description: mealType.name,
            scheduledAt: mealSlotTime(date),
            meals: [dish],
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
  Future<bool> changeMeal({
    required String familyGroupId,
    required String entryId,
    MealDish? dish,
    MealDish? newDish,
    DateTime? date,
    MealType? mealType,
  }) async {
    final familyId = _uuid(familyGroupId);
    final targetId = _uuid(entryId);
    try {
      final result = await client.mealPlanEntry.applyChange(
        protocol.MealPlanChange(
          familyGroupId: familyId,
          entryId: targetId,
          dish: dish == null ? null : _dishRef(dish),
          newDish: newDish == null ? null : _dishRef(newDish),
          scheduledAt: date == null ? null : mealSlotTime(date),
          mealType: mealType?.name,
        ),
      );
      return result.merged;
    } on protocol.MealPlanChangeException catch (e) {
      throw _mapChangeFailure(e, AssistantFailure.mealPlanUpdateFailedMessage);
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
  Future<void> removeDish({
    required String familyGroupId,
    required String entryId,
    required MealDish dish,
  }) async {
    final familyId = _uuid(familyGroupId);
    final targetId = _uuid(entryId);
    try {
      await client.mealPlanEntry.removeDish(familyId, targetId, _dishRef(dish));
    } on protocol.MealPlanChangeException catch (e) {
      throw _mapChangeFailure(e, AssistantFailure.mealPlanDeleteFailedMessage);
    } on AssistantFailure {
      rethrow;
    } catch (_) {
      throw const AssistantFailure(
        AssistantFailureKind.unavailable,
        AssistantFailure.mealPlanDeleteFailedMessage,
      );
    }
  }

  protocol.MealDishRef _dishRef(MealDish dish) => protocol.MealDishRef(
    recipeId: dish.recipeId == null ? null : _uuid(dish.recipeId!),
    name: dish.name,
  );

  AssistantFailure _mapChangeFailure(
    protocol.MealPlanChangeException e,
    String fallback,
  ) => switch (e.code) {
    protocol.MealPlanChangeErrorCode.notMember => _notMember,
    protocol.MealPlanChangeErrorCode.entryChanged => const AssistantFailure(
      AssistantFailureKind.unavailable,
      AssistantFailure.mealPlanEntryChangedMessage,
    ),
    protocol.MealPlanChangeErrorCode.invalidChange => AssistantFailure(
      AssistantFailureKind.unavailable,
      fallback,
    ),
  };

  @override
  Future<void> deleteMealPlanEntry({
    required String familyGroupId,
    required String entryId,
  }) async {
    final familyId = _uuid(familyGroupId);
    final targetId = _uuid(entryId);
    try {
      final existing = await client.mealPlanEntry.getById(targetId);
      if (existing.familyGroupId != familyId) throw _notMember;
      await client.mealPlanEntry.delete(targetId);
    } on AssistantFailure {
      rethrow;
    } catch (_) {
      throw const AssistantFailure(
        AssistantFailureKind.unavailable,
        AssistantFailure.mealPlanDeleteFailedMessage,
      );
    }
  }

  protocol.UuidValue _uuid(String raw) {
    try {
      return protocol.UuidValue.fromString(raw);
    } catch (_) {
      throw _notMember;
    }
  }

  Future<List<protocol.MealPlanEntry>> _listEntries(
    protocol.UuidValue familyId,
  ) async {
    const pageSize = 100;
    final entries = <protocol.MealPlanEntry>[];
    var offset = 0;
    while (true) {
      final batch = await client.mealPlanEntry.listByFamily(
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
}
