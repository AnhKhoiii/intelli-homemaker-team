import 'dart:typed_data';

import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    show UuidValue;

import '../domain/admin_item.dart';
import 'admin_repositories.dart';

/// Dữ liệu minh họa dùng chung cho các bản Mock, để thực phẩm tra được tên
/// danh mục như server làm.
class MockAdminData {
  MockAdminData() {
    final veg = newId();
    final dairy = newId();
    final meat = newId();
    categories.addAll([
      AdminItem(id: veg, name: 'Rau củ', detail: 'Rau xanh và củ quả'),
      AdminItem(
        id: dairy,
        name: 'Trứng & sữa',
        detail: 'Trứng, sữa và chế phẩm',
      ),
      AdminItem(id: meat, name: 'Thịt & hải sản', detail: 'Thịt tươi, cá, tôm'),
    ]);
    foods.addAll([
      AdminItem(id: newId(), name: 'Cà chua', categoryId: veg, unitName: 'kg'),
      AdminItem(
        id: newId(),
        name: 'Trứng gà',
        categoryId: dairy,
        unitName: 'quả',
      ),
      AdminItem(
        id: newId(),
        name: 'Thịt heo',
        categoryId: meat,
        unitName: 'kg',
      ),
      AdminItem(
        id: newId(),
        name: 'Sữa tươi',
        categoryId: dairy,
        unitName: 'hộp',
      ),
      AdminItem(
        id: newId(),
        name: 'Cải bó xôi',
        categoryId: veg,
        unitName: 'bó',
      ),
    ]);
    users.addAll([
      AdminItem(
        id: newId(),
        name: 'Nguyễn Minh Anh',
        detail: 'minhanh@example.com',
        extra: 'Thành viên',
      ),
      AdminItem(
        id: newId(),
        name: 'Trần Gia Huy',
        detail: 'giahuy@example.com',
        extra: 'Thành viên',
      ),
      AdminItem(
        id: newId(),
        name: 'Lê Thu Hà',
        detail: 'thuha@example.com',
        extra: 'Thành viên',
      ),
      AdminItem(
        id: newId(),
        name: 'Phạm Hoàng Nam',
        detail: 'hoangnam@example.com',
        extra: 'Thành viên',
        active: false,
      ),
    ]);
    recipes.addAll([
      AdminItem(
        id: newId(),
        name: 'Canh cà chua trứng',
        detail: 'Món canh',
        extra: '20 phút',
      ),
      AdminItem(
        id: newId(),
        name: 'Thịt kho trứng',
        detail: 'Món chính',
        extra: '45 phút',
      ),
      AdminItem(
        id: newId(),
        name: 'Salad rau củ',
        detail: 'Món khai vị',
        extra: '15 phút',
      ),
    ]);
  }

  final users = <AdminItem>[];
  final categories = <AdminItem>[];
  final foods = <AdminItem>[];
  final recipes = <AdminItem>[];

  int _next = 0;

  UuidValue newId() => UuidValue.fromString(
    '00000000-0000-4000-8000-${(++_next).toString().padLeft(12, '0')}',
  );
}

int _indexOf(List<AdminItem> list, UuidValue id) =>
    list.indexWhere((e) => e.id?.uuid == id.uuid);

class MockAdminUserRepository implements AdminUserRepository {
  MockAdminUserRepository(this.data);

  final MockAdminData data;

  @override
  Future<List<AdminItem>> list() async => List.of(data.users);

  @override
  Future<void> add(UserDraft draft) async {
    data.users.add(
      AdminItem(
        id: data.newId(),
        name: draft.name,
        detail: draft.email,
        extra: draft.isAdmin ? 'Quản trị viên' : 'Thành viên',
      ),
    );
  }

  @override
  Future<void> setAdmin(UuidValue id, bool isAdmin) async {
    final i = _indexOf(data.users, id);
    if (i < 0) return;
    final u = data.users[i];
    data.users[i] = AdminItem(
      id: u.id,
      name: u.name,
      detail: u.detail,
      extra: isAdmin ? 'Quản trị viên' : 'Thành viên',
      active: u.active,
    );
  }

  @override
  Future<void> setBlocked(UuidValue id, bool blocked) async {
    final i = _indexOf(data.users, id);
    if (i >= 0) data.users[i] = data.users[i].copyWith(active: !blocked);
  }

  @override
  Future<void> delete(UuidValue id) async {
    data.users.removeWhere((e) => e.id?.uuid == id.uuid);
  }
}

class MockAdminFoodRepository implements AdminFoodRepository {
  MockAdminFoodRepository(this.data);

  final MockAdminData data;

