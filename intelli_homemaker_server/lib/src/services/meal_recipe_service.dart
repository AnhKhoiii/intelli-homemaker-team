import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/meal_recipe_creator_names.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/services/image_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Nghiệp vụ công thức nấu ăn ([MealRecipe]): thêm, sửa, xóa và liệt kê.
///
/// Đánh dấu lưu nằm ở `MealRecipeBookmarkService`, công thức cho trợ lý ở
/// `MealRecipeSuggestionService`, quyền xem ở `MealRecipeAccess`.
class MealRecipeService {
  MealRecipeService({ImageService? images})
    : _images = images ?? ImageService();

  final ImageService _images;

  static const int maxStepLength = 2000;

  Future<MealRecipe> create(
    Session session,
    MealRecipe recipe, {
    int? creatorId,
  }) async {
    if (recipe.ingredients.isEmpty) {
      throw const ValidationException('Công thức cần ít nhất một nguyên liệu.');
    }
    if (recipe.step.isEmpty) {
      throw const ValidationException('Công thức cần ít nhất một bước.');
    }

    final ingredients = await _resolveIngredients(session, recipe.ingredients);
    final steps = _cleanSteps(recipe.step);

    final created = await MealRecipe.db.insertRow(
      session,
      MealRecipe(
        name: recipe.name.trim().isEmpty ? 'Công thức mới' : recipe.name.trim(),
        description: recipe.description?.trim(),
        mealType: recipe.mealType ?? 'dinner',
        prepTimeMinutes: recipe.prepTimeMinutes ?? 30,
        servings: recipe.servings ?? 2,
        creatorId: creatorId ?? recipe.creatorId,
        familyGroupId: recipe.familyGroupId,
        isPublic: recipe.isPublic,
        ingredients: ingredients,
        step: steps,
      ),
    );
    final enriched = await attachCreatorNames(session, [created]);
    return enriched.first;
  }

  Future<MealRecipe> update(
    Session session,
    MealRecipe recipe, {
    int? currentUserId,
    bool isAdmin = false,
  }) async {
    final existing = await MealRecipe.db.findById(session, recipe.id!);
    if (existing == null) {
      throw const NotFoundException('Công thức không tồn tại.');
    }

    if (!isAdmin && existing.creatorId != currentUserId) {
      throw const ForbiddenException('Bạn không có quyền sửa công thức này.');
    }

    final ingredients = await _resolveIngredients(session, recipe.ingredients);
    final steps = _cleanSteps(recipe.step);

    final updated = await MealRecipe.db.updateRow(
      session,
      existing.copyWith(
        name: recipe.name.trim().isEmpty ? existing.name : recipe.name.trim(),
        description: recipe.description?.trim(),
        mealType: recipe.mealType,
        prepTimeMinutes: recipe.prepTimeMinutes,
        servings: recipe.servings,
        familyGroupId: recipe.familyGroupId,
        isPublic: recipe.isPublic,
        ingredients: ingredients,
        step: steps,
      ),
    );
    final enriched = await attachCreatorNames(session, [updated]);
    return enriched.first;
  }

  Future<void> delete(
    Session session,
    UuidValue id, {
    int? currentUserId,
    bool isAdmin = false,
  }) async {
    final existing = await MealRecipe.db.findById(session, id);
    if (existing == null) {
      throw const NotFoundException('Công thức không tồn tại.');
    }

    if (!isAdmin && existing.creatorId != currentUserId) {
      throw const ForbiddenException('Bạn không có quyền xóa công thức này.');
    }

    // Xóa bookmarks liên quan
    await MealRecipeBookmark.db.deleteWhere(
      session,
      where: (t) => t.recipeId.equals(id),
    );

    // Xóa các version ảnh
    await _images.deleteAll(session, ImagePaths.mealRecipe(id));

    // Xóa công thức
    await MealRecipe.db.deleteRow(session, existing);
  }

  Future<MealRecipe?> getById(Session session, UuidValue id) async {
    final row = await MealRecipe.db.findById(session, id);
    if (row == null) return null;
    final enriched = await attachCreatorNames(session, [row]);
    return enriched.first;
  }

