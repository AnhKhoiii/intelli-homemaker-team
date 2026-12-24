import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../shared/widgets/share_delete_dialog.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/utils/app_image_cache.dart';
import '../application/recipes_controller.dart';
import '../domain/recipe.dart';
import 'widgets/recipe_form.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.recipesController,
  });

  final Recipe recipe;
  final RecipesController recipesController;

  void _openEditRecipe(BuildContext context, Recipe currentRecipe) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => RecipeForm(
        initialRecipe: currentRecipe,
        loadIngredientOptions: recipesController.loadIngredientOptions,
        requireCatalogSelection: recipesController.requiresCatalogSelection,
        onClose: () => Navigator.pop(bottomSheetContext),
        onSave: (draft) async {
          final updated = currentRecipe.copyWith(
            name: draft.name,
            mealType: draft.mealType,
            prepTimeMinutes: draft.prepTimeMinutes,
            servings: draft.servings,
            ingredients: draft.ingredients,
            structuredIngredients: draft.structuredIngredients,
            instructions: draft.instructions,
            lastUsed: draft.lastUsed,
            familyGroupId: draft.shareWithFamily
                ? (currentRecipe.familyGroupId ??
                      recipesController.activeFamilyId)
                : null,
            clearFamilyGroupId: !draft.shareWithFamily,
            isPublic: draft.isPublic,
          );
          try {
            await recipesController.updateRecipe(
              updated,
              imageBytes: draft.imageBytes,
              removeImage: draft.removeImage,
            );
            if (bottomSheetContext.mounted) {
              Navigator.pop(bottomSheetContext);
            }
          } on RecipeImageSyncException catch (e) {
            if (bottomSheetContext.mounted) {
              Navigator.pop(bottomSheetContext);
            }
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e.message)),
              );
            }
          } catch (e) {
            final msg = e is UnsupportedError
                ? (e.message ?? 'Server chưa hỗ trợ cập nhật công thức.')
                : 'Không thể cập nhật công thức: $e';
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(msg)),
              );
            }
          }
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, Recipe currentRecipe) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => DeleteConfirmDialog(
        itemName: currentRecipe.name,
        message:
            'Bạn có chắc chắn muốn xóa "${currentRecipe.name}" không? Hành động này không thể hoàn tác.',
        onCancel: () => Navigator.pop(dialogContext),
        onConfirm: () async {
          Navigator.pop(dialogContext);
          try {
            await recipesController.removeRecipe(currentRecipe.id);
            if (context.mounted) {
              Navigator.pop(context);
            }
          } catch (e) {
            final msg = e is UnsupportedError
                ? (e.message ?? 'Server chưa hỗ trợ xóa công thức.')
                : 'Không thể xóa công thức: $e';
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(msg)),
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: recipesController,
      builder: (context, _) {
        final currentRecipe =
            recipesController.selectedRecipe ??
            recipesController.recipes.cast<Recipe?>().firstWhere(
              (r) => r?.id == recipe.id,
              orElse: () => recipe,
            ) ??
            recipe;

        return Scaffold(
          appBar: AppBar(
            title: Text(currentRecipe.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Chỉnh sửa công thức',
                onPressed: () => _openEditRecipe(context, currentRecipe),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Xóa công thức',
                onPressed: () => _confirmDelete(context, currentRecipe),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _buildRecipeImage(currentRecipe),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildTag(currentRecipe.mealType, isPrimary: true),
                      if (currentRecipe.authorName?.trim().isNotEmpty ?? false)
                        _buildTag('Của ${currentRecipe.authorName!.trim()}'),
                      if (currentRecipe.prepTimeMinutes != null)
                        _buildTag('${currentRecipe.prepTimeMinutes} phút'),
                      if (currentRecipe.lastUsed != null)
                        _buildTag(currentRecipe.lastUsed!),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Nguyên liệu',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (currentRecipe.ingredients.isEmpty)
                    const Text(
                      'Chưa có nguyên liệu.',
                      style: TextStyle(color: AppColors.textSecondary),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: currentRecipe.ingredients
                          .map(
                            (ing) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                ing,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  const SizedBox(height: 24),
                  const Text(
                    'Cách làm',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (currentRecipe.instructions.isEmpty)
                    const Text(
                      'Chưa có hướng dẫn.',
                      style: TextStyle(color: AppColors.textSecondary),
                    )
                  else
                    Column(
                      children: currentRecipe.instructions.asMap().entries.map((
                        entry,
                      ) {
                        final stepNum = entry.key + 1;
                        final text = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: AppColors.primary,
                                child: Text(
                                  '$stepNum',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  text,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: AppColors.textSecondary,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecipeImage(Recipe recipe) {
    return FutureBuilder<Uint8List?>(
      future: AppImageCache.getMealRecipeImage(recipe.id),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data != null) {
          return Image.memory(
            snapshot.data!,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (ctx, err, stack) => _buildPlaceholder(),
          );
        }
        if (recipe.imageAsset != null) {
          return Image.asset(
            recipe.imageAsset!,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (ctx, err, stack) => _buildPlaceholder(),
          );
        }
        return _buildPlaceholder();
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 180,
      width: double.infinity,
      color: AppColors.surfaceVariant,
      child: const Center(
        child: Icon(Icons.restaurant_menu, color: AppColors.primary, size: 48),
      ),
    );
  }

  Widget _buildTag(String text, {bool isPrimary = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPrimary
            ? AppColors.primaryContainer
            : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isPrimary ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
    );
  }
}
