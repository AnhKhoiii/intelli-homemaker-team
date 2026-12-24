import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_handler.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_limits.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';

/// Tạo công thức mới do AI nghĩ ra.
class CreateRecipeAction implements AssistantActionHandler {
  const CreateRecipeAction();

  @override
  AssistantActionType get type => AssistantActionType.createRecipe;

  @override
  ParsedAction? parse(
    Map<Object?, Object?> entry,
    ActionParseContext context,
  ) {
    final rawDraft = entry['recipeDraft'];
    if (rawDraft is! Map) return null;
    final parsed = _parseRecipeDraft(rawDraft);
    if (parsed == null) return null;
    return ParsedAction(
      AssistantAction(
        type: type,
        meal: placeholderMeal(parsed.draft.name),
        date: '',
        recipeDraft: parsed.draft,
      ),
      draftIngredients: parsed.rawIngredients,
    );
  }
}

/// Sửa công thức của chính người hỏi (ứng viên có `isEditable`).
class UpdateRecipeAction implements AssistantActionHandler {
  const UpdateRecipeAction();

  @override
  AssistantActionType get type => AssistantActionType.updateRecipe;

  @override
  ParsedAction? parse(
    Map<Object?, Object?> entry,
    ActionParseContext context,
  ) {
    final target = resolveTargetRef(entry);
    if (target == null) return null;
    final candidate = context.candidatesByRef[target.ref];
    final targetId = candidate?.recipe.id;
    if (candidate == null || targetId == null || !candidate.isEditable) {
      return null;
    }

    final rawDraft = entry['recipeDraft'];
    if (rawDraft is! Map) return null;
    final parsed = _parseRecipeDraft(rawDraft, fallback: candidate.recipe);
    if (parsed == null) return null;

    return ParsedAction(
      AssistantAction(
        type: type,
        meal: mealFromCandidate(candidate),
        date: '',
        targetId: targetId,
        targetLabel: candidate.recipe.name,
        recipeDraft: parsed.draft,
      ),
      draftIngredients: parsed.rawIngredients,
    );
  }
}

/// Xóa công thức của chính người hỏi (ứng viên có `isEditable`).
class DeleteRecipeAction implements AssistantActionHandler {
  const DeleteRecipeAction();

  @override
  AssistantActionType get type => AssistantActionType.deleteRecipe;

  @override
  ParsedAction? parse(
    Map<Object?, Object?> entry,
    ActionParseContext context,
  ) {
    final target = resolveTargetRef(entry);
    if (target == null) return null;
    final candidate = context.candidatesByRef[target.ref];
    final targetId = candidate?.recipe.id;
    if (candidate == null || targetId == null || !candidate.isEditable) {
      return null;
    }
    return ParsedAction(
      AssistantAction(
        type: type,
        meal: mealFromCandidate(candidate),
        date: '',
        targetId: targetId,
        targetLabel: candidate.recipe.name,
      ),
    );
  }
}

