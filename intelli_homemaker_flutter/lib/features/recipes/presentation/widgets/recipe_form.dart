import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/utils/app_image_cache.dart';
import '../../../../shared/utils/app_image_picker.dart';
import '../../../fridge/domain/food_catalog_item.dart';
import '../../domain/meal_type_label.dart';
import '../../domain/recipe.dart';
import '../../domain/recipe_draft.dart';
import '../../domain/recipe_ingredient.dart';
import 'recipe_form/catalog_food_picker.dart';
import 'recipe_form/ingredient_row_controller.dart';
import 'recipe_form/ingredient_row_editor.dart';
import 'recipe_form/ingredient_rows_parser.dart';
import 'recipe_form/recipe_error_banner.dart';
import 'recipe_form/recipe_image_field.dart';
import 'recipe_form/recipe_share_switches.dart';

typedef IngredientCatalogLoader =
    Future<({List<FoodCatalogItem> foods, List<String> units})> Function();

class RecipeForm extends StatefulWidget {
  const RecipeForm({
    super.key,
    this.initialRecipe,
    this.loadIngredientOptions,
    this.requireCatalogSelection = false,
    required this.onClose,
    required this.onSave,
  });

  final Recipe? initialRecipe;
  final IngredientCatalogLoader? loadIngredientOptions;
  final bool requireCatalogSelection;
  final VoidCallback onClose;
  final Future<void> Function(RecipeDraft draft) onSave;

  @override
  State<RecipeForm> createState() => _RecipeFormState();
}

class _RecipeFormState extends State<RecipeForm> {
  static const List<String> _fallbackUnits = [
    'phần',
    'kg',
    'g',
    'quả',
    'hộp',
    'chai',
    'bó',
    'lít',
  ];

  late TextEditingController _nameController;
  late TextEditingController _instructionsController;
  late TextEditingController _prepTimeController;
  final List<IngredientRowController> _ingredientRows = [];
  List<FoodCatalogItem> _catalogFoods = const [];
  List<String> _availableUnits = _fallbackUnits;
  bool _isLoadingCatalog = false;
  late String _mealType;
  bool _shareWithFamily = false;
  bool _isPublic = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  Uint8List? _imageBytes;
  bool _imageChanged = false;
  bool _removeImage = false;

  final List<String> _mealTypes = [
    'Bữa sáng',
    'Bữa trưa',
    'Bữa tối',
    'Ăn vặt',
  ];

  @override
  void initState() {
    super.initState();
    final recipe = widget.initialRecipe;
    _nameController = TextEditingController(text: recipe?.name ?? '');
    _initIngredientRows(recipe);
    _instructionsController = TextEditingController(
      text: recipe?.instructions.join('\n') ?? '',
    );
    _prepTimeController = TextEditingController(
      text: recipe?.prepTimeMinutes != null
          ? recipe!.prepTimeMinutes.toString()
          : '20',
    );
    _mealType = normalizeMealTypeLabel(recipe?.mealType);
    if (!_mealTypes.contains(_mealType)) {
      _mealTypes.insert(0, _mealType);
    }
    _shareWithFamily = recipe?.familyGroupId != null;
    _isPublic = recipe?.isPublic ?? false;

    if (widget.loadIngredientOptions != null) {
      _isLoadingCatalog = true;
      unawaited(_loadCatalogOptions());
    }

    if (recipe != null) {
      AppImageCache.getMealRecipeImage(recipe.id).then((bytes) {
        if (bytes != null && mounted && !_imageChanged) {
          setState(() {
            _imageBytes = bytes;
          });
        }
      });
    }
  }

  void _initIngredientRows(Recipe? recipe) {
    if (recipe == null) return;
    if (recipe.structuredIngredients.isNotEmpty) {
      for (final ing in recipe.structuredIngredients) {
        _ingredientRows.add(
          IngredientRowController(
            foodItemId: ing.foodItemId,
            name: ing.name,
            quantity: ing.quantity,
            measuringUnitId: ing.measuringUnitId,
            unitName: ing.unitName,
          ),
        );
      }
      return;
    }
    for (final raw in recipe.ingredients) {
      final cleaned = raw.trim();
      if (cleaned.isEmpty) continue;
      final parsed = RecipeIngredient.parseEntry(
        cleaned,
      );
      _ingredientRows.add(
        IngredientRowController(
          name: parsed.name,
          quantity: parsed.quantity,
        ),
      );
    }
  }

