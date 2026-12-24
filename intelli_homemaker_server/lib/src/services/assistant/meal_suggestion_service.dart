import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/meal_recipe_suggestion_service.dart';
import 'package:intelli_homemaker_server/src/helpers/vietnam_date_helper.dart';
import 'package:serverpod/serverpod.dart' show UuidValue;

/// Một công thức được đưa cho AI chọn, chỉ sống trong một lượt hỏi.
///
/// [have], [missing] và [useSoon] là tên thực phẩm đã làm phẳng. [useSoon] là
/// tập con của [have].
class SuggestionCandidate {
  const SuggestionCandidate({
    required this.ref,
    required this.recipe,
    required this.isHome,
    required this.useSoon,
    required this.have,
    required this.missing,
    required this.missingItems,
    required this.ingredientLabels,
    this.isEditable = false,
  });

  /// Mã ngắn `R1`, `R2`... thay cho id thật.
  final String ref;
  final MealRecipe recipe;
  final bool isHome;
  final bool isEditable;
  final List<String> useSoon;
  final List<String> have;
  final List<String> missing;

  /// Nguyên liệu còn thiếu kèm thực phẩm, số lượng và đơn vị, theo thứ tự công thức.
  final List<FoodItemInstance> missingItems;

  /// Tên nguyên liệu kèm nhãn, theo thứ tự trong công thức.
  final List<({String name, IngredientState state})> ingredientLabels;
}

enum IngredientState {
  have('có'),
  missing('thiếu'),
  useSoon('sắp hết hạn');

  const IngredientState(this.label);

  final String label;
}

/// Chọn công thức ứng viên và tính nguyên liệu đã có, còn thiếu, cần dùng sớm.
///
/// Hàm thuần, không đụng cơ sở dữ liệu.
class MealSuggestionService {
  static const int expiringSoonDays = 3;
  static const int maxCandidates = 15;
  static const int maxNameLength = 60;

  /// Tối đa [maxCandidates] ứng viên, xếp hạng và đánh mã sẵn.
  List<SuggestionCandidate> buildCandidates(
    List<FridgeItem> fridge,
    HomeAndPublicRecipes recipes,
    DateTime today, {
    int? currentAppUserId,
  }) {
    final stock = _stock(fridge, vietnamDate(today));
    final scored = [
      for (final recipe in recipes.home) ?_score(recipe, true, stock),
      for (final recipe in recipes.public) ?_score(recipe, false, stock),
    ];

    final picked =
        (scored.where((s) => s.haveCount > 0).toList()..sort(_compare))
            .take(maxCandidates)
            .toList();
    if (picked.length < maxCandidates) {
      // Chỉ lấp bằng công thức nhà mình chưa khớp nguyên liệu nào.
      final fillers = scored.where((s) => s.isHome && s.haveCount == 0).toList()
        ..sort(_compareNewest);
      picked.addAll(fillers.take(maxCandidates - picked.length));
    }

    return [
      for (final (index, s) in picked.indexed)
        s.toCandidate('R${index + 1}', currentAppUserId: currentAppUserId),
    ];
  }

  /// Thêm công thức vừa gợi ý ([recent]) vào cuối [candidates], mã nối tiếp.
  /// Công thức đã là ứng viên giữ mã cũ.
  List<SuggestionCandidate> appendRecent(
    List<SuggestionCandidate> candidates,
    List<MealRecipe> recent,
    List<FridgeItem> fridge,
    DateTime today, {
    int? currentAppUserId,
  }) {
    final stock = _stock(fridge, vietnamDate(today));
    final known = {for (final c in candidates) c.recipe.id};
    final result = [...candidates];
    for (final recipe in recent) {
      if (!known.add(recipe.id)) continue;
      final scored = _score(recipe, false, stock);
      if (scored == null) continue;
      result.add(
        scored.toCandidate(
          'R${result.length + 1}',
          currentAppUserId: currentAppUserId,
        ),
      );
    }
    return result;
  }

  /// Tủ còn ít nhất một thực phẩm chưa quá hạn và còn số lượng.
  bool hasUsableStock(List<FridgeItem> fridge, DateTime today) =>
      _stock(fridge, vietnamDate(today)).isNotEmpty;

  /// Tên các đồ trong tủ còn hạn từ 0 tới [expiringSoonDays] ngày.
  List<String> expiringSoonNames(List<FridgeItem> fridge, DateTime today) {
    final stock = _stock(fridge, vietnamDate(today));
    return [
      for (final item in fridge)
        if (stock[item.foodItemId]?.useSoon ?? false)
          flattenName(item.foodItem?.name ?? ''),
    ];
  }

