import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/user_profile_lookup.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/image_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Công thức người hỏi được xem, tách theo nguồn để xếp hạng gợi ý.
typedef HomeAndPublicRecipes = ({
  List<MealRecipe> home,
  List<MealRecipe> public,
});

/// Nghiệp vụ công thức nấu ăn ([MealRecipe]).
class MealRecipeService {
  static const int maxStepLength = 2000;
  static const int maxRecentRecipes = 5;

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
    final enriched = await _attachCreatorNames(session, [created]);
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
    final enriched = await _attachCreatorNames(session, [updated]);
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
    await ImageService().deleteAll(session, ImagePaths.mealRecipe(id));

    // Xóa công thức
    await MealRecipe.db.deleteRow(session, existing);
  }

  Future<MealRecipe?> getById(Session session, UuidValue id) async {
    final row = await MealRecipe.db.findById(session, id);
    if (row == null) return null;
    final enriched = await _attachCreatorNames(session, [row]);
    return enriched.first;
  }

  Future<bool> canRead(
    Session session,
    MealRecipe recipe, {
    required int appUserId,
    required bool isAdmin,
    FamilyGroupService? familyGroups,
  }) async {
    if (isAdmin || recipe.isPublic || recipe.creatorId == appUserId) {
      return true;
    }
    if (recipe.familyGroupId != null) {
      final groups = familyGroups ?? FamilyGroupService();
      return groups.isMember(session, recipe.familyGroupId!, appUserId);
    }
    return false;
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
    return _attachCreatorNames(session, rows);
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
    return _attachCreatorNames(session, rows);
  }

  /// Công thức dùng để gợi ý món cho [appUserId] đang chọn [familyGroupId].
  /// Người gọi phải đã được kiểm tra là thành viên của gia đình đó.
  ///
  /// Nhóm nhà mình gồm công thức của tôi, của gia đình đang chọn và đã lưu mà
  /// còn quyền xem. Mỗi công thức chỉ xuất hiện một lần, mới nhất trước.
  Future<HomeAndPublicRecipes> listForSuggestion(
    Session session, {
    required int appUserId,
    required UuidValue familyGroupId,
    int homeLimit = 500,
    int publicLimit = 500,
  }) async {
    final own = await MealRecipe.db.find(
      session,
      where: (t) =>
          t.creatorId.equals(appUserId) | t.familyGroupId.equals(familyGroupId),
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
      limit: homeLimit,
    );
    final saved = await _listReadableBookmarks(session, appUserId, homeLimit);

    final byId = {
      for (final r in [...own, ...saved]) r.id!: r,
    };
    final home = byId.values.toList()
      ..sort((a, b) {
        final order = b.createdAt!.compareTo(a.createdAt!);
        return order != 0 ? order : b.id!.uuid.compareTo(a.id!.uuid);
      });
    final kept = home.take(homeLimit).toList();
    final keptIds = {for (final r in kept) r.id!};

    final shared = await MealRecipe.db.find(
      session,
      where: (t) {
        final expr = t.isPublic.equals(true);
        return keptIds.isEmpty ? expr : expr & t.id.notInSet(keptIds);
      },
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
      limit: publicLimit,
    );
    return (home: kept, public: shared);
  }

  /// Công thức đã lưu, lọc theo đúng luật [canRead] với người thường.
  Future<List<MealRecipe>> _listReadableBookmarks(
    Session session,
    int appUserId,
    int limit,
  ) async {
    final bookmarks = await MealRecipeBookmark.db.find(
      session,
      where: (t) => t.appUserId.equals(appUserId),
    );
    if (bookmarks.isEmpty) return [];
    return _findReadable(
      session,
      appUserId,
      bookmarks.map((b) => b.recipeId).whereType<UuidValue>().toSet(),
      limit,
    );
  }

  /// Công thức của các thẻ món app đang hiện, giữ thứ tự [ids]. Id người dùng
  /// không còn quyền xem bị bỏ im lặng.
  Future<List<MealRecipe>> listRecentReadable(
    Session session, {
    required int appUserId,
    required List<UuidValue> ids,
  }) async {
    final wanted = ids.toSet().take(maxRecentRecipes).toList();
    if (wanted.isEmpty) return [];
    final rows = await _findReadable(
      session,
      appUserId,
      wanted.toSet(),
      maxRecentRecipes,
    );
    final byId = {for (final recipe in rows) recipe.id!: recipe};
    return [for (final id in wanted) ?byId[id]];
  }

  /// Trong [ids], các công thức đọc được theo đúng luật [canRead] với người
  /// thường.
  Future<List<MealRecipe>> _findReadable(
    Session session,
    int appUserId,
    Set<UuidValue> ids,
    int limit,
  ) async {
    final memberships = await FamilyGroupAppUser.db.find(
      session,
      where: (t) => t.appUserId.equals(appUserId),
    );
    final familyIds = memberships
        .map((m) => m.familyGroupId)
        .whereType<UuidValue>()
        .toSet();
    return MealRecipe.db.find(
      session,
      where: (t) {
        var readable = t.isPublic.equals(true) | t.creatorId.equals(appUserId);
        if (familyIds.isNotEmpty) {
          readable = readable | t.familyGroupId.inSet(familyIds);
        }
        return t.id.inSet(ids) & readable;
      },
      orderByList: (t) => [t.createdAt.desc(), t.id.desc()],
      limit: limit,
    );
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
    return _attachCreatorNames(session, rows);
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
    return _attachCreatorNames(session, rows);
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
    return _attachCreatorNames(session, rows);
  }

  Future<List<MealRecipe>> listSaved(
    Session session,
    int appUserId, {
    int? limit,
    int? offset,
  }) async {
    final bookmarks = await MealRecipeBookmark.db.find(
      session,
      where: (t) => t.appUserId.equals(appUserId),
      orderByList: (t) => [t.createdAt.desc()],
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
    final recipeIds = bookmarks.map((b) => b.recipeId).toList();
    if (recipeIds.isEmpty) return [];

    final recipes = await MealRecipe.db.find(
      session,
      where: (t) => t.id.inSet(recipeIds.toSet()),
    );

    // Sắp xếp theo thứ tự bookmark mới nhất
    final idMap = {for (final r in recipes) r.id: r};
    final ordered = <MealRecipe>[];
    for (final id in recipeIds) {
      final r = idMap[id];
      if (r != null) ordered.add(r);
    }
    return _attachCreatorNames(session, ordered);
  }

  Future<List<MealRecipe>> _attachCreatorNames(
    Session session,
    List<MealRecipe> recipes,
  ) async {
    final creatorIds = recipes.map((r) => r.creatorId).whereType<int>().toSet();
    if (creatorIds.isEmpty) return recipes;
    final infoByUser = await UserProfileLookupHelper.resolveByAppUserIds(
      session,
      creatorIds,
    );
    return [
      for (final r in recipes)
        if (r.creatorId != null &&
            infoByUser[r.creatorId!]?.displayName != null)
          r.copyWith(creatorName: infoByUser[r.creatorId!]!.displayName)
        else
          r,
    ];
  }

  Future<MealRecipeBookmark> saveBookmark(
    Session session,
    int appUserId,
    UuidValue recipeId,
  ) async {
    final recipe = await MealRecipe.db.findById(session, recipeId);
    if (recipe == null) {
      throw const NotFoundException('Công thức không tồn tại.');
    }
    final existing = await _findBookmark(session, appUserId, recipeId);
    if (existing != null) return existing;

    try {
      return await MealRecipeBookmark.db.insertRow(
        session,
        MealRecipeBookmark(recipeId: recipeId, appUserId: appUserId),
      );
    } on DatabaseException {
      // Unique index (appUserId, recipeId): request song song đã lưu trước.
      final saved = await _findBookmark(session, appUserId, recipeId);
      if (saved != null) return saved;
      rethrow;
    }
  }

  Future<MealRecipeBookmark?> _findBookmark(
    Session session,
    int appUserId,
    UuidValue recipeId,
  ) {
    return MealRecipeBookmark.db.findFirstRow(
      session,
      where: (t) => t.appUserId.equals(appUserId) & t.recipeId.equals(recipeId),
    );
  }

  Future<bool> removeBookmark(
    Session session,
    int appUserId,
    UuidValue recipeId,
  ) async {
    final deleted = await MealRecipeBookmark.db.deleteWhere(
      session,
      where: (t) => t.appUserId.equals(appUserId) & t.recipeId.equals(recipeId),
    );
    return deleted.isNotEmpty;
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
