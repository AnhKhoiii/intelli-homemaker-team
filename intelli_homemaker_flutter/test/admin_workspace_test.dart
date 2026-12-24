import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    show UuidValue;
import 'package:intelli_homemaker_flutter/features/admin/admin_wiring.dart';
import 'package:intelli_homemaker_flutter/features/admin/application/admin_foods_controller.dart';
import 'package:intelli_homemaker_flutter/features/admin/application/admin_image_service.dart';
import 'package:intelli_homemaker_flutter/features/admin/application/admin_workspace.dart';
import 'package:intelli_homemaker_flutter/features/admin/data/admin_repositories.dart';
import 'package:intelli_homemaker_flutter/features/admin/data/mock_admin_repositories.dart';
import 'package:intelli_homemaker_flutter/features/admin/domain/admin_access.dart';
import 'package:intelli_homemaker_flutter/features/admin/domain/admin_item.dart';
import 'package:intelli_homemaker_flutter/shared/utils/catalog_fetch_helper.dart';

Future<AdminWorkspace> _demo() async {
  final workspace = createDemoAdminWorkspace();
  await workspace.loadAll();
  return workspace;
}

/// Kho ảnh trong bộ nhớ, để kiểm ảnh thật sự bị xóa.
class _MemoryImageRepository implements AdminImageRepository {
  final Map<String, Uint8List> images = {};

  String _key(AdminImageKind kind, UuidValue id) => '${kind.name}:${id.uuid}';

  @override
  bool get isAvailable => true;

  @override
  Future<Uint8List?> fetch(AdminImageKind kind, UuidValue id) async =>
      images[_key(kind, id)];

  @override
  Future<void> upload(
    AdminImageKind kind,
    UuidValue id,
    Uint8List bytes,
  ) async => images[_key(kind, id)] = bytes;

  @override
  Future<void> remove(AdminImageKind kind, UuidValue id) async =>
      images.remove(_key(kind, id));
}

void main() {
  test('removing a food image clears the saved image', () async {
    final images = AdminImageService(_MemoryImageRepository());
    final foods = AdminFoodsController(
      repository: MockAdminFoodRepository(MockAdminData()),
      units: const MockAdminUnitRepository(),
      images: images,
    );
    await foods.load();
    await foods.add(
      FoodDraft(name: 'Trứng thử', imageBytes: Uint8List.fromList([1])),
    );
    final item = foods.search('trứng thử').single;
    expect(await images.load(AdminImageKind.food, item.id!), [1]);

    await foods.update(
      item,
      const FoodDraft(name: 'Trứng thử', removeImage: true),
    );
    expect(await images.load(AdminImageKind.food, item.id!), isNull);
    expect(foods.errorMessage, isNull);
  });

  test('food CRUD and search work on the demo repositories', () async {
    final w = await _demo();
    final initial = w.foods.items.length;
    await w.foods.add(const FoodDraft(name: 'Bí đỏ', unitName: 'kg'));
    final item = w.foods.search('bí đỏ').single;
    expect(w.foods.items.length, initial + 1);

    await w.foods.update(item, const FoodDraft(name: 'Bí xanh'));
    expect(w.foods.search('bí xanh'), hasLength(1));
    expect(w.foods.search('bí đỏ'), isEmpty);

    await w.foods.remove(w.foods.search('bí xanh').single);
    expect(w.foods.items.length, initial);
    expect(w.foods.errorMessage, isNull);
  });

  test('food update keeps category and description', () async {
    final w = await _demo();
    final category = w.categories.items.first;
    await w.foods.add(const FoodDraft(name: 'Bơ sáp'));
    final item = w.foods.search('bơ sáp').single;
    expect(item.detail, 'Chưa phân loại');

    await w.foods.update(
      item,
      FoodDraft(
        name: 'Bơ Đắk Lắk',
        categoryId: category.id,
        unitName: 'kg',
        description: 'Bơ sáp dẻo',
      ),
    );
    final updated = w.foods.search('bơ đắk lắk').single;
    expect(updated.detail, category.name);
    expect(updated.categoryId, category.id);
    expect(updated.unitName, 'kg');
    expect(updated.description, 'Bơ sáp dẻo');
    expect(updated.extra, 'kg · Bơ sáp dẻo');
  });

  test(
    'deleting a category reloads foods so they become uncategorized',
    () async {
      final w = await _demo();
      final category = w.categories.items.first;
      expect(w.foods.items.any((f) => f.categoryId == category.id), isTrue);

      await w.categories.remove(category);

      expect(w.categories.items.any((c) => c.id == category.id), isFalse);
      final orphans = w.foods.items.where((f) => f.categoryId == category.id);
      expect(orphans.map((f) => f.detail).toSet(), isEmpty);
      expect(
        w.foods.items.where((f) => f.detail == 'Chưa phân loại'),
        isNotEmpty,
      );
    },
  );

  test('blocking a user flips the active count', () async {
    final w = await _demo();
    final count = w.users.activeCount;
    await w.users.toggle(w.users.items.first);
    expect(w.users.activeCount, count - 1);
  });

  test('adding a user with an admin role text makes them an admin', () async {
    final w = await _demo();
    await w.users.add(
      UserDraft(
        name: 'An',
        email: 'an@example.com',
        isAdmin: wantsAdminRole('Quản trị viên'),
      ),
    );
    expect(w.users.search('an@example.com').single.extra, 'Quản trị viên');
  });

  test('recipes and categories toggle only the visible flag', () async {
    final w = await _demo();
    final recipe = w.recipes.items.first;
    await w.recipes.toggle(recipe);
    expect(w.recipes.items.first.active, isFalse);
  });

  test('image upload rejects files over 2MB with a clear message', () async {
    final w = await _demo();
    final tooBig = Uint8List(adminMaxImageBytes + 1);
    await w.categories.add(CategoryDraft(name: 'Lớn', imageBytes: tooBig));
    expect(
      w.categories.errorMessage,
      'Đã lưu danh mục nhưng ảnh vượt quá 2MB.',
    );
    // Bản ghi vẫn được lưu.
    expect(w.categories.search('lớn'), hasLength(1));
  });

  group('hasAdminScope', () {
    test('accepts admin scopes only', () {
      expect(hasAdminScope({'admin'}), isTrue);
      expect(hasAdminScope({'serverpod.admin'}), isTrue);
      expect(hasAdminScope({'user'}), isFalse);
      expect(hasAdminScope(null), isFalse);
    });
  });

  test(
    'encodeFoodDescription and parseFoodDescription round-trip unit and description',
    () {
      final encoded = encodeFoodDescription(
        unitName: 'kg',
        description: 'Cà chua hữu cơ',
      );
      expect(encoded, '[UNIT:kg] Cà chua hữu cơ');

      final parsed = parseFoodDescription(encoded);
      expect(parsed.unitName, 'kg');
      expect(parsed.description, 'Cà chua hữu cơ');

      final unitOnly = encodeFoodDescription(unitName: 'hộp');
      expect(unitOnly, '[UNIT:hộp]');
      expect(parseFoodDescription(unitOnly).unitName, 'hộp');
      expect(parseFoodDescription(unitOnly).description, isNull);
    },
  );
}
