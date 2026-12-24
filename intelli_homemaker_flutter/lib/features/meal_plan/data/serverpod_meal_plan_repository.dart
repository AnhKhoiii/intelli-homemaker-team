import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../../client.dart' as app_client;
import '../../../shared/utils/catalog_fetch_helper.dart';
import '../domain/meal_dish.dart';
import '../domain/meal_type.dart';
import '../domain/planned_meal.dart';
import 'meal_plan_repository.dart';

/// Repository kế hoạch bữa ăn kết nối Serverpod Endpoint ([MealPlanEntryEndpoint]).
class ServerpodMealPlanRepository implements MealPlanRepository {
  ServerpodMealPlanRepository({
    this.client,
    this.activeFamilyGroupIdProvider,
  });

  final protocol.Client? client;
  final protocol.UuidValue? Function()? activeFamilyGroupIdProvider;

  protocol.Client get _client => client ?? app_client.client;

  final Set<String> _validRecipeIds = {};
  final Map<String, String> _dishNameById = {};

  DateTime _normalize(DateTime d) {
    final local = d.isUtc ? d.toLocal() : d;
    return DateTime(local.year, local.month, local.day);
  }

  @override
  Future<List<MealDish>> getAvailableDishes() async {
    try {
      final dishes = <MealDish>[];
      final seenIds = <String>{};
      final familyId = activeFamilyGroupIdProvider?.call();

      final recipeCollections = <List<protocol.MealRecipe>>[
        await _client.mealRecipe.list(limit: 100),
      ];
      try {
        recipeCollections.add(await _client.mealRecipe.listMine(limit: 100));
      } catch (_) {}
      if (familyId != null) {
        try {
          recipeCollections.add(
            await _client.mealRecipe.listFamily(familyId, limit: 100),
          );
        } catch (_) {}
      }

      for (final collection in recipeCollections) {
        for (final r in collection) {
          if (r.id == null) continue;
          final id = r.id!.uuid;
          if (!seenIds.add(id)) continue;
          _validRecipeIds.add(id);
          final name = r.name.trim().isNotEmpty
              ? r.name.trim()
              : 'Công thức món #${id.substring(0, 6)}';
          _dishNameById[id] = name;
          dishes.add(
            MealDish(
              id: id,
              name: name,
              suggestedMealType: _parseSuggestedMealType(r.mealType),
              preparationMinutes: r.prepTimeMinutes ?? 25,
            ),
          );
        }
      }

      final foods = await fetchAllFoodItems(_client);
      for (final f in foods) {
        if (f.id == null) continue;
        final id = f.id!.uuid;
        if (!seenIds.add(id)) continue;
        _dishNameById[id] = f.name;
        dishes.add(
          MealDish(
            id: id,
            name: f.name,
            suggestedMealType: MealType.lunch,
            preparationMinutes: 20,
          ),
        );
      }

      return dishes;
    } catch (_) {
      return const [];
    }
  }

  Future<List<protocol.MealPlanEntry>> _listAllEntries(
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

  @override
  Future<List<PlannedMeal>> getPlanForDate(DateTime date) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) return const [];

    final target = _normalize(date);

    try {
      final entries = await _listAllEntries(familyId);
      final result = <PlannedMeal>[];

      for (final entry in entries) {
        if (entry.scheduledAt == null) continue;
        final entryDate = _normalize(entry.scheduledAt!);
        if (entryDate != target) continue;

        final mealType = _parseMealType(entry.description);
        final meals = entry.meals ?? const [];

        if (meals.isEmpty) {
          result.add(
            PlannedMeal(
              date: target,
              mealType: mealType,
              dishId: entry.id!.uuid,
            ),
          );
        } else {
          for (final m in meals) {
            final dId =
                m.id?.uuid ??
                (m.ingredients.isNotEmpty &&
                        m.ingredients.first.foodItem?.id != null
                    ? m.ingredients.first.foodItem!.id!.uuid
                    : entry.id!.uuid);
            if (m.name.trim().isNotEmpty) {
              _dishNameById[dId] = m.name.trim();
            }
            result.add(
              PlannedMeal(
                date: target,
                mealType: mealType,
                dishId: dId,
              ),
            );
          }
        }
      }

      return result;
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<bool> addDish({
    required DateTime date,
    required MealType mealType,
    required String dishId,
  }) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) {
      throw StateError('Chưa chọn nhóm gia đình.');
    }

