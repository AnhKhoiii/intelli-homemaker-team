import 'package:flutter/foundation.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';

import '../../../client.dart';
import '../../../shared/utils/app_image_cache.dart';
import '../../fridge/data/food_catalog_repository.dart';
import '../../fridge/domain/food_catalog_item.dart';
import '../data/meal_recipe_repository.dart';
import '../data/settings_repository.dart';
import '../domain/recipe.dart';
import '../domain/recipe_draft.dart';

enum RecipeScope { mine, family, saved }

/// Lỗi đồng bộ ảnh sau khi metadata công thức đã được lưu.
class RecipeImageSyncException implements Exception {
  const RecipeImageSyncException(this.message);
  final String message;

  @override
  String toString() => message;
}

class RecipesController extends ChangeNotifier {
  RecipesController({
    required this.repository,
    this.mealRecipeRepository,
    this.foodCatalogRepository,
    this.activeFamilyIdProvider,
    this._uploadRecipeImage,
    this._deleteRecipeImage,
  });

  final SettingsRepository repository;
  final MealRecipeRepository? mealRecipeRepository;
  final FoodCatalogRepository? foodCatalogRepository;
  final String? Function()? activeFamilyIdProvider;
  final Future<void> Function(String recipeId, Uint8List bytes)?
  _uploadRecipeImage;
  final Future<void> Function(String recipeId)? _deleteRecipeImage;

  bool _isLoading = false;
  String? _errorMessage;
  List<Recipe> _recipes = [];
  Recipe? _selectedRecipe;
  RecipeScope _currentScope = RecipeScope.mine;
  String? _familyId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Recipe> get recipes => List.unmodifiable(_recipes);
  Recipe? get selectedRecipe => _selectedRecipe;
  bool get isUsingServerpod => mealRecipeRepository != null;
  RecipeScope get currentScope => _currentScope;
  String? get activeFamilyId => _familyId ?? activeFamilyIdProvider?.call();

  void setFamilyId(String? familyId) {
    _familyId = familyId;
  }

  Future<void> setScope(RecipeScope scope, {String? familyId}) async {
    _currentScope = scope;
    if (familyId != null) {
      _familyId = familyId;
    } else {
      _familyId ??= activeFamilyIdProvider?.call();
    }
    await load();
  }