  /// Công thức mới nhất trước.
  Future<List<MealRecipe>> list(
    Session session, {
    int? limit,
    int? offset,
  }) async {
    final rows = await MealRecipe.db.find(
      session,
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
    return attachCreatorNames(session, rows);
  }

  /// Các công thức người dùng được phép xem (công khai, tự tạo, hoặc thuộc nhóm gia đình).
  Future<List<MealRecipe>> listVisibleForUser(
    Session session, {
    required int appUserId,
    required Set<UuidValue> familyGroupIds,
    int? limit,
    int? offset,
  }) async {
    final rows = await MealRecipe.db.find(
      session,
      where: (t) {
        var expr = t.isPublic.equals(true) | t.creatorId.equals(appUserId);
        if (familyGroupIds.isNotEmpty) {
          expr = expr | t.familyGroupId.inSet(familyGroupIds);
        }
        return expr;
      },
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
    return attachCreatorNames(session, rows);
  }

  Future<List<MealRecipe>> listMine(
    Session session,
    int creatorId, {
    int? limit,
    int? offset,
  }) async {
    final rows = await MealRecipe.db.find(
      session,
      where: (t) => t.creatorId.equals(creatorId),
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
    return attachCreatorNames(session, rows);
  }

  Future<List<MealRecipe>> listFamily(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    final rows = await MealRecipe.db.find(
      session,
      where: (t) => t.familyGroupId.equals(familyGroupId),
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
    return attachCreatorNames(session, rows);
  }

  Future<List<MealRecipe>> listPublic(
    Session session, {
    String? search,
    int? limit,
    int? offset,
  }) async {
    final rows = await MealRecipe.db.find(
      session,
      where: (t) {
        var expr = t.isPublic.equals(true);
        if (search != null && search.trim().isNotEmpty) {
          expr = expr & t.name.ilike('%${search.trim()}%');
        }
        return expr;
      },
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
    return attachCreatorNames(session, rows);
  }

  Future<List<FoodItemInstance>> _resolveIngredients(
    Session session,
    List<FoodItemInstance> requested,
  ) async {
    final foodIds = <UuidValue>{};
    final unitIds = <UuidValue>{};

    for (final item in requested) {
      final fid = item.foodItem?.id;
      if (fid == null) {
        throw const ValidationException('Mỗi nguyên liệu phải có foodItem.id.');
      }
      if (item.quantity <= 0) {
        throw const ValidationException('Số lượng nguyên liệu phải lớn hơn 0.');
      }
      foodIds.add(fid);

      final uid = item.measuringUnit?.id;
      if (uid != null) unitIds.add(uid);
    }

    final foods = await FoodItem.db.find(
      session,
      where: (t) => t.id.inSet(foodIds),
    );
    if (foods.length != foodIds.length) {
      throw const ValidationException(
        'Một hoặc nhiều thực phẩm không tồn tại trong hệ thống.',
      );
    }
    final foodMap = {for (final f in foods) f.id!: f};

    Map<UuidValue, MeasuringUnit> unitMap = const {};
    if (unitIds.isNotEmpty) {
      final units = await MeasuringUnit.db.find(
        session,
        where: (t) => t.id.inSet(unitIds),
      );
      if (units.length != unitIds.length) {
        throw const ValidationException(
          'Một hoặc nhiều đơn vị đo không tồn tại trong hệ thống.',
        );
      }
      unitMap = {for (final u in units) u.id!: u};
    }

    return [
      for (final req in requested)
        FoodItemInstance(
          foodItem: foodMap[req.foodItem!.id!]!,
          quantity: req.quantity,
          measuringUnit: req.measuringUnit?.id != null
              ? unitMap[req.measuringUnit!.id!]
              : null,
        ),
    ];
  }

  List<MealRecipeStep> _cleanSteps(List<MealRecipeStep> requested) {
    final cleaned = <MealRecipeStep>[];
    for (final step in requested) {
      final desc = step.description?.trim();
      if (desc == null || desc.isEmpty) {
        throw const ValidationException(
          'Nội dung bước nấu không được để trống.',
        );
      }
      if (desc.length > maxStepLength) {
        throw const ValidationException(
          'Nội dung mỗi bước không vượt quá $maxStepLength ký tự.',
        );
      }
      cleaned.add(MealRecipeStep(description: desc));
    }
    return cleaned;
  }
}
