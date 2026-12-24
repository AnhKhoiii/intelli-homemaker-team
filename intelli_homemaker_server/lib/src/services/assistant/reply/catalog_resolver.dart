import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/string_helper.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_handler.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/assistant_reply_parser.dart';
import 'package:serverpod/serverpod.dart' show UuidValue;

/// Đối chiếu tên nguyên liệu thiếu của món AI tự nghĩ và nguyên liệu của
/// `recipeDraft` với danh mục thực phẩm dùng chung. Hàm thuần: không tin id
/// nào từ AI, không đọc database.
class CatalogResolver {
  const CatalogResolver();

  static bool _unresolved(MealSuggestion s) =>
      s.recipeId == null && s.missing.isNotEmpty;

  /// Đúng khi có nguyên liệu thô, hoặc có món không kèm `recipeId` mà
  /// `missing` khác rỗng (xét cả gợi ý lẫn đề xuất).
  bool needsCatalog(ParsedReply parsed) =>
      parsed.reply.suggestions.any(_unresolved) ||
      parsed.reply.actions.any((a) => _unresolved(a.meal)) ||
      parsed.draftIngredients.isNotEmpty;

  /// Điền `missingItems`, `ingredients` và `unmatchedIngredients`. Không cần
  /// danh mục thì trả nguyên `reply`.
  AssistantReply resolve(
    ParsedReply parsed, {
    required List<FoodItem> catalog,
    required List<MeasuringUnit> units,
  }) {
    final reply = parsed.reply;
    if (!needsCatalog(parsed)) return reply;

    final byNormalizedName = _indexByNormalizedName(catalog, (f) => f.name);
    final unitsByNormalizedName = _indexByNormalizedName(units, (u) => u.name);

    MealSuggestion resolve(MealSuggestion suggestion) {
      if (!_unresolved(suggestion)) return suggestion;
      final seenIds = <UuidValue>{};
      final resolvedItems = <FoodItemInstance>[];
      for (final name in suggestion.missing) {
        final match = byNormalizedName[StringHelper.normalizeString(name)];
        final matchId = match?.id;
        if (match == null || matchId == null || !seenIds.add(matchId)) {
          continue;
        }
        resolvedItems.add(FoodItemInstance(foodItem: match, quantity: 0));
      }
      return suggestion.copyWith(missingItems: resolvedItems);
    }

    final resolvedActions = <AssistantAction>[];
    for (final (index, action) in reply.actions.indexed) {
      var updated = action.copyWith(meal: resolve(action.meal));
      final rawIngredients = parsed.draftIngredients[index];
      final draft = updated.recipeDraft;
      if (rawIngredients != null && draft != null) {
        final resolved = _resolveDraftIngredients(
          rawIngredients,
          foodByName: byNormalizedName,
          unitByName: unitsByNormalizedName,
        );
        updated = updated.copyWith(
          recipeDraft: draft.copyWith(
            ingredients: resolved.ingredients,
            unmatchedIngredients: resolved.unmatched,
          ),
        );
      }
      resolvedActions.add(updated);
    }

    return reply.copyWith(
      suggestions: [for (final s in reply.suggestions) resolve(s)],
      actions: resolvedActions,
    );
  }

  static ({List<FoodItemInstance> ingredients, List<String> unmatched})
  _resolveDraftIngredients(
    List<RawDraftIngredient> rawIngredients, {
    required Map<String, FoodItem> foodByName,
    required Map<String, MeasuringUnit> unitByName,
  }) {
    final ingredients = <FoodItemInstance>[];
    final unmatched = <String>[];
    for (final item in rawIngredients) {
      final matchedFood = foodByName[StringHelper.normalizeString(item.name)];
      if (matchedFood == null) {
        final parts = [
          if (item.quantity != null) formatQuantity(item.quantity!),
          if (item.unit.isNotEmpty) item.unit,
          item.name,
        ];
        unmatched.add(parts.join(' '));
        continue;
      }
      final matchedUnit = item.unit.isEmpty
          ? null
          : unitByName[StringHelper.normalizeString(item.unit)];
      ingredients.add(
        FoodItemInstance(
          foodItem: matchedFood,
          quantity: item.quantity ?? 1,
          measuringUnit: matchedUnit,
        ),
      );
    }
    return (ingredients: ingredients, unmatched: unmatched);
  }

  static Map<String, T> _indexByNormalizedName<T>(
    List<T> items,
    String Function(T) nameOf,
  ) {
    final map = <String, T>{};
    for (final item in items) {
      map.putIfAbsent(StringHelper.normalizeString(nameOf(item)), () => item);
    }
    return map;
  }
}
