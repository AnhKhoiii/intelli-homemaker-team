import 'dart:typed_data';

import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';

import '../../../shared/utils/catalog_fetch_helper.dart';
import '../domain/admin_access.dart';
import '../domain/admin_item.dart';
import 'admin_repositories.dart';

class ServerpodAdminUserRepository implements AdminUserRepository {
  ServerpodAdminUserRepository({required this.client});

  final Client client;

  @override
  Future<List<AdminItem>> list() async {
    final users = await client.userAdmin.listUsers(limit: 100);
    return Future.wait(
      users.map((u) async {
        final email = await client.userAdmin.getEmail(u.authUserId);
        final isAdmin = hasAdminScope(u.authUser?.scopeNames);
        return AdminItem(
          id: u.authUserId,
          name: email != null ? email.split('@').first : 'User #${u.id}',
          detail: email ?? u.authUserId.uuid,
          extra: isAdmin ? 'Quản trị viên' : 'Thành viên',
          active: !(u.authUser?.blocked ?? false),
        );
      }),
    );
  }

  @override
  Future<void> add(UserDraft draft) async {
    final found = await client.userAdmin.findByEmail(draft.email);
    if (found == null) {
      throw Exception('Không tìm thấy tài khoản với email ${draft.email}.');
    }
    if (draft.isAdmin) {
      await client.userAdmin.setAdminRole(found.authUserId, true);
    }
  }

  @override
  Future<void> setAdmin(UuidValue id, bool isAdmin) =>
      client.userAdmin.setAdminRole(id, isAdmin);

  @override
  Future<void> setBlocked(UuidValue id, bool blocked) =>
      client.userAdmin.setBlocked(id, blocked);

  @override
  Future<void> delete(UuidValue id) => client.userAdmin.deleteUser(id);
}

class ServerpodAdminFoodRepository implements AdminFoodRepository {
  ServerpodAdminFoodRepository({required this.client});

  final Client client;

  @override
  Future<List<AdminItem>> list() async {
    final foods = await fetchAllFoodItems(client);
    final categories = await fetchAllCategories(client);
    final categoryByFoodId = await fetchPrimaryCategoryByFoodId(
      client,
      categories,
    );
    return foods.map((f) {
      final foodUuid = f.id?.uuid;
      final category = foodUuid == null ? null : categoryByFoodId[foodUuid];
      final parsed = parseFoodDescription(f.description);
      return AdminItem(
        id: f.id,
        name: f.name,
        detail: category?.name ?? 'Chưa phân loại',
        extra: formatFoodExtra(
          unitName: parsed.unitName,
          description: parsed.description,
        ),
        categoryId: category?.id,
        unitName: parsed.unitName,
        description: parsed.description,
      );
    }).toList();
  }

  @override
  Future<UuidValue?> create(FoodDraft draft) async {
    final created = await client.foodItemAdmin.create(
      draft.name,
      description: encodeFoodDescription(
        unitName: draft.unitName,
        description: draft.description,
      ),
    );
    if (draft.categoryId != null && created.id != null) {
      await client.categoryAdmin.assignFoodItem(draft.categoryId!, created.id!);
    }
    return created.id;
  }

  @override
  Future<void> update(
    UuidValue id,
    FoodDraft draft, {
    required UuidValue? previousCategoryId,
  }) async {
    await client.foodItemAdmin.update(
      id,
      draft.name,
      description: encodeFoodDescription(
        unitName: draft.unitName,
        description: draft.description,
      ),
    );
    await _syncCategoryLink(
      foodId: id,
      oldCategoryId: previousCategoryId,
      newCategoryId: draft.categoryId,
    );
  }

  @override
  Future<void> delete(UuidValue id) => client.foodItemAdmin.delete(id);

  Future<void> _syncCategoryLink({
    required UuidValue foodId,
    required UuidValue? oldCategoryId,
    required UuidValue? newCategoryId,
  }) async {
    if (oldCategoryId?.uuid == newCategoryId?.uuid) return;
    if (oldCategoryId != null) {
      try {
        await client.categoryAdmin.removeFoodItem(oldCategoryId, foodId);
      } catch (e) {
        final msg = e.toString();
        if (!msg.contains('404') && !msg.contains('không nằm trong danh mục')) {
          rethrow;
        }
      }
    }
    if (newCategoryId != null) {
      await client.categoryAdmin.assignFoodItem(newCategoryId, foodId);
    }
  }
}

class ServerpodAdminCategoryRepository implements AdminCategoryRepository {
  ServerpodAdminCategoryRepository({required this.client});

  final Client client;

  @override
  Future<List<AdminItem>> list() async {
    final categories = await fetchAllCategories(client);
    return categories
        .map(
          (c) => AdminItem(id: c.id, name: c.name, detail: c.description ?? ''),
        )
        .toList();
  }

  @override
  Future<UuidValue?> create(CategoryDraft draft) async {
    final created = await client.categoryAdmin.create(
      draft.name,
      description: draft.description,
    );
    return created.id;
  }

  @override
  Future<void> update(UuidValue id, CategoryDraft draft) => client.categoryAdmin
      .update(id, draft.name, description: draft.description);

  /// Server tự xóa mọi version ảnh của danh mục.
  @override
  Future<void> delete(UuidValue id) => client.categoryAdmin.delete(id);
}

class ServerpodAdminUnitRepository implements AdminUnitRepository {
  ServerpodAdminUnitRepository({required this.client});

  final Client client;

  @override
  Future<List<String>> listNames() async {
    final units = await client.measuringUnit.list(limit: 100);
    return units.map((u) => u.name.trim()).where((n) => n.isNotEmpty).toList();
  }
}

/// Danh sách công thức chỉ để xem. Thêm, sửa và xóa chưa nối với server
/// (giữ nguyên như bản trước khi refactor), nên các hàm đó không làm gì.
class ServerpodAdminRecipeRepository implements AdminRecipeRepository {
  ServerpodAdminRecipeRepository({required this.client});

  final Client client;

  @override
  Future<List<AdminItem>> list() async {
    final recipes = await client.mealRecipe.list(limit: 100);
    return recipes
        .map(
          (r) => AdminItem(
            id: r.id,
            name: 'Công thức #${r.id?.uuid.substring(0, 6) ?? ''}',
            detail: '${r.ingredients.length} nguyên liệu',
            extra: '${r.step.length} bước',
          ),
        )
        .toList();
  }

  @override
  Future<void> add(RecipeDraft draft) async {}

  @override
  Future<void> update(UuidValue id, RecipeDraft draft) async {}

  @override
  Future<void> delete(UuidValue id) async {}
}

class ServerpodAdminImageRepository implements AdminImageRepository {
  ServerpodAdminImageRepository({required this.client});

  final Client client;

  @override
  bool get isAvailable => true;

  @override
  Future<Uint8List?> fetch(AdminImageKind kind, UuidValue id) async {
    final data = switch (kind) {
      AdminImageKind.food => await client.image.getFoodItemImage(id),
      AdminImageKind.category => await client.image.getCategoryImage(id),
    };
    if (data == null) return null;
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  @override
  Future<void> upload(AdminImageKind kind, UuidValue id, Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    return switch (kind) {
      AdminImageKind.food => client.image.createFoodItemImage(id, data),
      AdminImageKind.category => client.image.createCategoryImage(id, data),
    };
  }

  @override
  Future<void> remove(AdminImageKind kind, UuidValue id) => switch (kind) {
    AdminImageKind.food => client.image.deleteFoodItemImage(id),
    AdminImageKind.category => client.image.deleteCategoryImage(id),
  };
}