  Future<void> _loadCatalogOptions() async {
    try {
      final loaded = await widget.loadIngredientOptions!.call();
      if (!mounted) return;
      setState(() {
        _catalogFoods = loaded.foods;
        if (loaded.units.isNotEmpty) {
          _availableUnits = loaded.units;
        }
        _isLoadingCatalog = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingCatalog = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final row in _ingredientRows) {
      row.dispose();
    }
    _instructionsController.dispose();
    _prepTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickCatalogFood({IngredientRowController? targetRow}) async {
    if (_catalogFoods.isEmpty &&
        widget.loadIngredientOptions != null &&
        !_isLoadingCatalog) {
      await _loadCatalogOptions();
    }
    if (!mounted) return;

    if (_catalogFoods.isEmpty) {
      if (!widget.requireCatalogSelection) {
        setState(() {
          if (targetRow == null) {
            _ingredientRows.add(IngredientRowController());
          }
        });
      } else {
        setState(() {
          _errorMessage = 'Danh mục thực phẩm đang trống hoặc chưa tải xong.';
        });
      }
      return;
    }

    final picked = await showCatalogFoodPicker(context, _catalogFoods);

    if (picked == null || !mounted) return;
    setState(() {
      if (targetRow != null) {
        targetRow.foodItemId = picked.id;
        targetRow.nameController.text = picked.name;
        if ((targetRow.unitName == null || targetRow.unitName!.isEmpty) &&
            picked.unitName != null &&
            picked.unitName!.isNotEmpty) {
          targetRow.unitName = picked.unitName;
        }
      } else {
        _ingredientRows.add(
          IngredientRowController(
            foodItemId: picked.id,
            name: picked.name,
            quantity: 1.0,
            unitName: picked.unitName,
          ),
        );
      }
    });
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = 'Vui lòng nhập tên công thức');
      return;
    }

    final prepTime = int.tryParse(_prepTimeController.text.trim());

    final parsed = parseIngredientRows(
      _ingredientRows,
      requireCatalogSelection: widget.requireCatalogSelection,
    );
    if (parsed.error != null) {
      setState(() => _errorMessage = parsed.error);
      return;
    }
    final structuredIngredients = parsed.ingredients;

    final ingredients = structuredIngredients
        .map((e) => e.displayLabel)
        .toList();

    final instructions = _instructionsController.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final draft = RecipeDraft(
        name: name,
        mealType: _mealType,
        prepTimeMinutes: prepTime,
        ingredients: ingredients,
        structuredIngredients: structuredIngredients,
        instructions: instructions,
        imageAsset: widget.initialRecipe?.imageAsset,
        imageBytes: _imageChanged && !_removeImage ? _imageBytes : null,
        removeImage: _removeImage,
        lastUsed: widget.initialRecipe?.lastUsed ?? 'Vừa lưu',
        shareWithFamily: _shareWithFamily,
        isPublic: _isPublic,
      );
      await widget.onSave(draft);
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Không thể lưu công thức: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUpdate = widget.initialRecipe != null;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isUpdate ? 'Sửa công thức' : 'Thêm công thức',
                    style: const TextStyle(
                      fontSize: 21.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceVariant,
                    ),
                  ),
                ],
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                RecipeErrorBanner(message: _errorMessage!),
              ],
              const SizedBox(height: 20),
              const Text(
                'Tên công thức',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Ví dụ: Lemon risotto',
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Ảnh món ăn',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              RecipeImageField(
                bytes: _imageBytes,
                onPick: () async {
                  final bytes = await showImagePickerDialog(
                    context,
                    title: 'Chọn ảnh món ăn',
                  );
                  if (bytes != null && mounted) {
                    setState(() {
                      _imageBytes = bytes;
                      _imageChanged = true;
                      _removeImage = false;
                    });
                  }
                },
                onRemove: () {
                  setState(() {
                    _imageBytes = null;
                    _imageChanged = true;
                    _removeImage = true;
                  });
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Loại bữa ăn',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _mealType,
                          items: _mealTypes
                              .map(
                                (e) =>
                                    DropdownMenuItem(value: e, child: Text(e)),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _mealType = val);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Thời gian (phút)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _prepTimeController,
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Nguyên liệu',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  if (_isLoadingCatalog)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (_ingredientRows.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: const Text(
                    'Chưa có nguyên liệu nào. Bấm "Thêm nguyên liệu" bên dưới để chọn thực phẩm, số lượng và đơn vị.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    for (var i = 0; i < _ingredientRows.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: IngredientRowEditor(
                          row: _ingredientRows[i],
                          availableUnits: _availableUnits,
                          canPickCatalog:
                              widget.requireCatalogSelection ||
                              _catalogFoods.isNotEmpty,
                          onPickFood: () =>
                              _pickCatalogFood(targetRow: _ingredientRows[i]),
                          onRemove: () => setState(() {
                            _ingredientRows.removeAt(i).dispose();
                          }),
                          onUnitChanged: (value) => setState(() {
                            _ingredientRows[i].unitName =
                                (value == null || value.isEmpty) ? null : value;
                            _ingredientRows[i].measuringUnitId = null;
                          }),
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _pickCatalogFood(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Thêm nguyên liệu'),
              ),
              const SizedBox(height: 16),
              const Text(
                'Các bước thực hiện (mỗi dòng một bước)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _instructionsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Đảo gạo trên chảo\nThêm nước dùng\nTrộn phô mai',
                ),
              ),
              const SizedBox(height: 12),
              RecipeShareSwitches(
                shareWithFamily: _shareWithFamily,
                isPublic: _isPublic,
                onShareWithFamilyChanged: (value) =>
                    setState(() => _shareWithFamily = value),
                onPublicChanged: (value) => setState(() => _isPublic = value),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : Text(isUpdate ? 'Lưu thay đổi' : 'Lưu công thức'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
