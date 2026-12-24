import '../../../domain/recipe_ingredient.dart';
import 'ingredient_row_controller.dart';

/// Đọc và kiểm các dòng nguyên liệu. Có lỗi thì trả câu báo lỗi, không trả danh sách.
({List<RecipeIngredient> ingredients, String? error}) parseIngredientRows(
  List<IngredientRowController> rows, {
  required bool requireCatalogSelection,
}) {
  final ingredients = <RecipeIngredient>[];
  for (final row in rows) {
    final ingName = row.nameController.text.trim();
    if (ingName.isEmpty) {
      if (requireCatalogSelection) {
        return (
          ingredients: const [],
          error: 'Vui lòng chọn thực phẩm cho từng nguyên liệu',
        );
      }
      continue;
    }
    final qty = RecipeIngredient.parseQuantity(row.quantityController.text);
    if (qty == null) {
      return (
        ingredients: const [],
        error: 'Số lượng của "$ingName" phải lớn hơn 0 (vd: 2 hoặc 1,5)',
      );
    }
    ingredients.add(
      RecipeIngredient(
        foodItemId: row.foodItemId,
        name: ingName,
        quantity: qty,
        measuringUnitId: row.measuringUnitId,
        unitName: (row.unitName?.trim().isEmpty ?? true)
            ? null
            : row.unitName!.trim(),
      ),
    );
  }
  if (requireCatalogSelection && ingredients.isEmpty) {
    return (
      ingredients: const [],
      error: 'Vui lòng thêm ít nhất một nguyên liệu',
    );
  }
  return (ingredients: ingredients, error: null);
}