/// Đọc `recipeDraft`. Nguyên liệu AI ghi được trả thô trong `rawIngredients`
/// và bản nháp để trống `ingredients` cho `CatalogResolver` điền. Khi sửa mà
/// AI không ghi nguyên liệu nào hợp lệ thì chép từ [fallback], không cần đối
/// chiếu.
({RecipeDraftProposal draft, List<RawDraftIngredient> rawIngredients})?
_parseRecipeDraft(Map<Object?, Object?> rawDraft, {MealRecipe? fallback}) {
  final name =
      cleanSingleLineText(
        rawDraft['name'],
        AssistantLimits.maxRecipeNameLength,
      ) ??
      (fallback != null
          ? cleanSingleLineText(
              fallback.name,
              AssistantLimits.maxRecipeNameLength,
            )
          : null);
  if (name == null) return null;

  final rawDescription = rawDraft['description'];
  final description = rawDescription is String
      ? cleanMultiWordText(
          rawDescription,
          AssistantLimits.maxRecipeDescriptionLength,
        )
      : (rawDescription == null && fallback != null
            ? cleanMultiWordText(
                fallback.description,
                AssistantLimits.maxRecipeDescriptionLength,
              )
            : null);

  final rawMealType = rawDraft['mealType'];
  final String? mealType;
  if (rawMealType is String) {
    final normalized = rawMealType.trim().toLowerCase();
    mealType = AssistantLimits.mealTypes.contains(normalized)
        ? normalized
        : null;
  } else if (rawMealType == null && fallback != null) {
    final fallbackType = fallback.mealType?.trim().toLowerCase();
    mealType =
        fallbackType != null && AssistantLimits.mealTypes.contains(fallbackType)
        ? fallbackType
        : null;
  } else {
    mealType = null;
  }

  final rawPrep = rawDraft['prepTimeMinutes'];
  final int? prepTimeMinutes;
  if (rawPrep is int) {
    prepTimeMinutes =
        rawPrep > 0 && rawPrep <= AssistantLimits.maxRecipePrepMinutes
        ? rawPrep
        : null;
  } else if (rawPrep == null && fallback != null) {
    final fallbackPrep = fallback.prepTimeMinutes;
    prepTimeMinutes =
        fallbackPrep != null &&
            fallbackPrep > 0 &&
            fallbackPrep <= AssistantLimits.maxRecipePrepMinutes
        ? fallbackPrep
        : null;
  } else {
    prepTimeMinutes = null;
  }

  final rawServings = rawDraft['servings'];
  final int? servings;
  if (rawServings is int) {
    servings =
        rawServings > 0 && rawServings <= AssistantLimits.maxRecipeServings
        ? rawServings
        : null;
  } else if (rawServings == null && fallback != null) {
    final fallbackServings = fallback.servings;
    servings =
        fallbackServings != null &&
            fallbackServings > 0 &&
            fallbackServings <= AssistantLimits.maxRecipeServings
        ? fallbackServings
        : null;
  } else {
    servings = null;
  }

  final steps = <String>[];
  final rawSteps = rawDraft['steps'];
  if (rawSteps is List) {
    for (final step in rawSteps) {
      if (steps.length == AssistantLimits.maxRecipeSteps) break;
      final cleaned = cleanMultiWordText(
        step,
        AssistantLimits.maxRecipeStepLength,
      );
      if (cleaned != null) steps.add(cleaned);
    }
  }
  if (steps.isEmpty && fallback != null) {
    for (final step in fallback.step) {
      if (steps.length == AssistantLimits.maxRecipeSteps) break;
      final cleaned = cleanMultiWordText(
        step.description,
        AssistantLimits.maxRecipeStepLength,
      );
      if (cleaned != null) steps.add(cleaned);
    }
  }

  final rawIngredients = <RawDraftIngredient>[];
  final rawIngList = rawDraft['ingredients'];
  if (rawIngList is List) {
    for (final item in rawIngList) {
      if (rawIngredients.length == AssistantLimits.maxRecipeIngredients) break;
      if (item is! Map) continue;
      final rawIngName = item['name'];
      if (rawIngName is! String) continue;
      final ingName = MealSuggestionService.flattenName(rawIngName);
      if (ingName.isEmpty) continue;
      final rawQty = item['quantity'];
      final qty = rawQty is num && rawQty.isFinite && rawQty > 0
          ? rawQty.toDouble()
          : null;
      final rawUnit = item['unit'];
      final unitName = rawUnit is String
          ? MealSuggestionService.flattenName(rawUnit)
          : '';
      rawIngredients.add(
        RawDraftIngredient(name: ingName, quantity: qty, unit: unitName),
      );
    }
  }

  final ingredients = rawIngredients.isEmpty && fallback != null
      ? List.of(fallback.ingredients)
      : <FoodItemInstance>[];

  return (
    draft: RecipeDraftProposal(
      name: name,
      description: description,
      mealType: mealType,
      prepTimeMinutes: prepTimeMinutes,
      servings: servings,
      ingredients: ingredients,
      unmatchedIngredients: const [],
      steps: steps,
    ),
    rawIngredients: rawIngredients,
  );
}