  Future<void> load({String? familyId}) async {
    if (familyId != null) _familyId = familyId;
    final effectiveFamilyId =
        familyId ?? _familyId ?? activeFamilyIdProvider?.call();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (mealRecipeRepository != null) {
        switch (_currentScope) {
          case RecipeScope.mine:
            _recipes = await mealRecipeRepository!.listMineRecipes();
            break;
          case RecipeScope.family:
            if (effectiveFamilyId != null && effectiveFamilyId.isNotEmpty) {
              _recipes = await mealRecipeRepository!.listFamilyRecipes(
                effectiveFamilyId,
              );
            } else {
              _recipes = [];
            }
            break;
          case RecipeScope.saved:
            _recipes = await mealRecipeRepository!.listSavedRecipes();
            break;
        }
      } else {
        _recipes = await repository.getRecipes();
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Không thể tải danh sách công thức: $e';
      _recipes = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => load();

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

  /// Tải danh sách thực phẩm trong danh mục và đơn vị đo phục vụ form tạo/sửa công thức.
  Future<({List<FoodCatalogItem> foods, List<String> units})>
  loadIngredientOptions() async {
    if (foodCatalogRepository == null) {
      return (foods: const <FoodCatalogItem>[], units: _fallbackUnits);
    }
    try {
      final results = await Future.wait([
        foodCatalogRepository!.searchCatalog(),
        foodCatalogRepository!.listMeasuringUnits(),
      ]);
      final foods = results[0] as List<FoodCatalogItem>;
      final units = (results[1] as List<String>)
          .map((u) => u.trim())
          .where((u) => u.isNotEmpty)
          .toList();
      return (
        foods: foods,
        units: units.isNotEmpty ? units : _fallbackUnits,
      );
    } catch (_) {
      return (foods: const <FoodCatalogItem>[], units: _fallbackUnits);
    }
  }

  Future<void> selectRecipe(String recipeId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (mealRecipeRepository != null) {
        _selectedRecipe = await mealRecipeRepository!.getRecipe(recipeId);
      } else {
        _selectedRecipe = await repository.getRecipe(recipeId);
      }
    } catch (e) {
      _errorMessage = 'Không thể tải chi tiết công thức: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSelectedRecipe() {
    _selectedRecipe = null;
    notifyListeners();
  }

  Future<Recipe> addRecipe(RecipeDraft draft) async {
    draft.validate();
    try {
      final Recipe created;
      if (mealRecipeRepository != null) {
        created = await mealRecipeRepository!.createRecipe(draft);
      } else {
        created = await repository.addRecipe(draft);
      }

      _recipes = [created, ..._recipes];
      notifyListeners();

      final imageBytes = draft.imageBytes;
      if (imageBytes != null && (_uploadRecipeImage != null || isClientReady)) {
        try {
          if (_uploadRecipeImage != null) {
            await _uploadRecipeImage(created.id, imageBytes);
          } else {
            final uuid = UuidValue.fromString(created.id);
            final data = ByteData.view(
              imageBytes.buffer,
              imageBytes.offsetInBytes,
              imageBytes.lengthInBytes,
            );
            await client.image.createMealRecipeImage(uuid, data);
          }
          AppImageCache.setMealRecipeImage(created.id, imageBytes);
        } catch (e) {
          throw RecipeImageSyncException(
            'Đã lưu công thức nhưng tải ảnh lên thất bại: $e',
          );
        }
      }

      return created;
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<Recipe> updateRecipe(
    Recipe recipe, {
    Uint8List? imageBytes,
    bool removeImage = false,
  }) async {
    try {
      final Recipe updated;
      if (mealRecipeRepository != null) {
        updated = await mealRecipeRepository!.updateRecipe(recipe);
      } else {
        updated = await repository.updateRecipe(recipe);
      }

      final index = _recipes.indexWhere((r) => r.id == updated.id);
      if (index != -1) {
        final list = List<Recipe>.from(_recipes);
        list[index] = updated;
        _recipes = list;
      }
      if (_selectedRecipe?.id == updated.id) {
        _selectedRecipe = updated;
      }
      notifyListeners();

      if (imageBytes != null && (_uploadRecipeImage != null || isClientReady)) {
        try {
          if (_uploadRecipeImage != null) {
            await _uploadRecipeImage(updated.id, imageBytes);
          } else {
            final uuid = UuidValue.fromString(updated.id);
            final data = ByteData.view(
              imageBytes.buffer,
              imageBytes.offsetInBytes,
              imageBytes.lengthInBytes,
            );
            await client.image.createMealRecipeImage(uuid, data);
          }
          AppImageCache.setMealRecipeImage(updated.id, imageBytes);
        } catch (e) {
          throw RecipeImageSyncException(
            'Đã lưu thông tin công thức nhưng cập nhật ảnh thất bại: $e',
          );
        }
      } else if (removeImage && (_deleteRecipeImage != null || isClientReady)) {
        try {
          if (_deleteRecipeImage != null) {
            await _deleteRecipeImage(updated.id);
          } else {
            final uuid = UuidValue.fromString(updated.id);
            await client.image.deleteMealRecipeImage(uuid);
          }
          AppImageCache.setMealRecipeImage(updated.id, null);
        } catch (e) {
          throw RecipeImageSyncException(
            'Đã lưu thông tin công thức nhưng xóa ảnh thất bại: $e',
          );
        }
      }

      return updated;
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removeRecipe(String recipeId) async {
    try {
      if (mealRecipeRepository != null) {
        await mealRecipeRepository!.deleteRecipe(recipeId);
      } else {
        await repository.removeRecipe(recipeId);
      }

      if (isClientReady) {
        try {
          final uuid = UuidValue.fromString(recipeId);
          await client.image.deleteMealRecipeImage(uuid);
          AppImageCache.setMealRecipeImage(recipeId, null);
        } catch (_) {}
      }

      _recipes = _recipes.where((r) => r.id != recipeId).toList();
      if (_selectedRecipe?.id == recipeId) {
        _selectedRecipe = null;
      }
      notifyListeners();
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleBookmark(
    String recipeId, {
    required bool isBookmarked,
  }) async {
    try {
      if (mealRecipeRepository != null) {
        if (isBookmarked) {
          await mealRecipeRepository!.unbookmarkRecipe(recipeId);
        } else {
          await mealRecipeRepository!.bookmarkRecipe(recipeId);
        }
        if (_currentScope == RecipeScope.saved) {
          await load();
        } else {
          notifyListeners();
        }
      }
    } catch (e) {
      _errorMessage = 'Không thể cập nhật đã lưu: $e';
      notifyListeners();
    }
  }
}
