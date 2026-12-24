import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/meal_slot_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/stated_amount_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/string_helper.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_handler.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_limits.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';

/// Thêm một bữa vào lịch ăn.
class AddToMealPlanAction implements AssistantActionHandler {
  const AddToMealPlanAction();

  @override
  AssistantActionType get type => AssistantActionType.addToMealPlan;

  @override
  ParsedAction? parse(
    Map<Object?, Object?> entry,
    ActionParseContext context,
  ) {
    final date = parseActionDate(entry['date'], context.today);
    final rawType = entry['mealType'];
    if (date == null ||
        rawType is! String ||
        !AssistantLimits.mealTypes.contains(rawType)) {
      return null;
    }

    final ref = entry['ref'];
    if (ref == null) {
      if (!context.allowUnsavedMealPlan) return null;
      final name = readDishName(entry['name']);
      if (name.isEmpty) return null;
      return ParsedAction(
        AssistantAction(
          type: type,
          meal: placeholderMeal(name),
          date: date,
          mealType: rawType,
          isUnsavedMeal: true,
        ),
      );
    }

    final candidate = context.candidatesByRef[ref];
    if (candidate == null) return null;
    return ParsedAction(
      AssistantAction(
        type: type,
        meal: mealFromCandidate(candidate),
        date: date,
        mealType: rawType,
        isUnsavedMeal: false,
      ),
    );
  }
}

/// Món của bữa [meals] mà [raw] nói tới, hoặc `null` khi không có món nào
/// khớp hoặc khớp mơ hồ. Khớp đúng chữ (bỏ qua hoa thường) trước, rồi khớp bỏ
/// dấu nếu chỉ có một món khớp.
MealRecipe? findDishByName(List<MealRecipe> meals, String raw) {
  final name = MealSuggestionService.flattenName(raw);
  if (name.isEmpty) return null;
  String flat(MealRecipe m) => MealSuggestionService.flattenName(m.name);
  final exact = [
    for (final m in meals)
      if (flat(m).toLowerCase() == name.toLowerCase()) m,
  ];
  if (exact.length == 1) return exact.single;
  if (exact.length > 1) return null;
  final loose = [
    for (final m in meals)
      if (StringHelper.equalsNormalized(flat(m), name)) m,
  ];
  return loose.length == 1 ? loose.single : null;
}

/// Chữ hay có trong lời yêu cầu, nên không đủ để nhận ra một món.
const _requestWords = {
  'món', 'bữa', 'cơm', 'ăn', 'sáng', 'trưa', 'tối', 'phụ', 'ngày', 'mai', //
  'hôm', 'nay', 'một', 'hai', 'đổi', 'thay', 'chuyển', 'sang', 'thành',
};

/// `true` khi người dùng đã nhắc tới món [target] của bữa [meals] trong
/// [userMessages]: đủ tên, hoặc một chữ chỉ riêng món đó có.
///
/// AI luôn điền một món bị thay, kể cả khi người dùng chưa nói món nào. Tên
/// món mới [newDish] không tính: "đổi sang gà kho" không nhắc tới "Cá kho".
/// Không chắc thì trả `false`, để trợ lý hỏi lại.
bool userNamedDish(
  MealRecipe target, {
  required List<MealRecipe> meals,
  required String newDish,
  required List<String> userMessages,
}) {
  String plain(Iterable<String> words) =>
      ' ${StringHelper.removeDiacritics(words.join(' '))} ';

  final name = StatedAmountHelper.words(target.name);
  if (name.isEmpty) return false;
  final newName = StatedAmountHelper.words(newDish);
  final ownWords = name.toSet()
    ..removeAll(newName)
    ..removeAll(_requestWords)
    ..removeAll([
      for (final meal in meals)
        if (!identical(meal, target)) ...StatedAmountHelper.words(meal.name),
    ]);

  return userMessages.any((message) {
    final words = StatedAmountHelper.words(message);
    if (words.any(ownWords.contains)) return true;
    final text = plain(words);
    // Tên một chữ bỏ dấu dễ lẫn ("bò" và "bỏ"), nên chỉ so khi cả tin không dấu.
    if (name.length == 1 && text != ' ${words.join(' ')} ') return false;
    return text.replaceAll(plain(newName), ' | ').contains(plain(name));
  });
}

