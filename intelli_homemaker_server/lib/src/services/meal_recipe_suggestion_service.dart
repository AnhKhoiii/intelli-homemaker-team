import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

/// Công thức người hỏi được xem, tách theo nguồn để xếp hạng gợi ý.
typedef HomeAndPublicRecipes = ({
  List<MealRecipe> home,
  List<MealRecipe> public,
});

/// Chọn công thức để trợ lý gợi ý món. Chỉ đọc, và chỉ trả công thức người hỏi
/// được xem.
class MealRecipeSuggestionService {
  static const int maxRecentRecipes = 5;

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

  /// Công thức đã lưu, lọc theo đúng luật `MealRecipeAccess.requireReadable` với người thường.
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

  /// Trong [ids], các công thức đọc được theo đúng luật `MealRecipeAccess.requireReadable` với người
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
}