  /// Tên không được giả thành dòng mới trong khối dữ liệu, tối đa
  /// [maxNameLength] ký tự.
  static String flattenName(String name) {
    final flat = name.replaceAll(RegExp(r'[\s•]+'), ' ').trim();
    if (flat.runes.length <= maxNameLength) return flat;
    return String.fromCharCodes(flat.runes.take(maxNameLength)).trim();
  }

  /// Ngày lịch theo giờ Việt Nam (UTC+7), trả về dưới dạng nửa đêm UTC.
  static DateTime vietnamDate(DateTime time) => VietnamDateHelper.date(time);

  /// Thực phẩm đang dùng được trong tủ: còn hạn và còn số lượng.
  Map<UuidValue, ({bool useSoon})> _stock(
    List<FridgeItem> fridge,
    DateTime today,
  ) {
    final stock = <UuidValue, ({bool useSoon})>{};
    for (final item in fridge) {
      final quantity = item.quantity;
      if (quantity != null && quantity <= 0) continue;
      final expiry = item.expiry;
      final days = expiry == null
          ? null
          : vietnamDate(expiry).difference(today).inDays;
      if (days != null && days < 0) continue;
      // Một dòng sắp hết hạn là đủ: nó cũng là dòng có hạn sớm nhất.
      final soon =
          (days != null && days <= expiringSoonDays) ||
          (stock[item.foodItemId]?.useSoon ?? false);
      stock[item.foodItemId] = (useSoon: soon);
    }
    return stock;
  }

  /// `null` khi công thức không còn nguyên liệu hợp lệ nào.
  _Scored? _score(
    MealRecipe recipe,
    bool isHome,
    Map<UuidValue, ({bool useSoon})> stock,
  ) {
    final labels = <UuidValue, _ScoredIngredient>{};
    for (final ingredient in recipe.ingredients) {
      final food = ingredient.foodItem;
      final id = food?.id;
      if (food == null || id == null) continue;
      final owned = stock[id];
      labels[id] = (
        name: flattenName(food.name),
        state: owned == null
            ? IngredientState.missing
            : owned.useSoon
            ? IngredientState.useSoon
            : IngredientState.have,
        ingredient: ingredient,
      );
    }
    if (labels.isEmpty) return null;
    return _Scored(recipe, isHome, labels.values.toList());
  }

  /// Sáu tiêu chí xếp hạng, theo đúng thứ tự ưu tiên.
  static int _compare(_Scored a, _Scored b) {
    var order = b.useSoonCount.compareTo(a.useSoonCount);
    if (order != 0) return order;
    // So tỉ lệ đã có bằng phép nhân chéo để không dính sai số số thực.
    order = (b.haveCount * a.total).compareTo(a.haveCount * b.total);
    if (order != 0) return order;
    order = a.missingCount.compareTo(b.missingCount);
    if (order != 0) return order;
    if (a.isHome != b.isHome) return a.isHome ? -1 : 1;
    return _compareNewest(a, b);
  }

  static int _compareNewest(_Scored a, _Scored b) {
    final epoch = DateTime.utc(0);
    final order = (b.recipe.createdAt ?? epoch).compareTo(
      a.recipe.createdAt ?? epoch,
    );
    if (order != 0) return order;
    return (a.recipe.id?.uuid ?? '').compareTo(b.recipe.id?.uuid ?? '');
  }
}

typedef _ScoredIngredient = ({
  String name,
  IngredientState state,
  FoodItemInstance ingredient,
});

class _Scored {
  _Scored(this.recipe, this.isHome, this.entries);

  final MealRecipe recipe;
  final bool isHome;
  final List<_ScoredIngredient> entries;

  int get total => entries.length;
  int get missingCount => _count(IngredientState.missing);
  int get useSoonCount => _count(IngredientState.useSoon);
  int get haveCount => total - missingCount;

  int _count(IngredientState state) =>
      entries.where((l) => l.state == state).length;

  SuggestionCandidate toCandidate(String ref, {int? currentAppUserId}) =>
      SuggestionCandidate(
        ref: ref,
        recipe: recipe,
        isHome: isHome,
        isEditable:
            currentAppUserId != null && recipe.creatorId == currentAppUserId,
        useSoon: [
          for (final l in entries)
            if (l.state == IngredientState.useSoon) l.name,
        ],
        have: [
          for (final l in entries)
            if (l.state != IngredientState.missing) l.name,
        ],
        missing: [
          for (final l in entries)
            if (l.state == IngredientState.missing) l.name,
        ],
        missingItems: [
          for (final l in entries)
            if (l.state == IngredientState.missing) l.ingredient,
        ],
        ingredientLabels: [
          for (final l in entries) (name: l.name, state: l.state),
        ],
      );
}
