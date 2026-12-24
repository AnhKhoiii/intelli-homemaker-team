import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../../meal_plan/domain/meal_type.dart';
import '../../../recipes/domain/recipe_ingredient.dart';
import '../../domain/chat_message.dart';
import 'assistant_reply_mapper.dart';

({bool valid, DateTime? date}) _parseOptionalActionDate(String raw) {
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

MealDish? _mapDish(protocol.MealDishRef? ref) =>
    ref == null ? null : MealDish(recipeId: ref.recipeId?.uuid, name: ref.name);

/// `null` khi ngày hỏng hoặc thiếu targetId, để không hiện đề xuất sai.
AssistantActionView? assistantActionView(protocol.AssistantAction action) {
  final parsed = _parseOptionalActionDate(action.date);
  if (!parsed.valid) return null;
  final date = parsed.date;
  final meal = mapMealSuggestions([action.meal]).first;
  final mealType = action.mealType == null
      ? null
      : MealType.fromDescription(action.mealType);
  final targetId = action.targetId?.uuid;
  final targetDish = _mapDish(action.targetDish);
  final newDish = _mapDish(action.newDish);
  final keptDishes = action.keptDishes ?? const <String>[];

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
      targetId == null
          ? null
          : AssistantActionView(
              kind: AssistantActionKind.updateMealPlan,
              meal: meal,
              date: date,
              mealType: mealType,
              targetId: targetId,
              targetLabel: action.targetLabel,
              isUnsavedMeal: action.isUnsavedMeal ?? false,
              targetDish: targetDish,
              newDish: newDish,
              keptDishes: keptDishes,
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
              targetDish: targetDish,
              keptDishes: keptDishes,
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

AssistantRecipeDraft _mapRecipeDraft(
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
