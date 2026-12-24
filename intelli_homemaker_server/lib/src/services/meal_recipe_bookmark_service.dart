import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/meal_recipe_creator_names.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Công thức người dùng đánh dấu lưu ([MealRecipeBookmark]).
///
/// Người gọi phải đã được kiểm tra quyền xem công thức.
class MealRecipeBookmarkService {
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
    return attachCreatorNames(session, ordered);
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
}