    final target = _normalize(date);

    final existingPlans = await getPlanForDate(target);
    final alreadyExists = existingPlans.any(
      (p) => p.mealType == mealType && p.dishId == dishId,
    );
    if (alreadyExists) return false;

    protocol.MealRecipe newRecipe;
    if (_validRecipeIds.contains(dishId)) {
      newRecipe = protocol.MealRecipe(
        id: protocol.UuidValue.fromString(dishId),
        name: _dishNameById[dishId] ?? '',
        ingredients: const [],
        step: const [],
      );
    } else {
      newRecipe = protocol.MealRecipe(
        id: null,
        name: _dishNameById[dishId] ?? '',
        ingredients: [
          protocol.FoodItemInstance(
            quantity: 1,
            foodItem: protocol.FoodItem(
              id: protocol.UuidValue.fromString(dishId),
              name: _dishNameById[dishId] ?? 'Món ăn',
            ),
          ),
        ],
        step: const [],
      );
    }

    final entries = await _listAllEntries(familyId);
    protocol.MealPlanEntry? matchingEntry;

    for (final e in entries) {
      if (e.scheduledAt != null &&
          _normalize(e.scheduledAt!) == target &&
          _parseMealType(e.description) == mealType) {
        matchingEntry = e;
        break;
      }
    }

    if (matchingEntry != null) {
      final currentMeals = List<protocol.MealRecipe>.from(
        matchingEntry.meals ?? const [],
      );
      currentMeals.add(newRecipe);
      final updated = matchingEntry.copyWith(meals: currentMeals);
      await _client.mealPlanEntry.update(updated);
    } else {
      final entry = protocol.MealPlanEntry(
        familyGroupId: familyId,
        description: mealType.name,
        scheduledAt: DateTime(target.year, target.month, target.day, 12),
        meals: [newRecipe],
      );
      await _client.mealPlanEntry.create(entry);
    }

    return true;
  }

  @override
  Future<void> removeDish({
    required DateTime date,
    required MealType mealType,
    required String dishId,
  }) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) return;

    final target = _normalize(date);
    final entries = await _listAllEntries(familyId);

    for (final entry in entries) {
      if (entry.scheduledAt == null) continue;
      if (_normalize(entry.scheduledAt!) == target &&
          _parseMealType(entry.description) == mealType) {
        final currentMeals = entry.meals ?? const [];

        bool matchesMeal(protocol.MealRecipe m) {
          if (m.id?.uuid == dishId) return true;
          if (m.ingredients.isNotEmpty &&
              m.ingredients.first.foodItem?.id?.uuid == dishId) {
            return true;
          }
          return false;
        }

        final matches = currentMeals.any(matchesMeal);
        if (matches) {
          final remainingMeals = currentMeals
              .where((m) => !matchesMeal(m))
              .toList();
          if (remainingMeals.isEmpty) {
            await _client.mealPlanEntry.delete(entry.id!);
          } else {
            final updated = entry.copyWith(meals: remainingMeals);
            await _client.mealPlanEntry.update(updated);
          }
        } else if (entry.id?.uuid == dishId) {
          await _client.mealPlanEntry.delete(entry.id!);
        }
      }
    }
  }

  MealType _parseMealType(String? description) =>
      MealType.fromDescription(description);

  MealType _parseSuggestedMealType(String? mealType) =>
      MealType.fromDescription(mealType);
}
