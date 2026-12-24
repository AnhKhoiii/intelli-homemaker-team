import 'package:flutter_test/flutter_test.dart';
import 'dart:typed_data';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'package:intelli_homemaker_flutter/features/admin/admin_store.dart';
import 'package:intelli_homemaker_flutter/shared/utils/catalog_fetch_helper.dart';

void main() {
  test('removing a food image clears the saved image', () async {
    final store = AdminStore();
    final item = AdminItem(
      name: 'Egg',
      detail: 'Food',
      extra: 'item',
      imageBytes: Uint8List.fromList([1]),
    );
    await store.update(
      AdminSection.foods,
      item,
      name: item.name,
      detail: item.detail,
      extra: item.extra,
      removeImage: true,
    );
    expect(item.imageBytes, isNull);
  });
  test('catalog CRUD and search update mock data', () {
    final store = AdminStore();
    final initial = store.foods.length;
    final item = AdminItem(name: 'Bí đỏ', detail: 'Rau củ', extra: 'kg');
    store.add(AdminSection.foods, item);
    expect(store.search(AdminSection.foods, 'bí đỏ'), contains(item));
    store.update(
      AdminSection.foods,
      item,
      name: 'Bí xanh',
      detail: 'Rau củ',
      extra: 'kg',
    );
    expect(store.search(AdminSection.foods, 'bí xanh'), contains(item));
    store.remove(AdminSection.foods, item);
    expect(store.foods.length, initial);
  });
  test('status changes are reflected in active count', () {
    final store = AdminStore();
    final user = store.users.first;
    final count = store.activeUsers;
    store.toggle(user);
    expect(store.activeUsers, count - 1);
  });

  test(
    'food update preserves categoryId and description when changed',
    () async {
      final store = AdminStore();
      final catId = UuidValue.fromString(
        '018e0000-0000-7000-8000-000000000010',
      );
      final item = AdminItem(
        name: 'Bơ sáp',
        detail: 'Chưa phân loại',
        extra: 'Thực phẩm hệ thống',
      );
      await store.add(AdminSection.foods, item);
      await store.update(
        AdminSection.foods,
        item,
        name: 'Bơ Đắk Lắk',
        detail: 'Trái cây',
        extra: 'Bơ sáp dẻo',
        categoryId: catId,
        description: 'Bơ sáp dẻo',
        updateCategoryLink: true,
      );
      expect(item.name, 'Bơ Đắk Lắk');
      expect(item.detail, 'Trái cây');
      expect(item.categoryId, catId);
      expect(item.description, 'Bơ sáp dẻo');
    },
  );

  test(
    'food update preserves categoryId and description when changed',
    () async {
      final store = AdminStore();
      final catId = UuidValue.fromString(
        '018e0000-0000-7000-8000-000000000010',
      );
      final item = AdminItem(
        name: 'Bơ sáp',
        detail: 'Chưa phân loại',
        extra: 'Thực phẩm hệ thống',
      );
      await store.add(AdminSection.foods, item);
      await store.update(
        AdminSection.foods,
        item,
        name: 'Bơ Đắk Lắk',
        detail: 'Trái cây',
        extra: 'kg · Bơ sáp dẻo',
        categoryId: catId,
        unitName: 'kg',
        description: 'Bơ sáp dẻo',
        updateCategoryLink: true,
        updateUnit: true,
      );
      expect(item.name, 'Bơ Đắk Lắk');
      expect(item.detail, 'Trái cây');
      expect(item.categoryId, catId);
      expect(item.unitName, 'kg');
      expect(item.description, 'Bơ sáp dẻo');
    },
  );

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