  @override
  Future<List<AdminItem>> list() async => [
    for (final f in data.foods)
      AdminItem(
        id: f.id,
        name: f.name,
        detail: _categoryName(f.categoryId),
        extra: formatFoodExtra(
          unitName: f.unitName,
          description: f.description,
        ),
        active: f.active,
        categoryId: f.categoryId,
        unitName: f.unitName,
        description: f.description,
      ),
  ];

  String _categoryName(UuidValue? id) {
    if (id == null) return 'Chưa phân loại';
    final i = _indexOf(data.categories, id);
    return i < 0 ? 'Chưa phân loại' : data.categories[i].name;
  }

  @override
  Future<UuidValue?> create(FoodDraft draft) async {
    final id = data.newId();
    data.foods.add(_fromDraft(id, draft));
    return id;
  }

  @override
  Future<void> update(
    UuidValue id,
    FoodDraft draft, {
    required UuidValue? previousCategoryId,
  }) async {
    final i = _indexOf(data.foods, id);
    if (i >= 0) data.foods[i] = _fromDraft(id, draft);
  }

  @override
  Future<void> delete(UuidValue id) async {
    data.foods.removeWhere((e) => e.id?.uuid == id.uuid);
  }

  AdminItem _fromDraft(UuidValue id, FoodDraft draft) {
    final desc = draft.description?.trim();
    return AdminItem(
      id: id,
      name: draft.name,
      categoryId: draft.categoryId,
      unitName: draft.unitName,
      description: desc == null || desc.isEmpty ? null : desc,
    );
  }
}

class MockAdminCategoryRepository implements AdminCategoryRepository {
  MockAdminCategoryRepository(this.data);

  final MockAdminData data;

  @override
  Future<List<AdminItem>> list() async => List.of(data.categories);

  @override
  Future<UuidValue?> create(CategoryDraft draft) async {
    final id = data.newId();
    data.categories.add(
      AdminItem(id: id, name: draft.name, detail: draft.description ?? ''),
    );
    return id;
  }

  @override
  Future<void> update(UuidValue id, CategoryDraft draft) async {
    final i = _indexOf(data.categories, id);
    if (i >= 0) {
      data.categories[i] = AdminItem(
        id: id,
        name: draft.name,
        detail: draft.description ?? '',
      );
    }
  }

  @override
  Future<void> delete(UuidValue id) async {
    data.categories.removeWhere((e) => e.id?.uuid == id.uuid);
    // Như server: thực phẩm của danh mục bị xóa trở thành chưa phân loại.
    for (var i = 0; i < data.foods.length; i++) {
      final f = data.foods[i];
      if (f.categoryId?.uuid != id.uuid) continue;
      data.foods[i] = AdminItem(
        id: f.id,
        name: f.name,
        active: f.active,
        unitName: f.unitName,
        description: f.description,
      );
    }
  }
}

/// Chưa có đơn vị đo nào; form thực phẩm dùng danh sách đơn vị mặc định.
class MockAdminUnitRepository implements AdminUnitRepository {
  const MockAdminUnitRepository();

  @override
  Future<List<String>> listNames() async => const [];
}

class MockAdminRecipeRepository implements AdminRecipeRepository {
  MockAdminRecipeRepository(this.data);

  final MockAdminData data;

  @override
  Future<List<AdminItem>> list() async => List.of(data.recipes);

  @override
  Future<void> add(RecipeDraft draft) async {
    data.recipes.add(
      AdminItem(
        id: data.newId(),
        name: draft.name,
        detail: draft.detail,
        extra: draft.extra,
      ),
    );
  }

  @override
  Future<void> update(UuidValue id, RecipeDraft draft) async {
    final i = _indexOf(data.recipes, id);
    if (i >= 0) {
      data.recipes[i] = AdminItem(
        id: id,
        name: draft.name,
        detail: draft.detail,
        extra: draft.extra,
      );
    }
  }

  @override
  Future<void> delete(UuidValue id) async {
    data.recipes.removeWhere((e) => e.id?.uuid == id.uuid);
  }
}

/// Bản dùng khi chưa kết nối server: không có ảnh nào.
class OfflineAdminImageRepository implements AdminImageRepository {
  const OfflineAdminImageRepository();

  @override
  bool get isAvailable => false;

  @override
  Future<Uint8List?> fetch(AdminImageKind kind, UuidValue id) async => null;

  @override
  Future<void> upload(
    AdminImageKind kind,
    UuidValue id,
    Uint8List bytes,
  ) async {}

  @override
  Future<void> remove(AdminImageKind kind, UuidValue id) async {}
}
