import 'package:flutter/material.dart';

import '../../../domain/recipe_ingredient.dart';

/// Trạng thái nhập của một dòng nguyên liệu trong form công thức.
class IngredientRowController {
  IngredientRowController({
    this.foodItemId,
    String name = '',
    double quantity = 1.0,
    this.measuringUnitId,
    this.unitName,
  }) : nameController = TextEditingController(text: name),
       quantityController = TextEditingController(
         text: RecipeIngredient.formatQuantity(quantity > 0 ? quantity : 1.0),
       );

  String? foodItemId;
  final TextEditingController nameController;
  final TextEditingController quantityController;
  String? measuringUnitId;
  String? unitName;

  void dispose() {
    nameController.dispose();
    quantityController.dispose();
  }
}