MealDishRef dishRefOf(MealRecipe meal) => MealDishRef(
  recipeId: meal.id,
  name: MealSuggestionService.flattenName(meal.name),
);

bool _sameDish(MealDishRef a, MealDishRef b) =>
    a.recipeId != null || b.recipeId != null
    ? a.recipeId == b.recipeId
    : a.name.toLowerCase() == b.name.toLowerCase();

/// Sửa ngày, bữa hoặc món của một bữa đã lên lịch (mã `M`).
///
/// Chỉ đụng tới món `targetDish`; các món khác của bữa giữ nguyên. Hàm thuần:
/// mơ hồ hoặc sai thì trả `null` và đề xuất bị bỏ.
class UpdateMealPlanAction implements AssistantActionHandler {
  const UpdateMealPlanAction();

  @override
  AssistantActionType get type => AssistantActionType.updateMealPlan;

  @override
  ParsedAction? parse(
    Map<Object?, Object?> entry,
    ActionParseContext context,
  ) {
    // 1. Tìm bữa theo mã M.
    final target = resolveTargetRef(entry);
    if (target == null) return null;
    final indexed = context.mealPlansByRef[target.ref];
    final targetId = indexed?.entry.id;
    if (indexed == null || targetId == null) return null;
    final oldEntry = indexed.entry;
    final oldMeals = oldEntry.meals ?? const <MealRecipe>[];

    // 2. Món bị đụng tới. Ghi mà không khớp thì bỏ cả đề xuất.
    MealRecipe? targetMeal;
    final rawTarget = entry['targetDish'];
    if (rawTarget is String && rawTarget.trim().isNotEmpty) {
      targetMeal = findDishByName(oldMeals, rawTarget);
      if (targetMeal == null) return null;
    }

    // 3. Món mới: công thức ứng viên, món có sẵn trong bữa, hoặc món tự do.
    MealDishRef? newDish;
    MealSuggestion? newMealInfo;
    var isUnsavedMeal = false;
    final recipeRef = target.usedFallbackRef ? null : entry['ref'];
    if (recipeRef != null) {
      final candidate = context.candidatesByRef[recipeRef];
      if (candidate == null) return null;
      newDish = MealDishRef(
        recipeId: candidate.recipe.id,
        name: MealSuggestionService.flattenName(candidate.recipe.name),
      );
      newMealInfo = mealFromCandidate(candidate);
    } else {
      final name = readDishName(entry['name']);
      if (name.isNotEmpty) {
        final existing = findDishByName(oldMeals, name);
        if (existing != null) {
          newDish = dishRefOf(existing);
        } else {
          if (!context.allowUnsavedMealPlan) return null;
          newDish = MealDishRef(name: name);
          isUnsavedMeal = true;
        }
      }
    }
    final targetRef = targetMeal == null ? null : dishRefOf(targetMeal);
    if (newDish != null && targetRef != null && _sameDish(newDish, targetRef)) {
      // Trùng với món đang nhắm thì không phải món mới.
      newDish = null;
      newMealInfo = null;
      isUnsavedMeal = false;
    }
    MealDishRef? dish = targetRef;
    if (dish == null && newDish != null) {
      final inMeal = oldMeals
          .where((m) => _sameDish(dishRefOf(m), newDish!))
          .firstOrNull;
      if (inMeal != null) {
        // Món mới trùng một món của bữa: chính món đó là món bị đụng tới.
        dish = dishRefOf(inMeal);
        targetMeal = inMeal;
        newDish = null;
        newMealInfo = null;
        isUnsavedMeal = false;
      }
    }

    // 4. Có món mới mà không có món bị đụng tới.
    if (newDish != null && dish == null) {
      if (oldMeals.length == 1) {
        dish = dishRefOf(oldMeals.single);
        targetMeal = oldMeals.single;
      } else if (oldMeals.length > 1) {
        return null;
      }
    }

    // 4b. Bữa nhiều món: món bị thay phải do người dùng nói, không do AI đoán.
    if (newDish != null &&
        targetMeal != null &&
        oldMeals.length > 1 &&
        !userNamedDish(
          targetMeal,
          meals: oldMeals,
          newDish: newDish.name,
          userMessages: context.userMessages,
        )) {
      return null;
    }

    // 6. Ngày và bữa. Trùng với đang lưu là không đổi.
    final String date;
    final rawDate = entry['date'];
    if (rawDate == null || (rawDate is String && rawDate.trim().isEmpty)) {
      date = '';
    } else {
      final parsed = parseActionDate(rawDate, context.today);
      if (parsed == null) return null;
      final oldDate = oldEntry.scheduledAt == null
          ? null
          : isoDay(MealSuggestionService.vietnamDate(oldEntry.scheduledAt!));
      date = parsed == oldDate ? '' : parsed;
    }
    String? mealType;
    final rawType = entry['mealType'];
    if (rawType is String && rawType.trim().isNotEmpty) {
      final trimmed = rawType.trim();
      if (!AssistantLimits.mealTypes.contains(trimmed)) return null;
      if (trimmed != MealSlotHelper.slotOf(oldEntry.description)) {
        mealType = trimmed;
      }
    }

    // 7. Không đổi ngày, bữa hay món thì bỏ.
    if (newDish == null && date.isEmpty && mealType == null) return null;

    final kept = [
      for (final m in oldMeals)
        if (!identical(m, targetMeal)) dishRefOf(m).name,
    ];
    final shownName =
        newDish?.name ?? dish?.name ?? (mealPlanDishNames(oldEntry).join(', '));
    return ParsedAction(
      AssistantAction(
        type: type,
        meal:
            newMealInfo ??
            placeholderMeal(shownName, recipeId: (newDish ?? dish)?.recipeId),
        date: date,
        mealType: mealType,
        targetId: targetId,
        targetLabel: formatMealPlanLabel(oldEntry),
        isUnsavedMeal: isUnsavedMeal,
        targetDish: dish,
        newDish: newDish,
        keptDishes: dish == null ? null : kept,
      ),
    );
  }
}

/// Xóa một bữa đã lên lịch, hoặc bỏ một món khỏi bữa (mã `M`).
///
/// `targetDish` ghi mà không khớp thì bỏ đề xuất, không bao giờ rơi về xóa cả
/// bữa.
class DeleteMealPlanAction implements AssistantActionHandler {
  const DeleteMealPlanAction();

  @override
  AssistantActionType get type => AssistantActionType.deleteMealPlan;

  @override
  ParsedAction? parse(
    Map<Object?, Object?> entry,
    ActionParseContext context,
  ) {
    final target = resolveTargetRef(entry);
    if (target == null) return null;
    final indexed = context.mealPlansByRef[target.ref];
    final targetId = indexed?.entry.id;
    if (indexed == null || targetId == null) return null;

    final oldEntry = indexed.entry;
    final oldMeals = oldEntry.meals ?? const <MealRecipe>[];
    MealRecipe? targetMeal;
    final rawTarget = entry['targetDish'];
    if (rawTarget is String && rawTarget.trim().isNotEmpty) {
      targetMeal = findDishByName(oldMeals, rawTarget);
      if (targetMeal == null) return null;
    }

    final date = oldEntry.scheduledAt == null
        ? ''
        : isoDay(MealSuggestionService.vietnamDate(oldEntry.scheduledAt!));
    final dishNames = mealPlanDishNames(oldEntry);
    final label = formatMealPlanLabel(oldEntry);
    final rawSlot = oldEntry.description?.trim().toLowerCase();
    final dish = targetMeal == null ? null : dishRefOf(targetMeal);

    return ParsedAction(
      AssistantAction(
        type: type,
        meal: placeholderMeal(
          dish?.name ?? (dishNames.isEmpty ? label : dishNames.join(', ')),
          recipeId: dish?.recipeId,
        ),
        date: date,
        mealType: rawSlot != null && AssistantLimits.mealTypes.contains(rawSlot)
            ? rawSlot
            : null,
        targetId: targetId,
        targetLabel: label,
        targetDish: dish,
        keptDishes: dish == null
            ? null
            : [
                for (final m in oldMeals)
                  if (!identical(m, targetMeal)) dishRefOf(m).name,
              ],
      ),
    );
  }
}
