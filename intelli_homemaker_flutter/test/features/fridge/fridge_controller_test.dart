import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/food_catalog_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/food_catalog_item.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/fridge_item.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/fridge_item_draft.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/reminder_preferences.dart';

void main() {
  group('FridgeController & MockFridgeRepository (No 2.5D placement)', () {
    late MockFridgeRepository repository;
    late FridgeController controller;

    setUp(() {
      repository = MockFridgeRepository();
      controller = FridgeController(repository: repository);
    });

    test(
      'loads inventory fixtures and catalog successfully without mode state',
      () async {
        expect(controller.isLoading, isFalse);
        expect(controller.items, isEmpty);

        await controller.load();

        expect(controller.isLoading, isFalse);
        expect(controller.items.isNotEmpty, isTrue);
        expect(controller.catalogFoods.isNotEmpty, isTrue);
      },
    );

    test('updates search query and filters items', () async {
      await controller.load();

      controller.setSearchQuery('sữa');
      expect(controller.searchQuery, 'sữa');
      expect(
        controller.filteredItems.every(
          (item) =>
              item.name.toLowerCase().contains('sữa') ||
              item.note.toLowerCase().contains('sữa'),
        ),
        isTrue,
      );
    });

    test(
      'prevents duplicate food item add and succeeds for new food item without placement fields',
      () async {
        await controller.load();
        final existingFoodId = controller.items.first.foodId;

        final duplicateDraft = FridgeItemDraft(
          foodId: existingFoodId,
          quantity: 1,
          expiryDate: DateTime.now().add(const Duration(days: 3)),
          note: 'Hàng mới mua',
        );

        final duplicateResult = await controller.addItem(duplicateDraft);
        expect(duplicateResult, isFalse);

        final availableFood = controller.catalogFoods.firstWhere(
          (f) => !controller.items.any((item) => item.foodId == f.id),
        );

        final newDraft = FridgeItemDraft(
          foodId: availableFood.id,
          quantity: 2,
          expiryDate: DateTime.now().add(const Duration(days: 5)),
          note: 'Thực phẩm mới',
        );

        final newResult = await controller.addItem(newDraft);
        expect(newResult, isTrue);
        expect(
          controller.items.any((item) => item.foodId == availableFood.id),
          isTrue,
        );
      },
    );

    test('updates item and saves reminder preferences', () async {
      await controller.load();
      final item = controller.items.first;
      final updatedItem = item.copyWith(
        quantity: 5,
        note: 'Đã cập nhật số lượng',
      );

      await controller.updateItem(updatedItem);
      final found = controller.items.firstWhere((i) => i.id == item.id);
      expect(found.quantity, 5);
      expect(found.note, 'Đã cập nhật số lượng');

      final newPrefs = const ReminderPreferences(
        enabled: true,
        leadTimesInDays: {1, 3},
        reminderHour: 9,
        reminderMinute: 0,
        notificationEnabled: true,
      );
      await controller.savePreferences(newPrefs);
      expect(controller.preferences.enabled, isTrue);
      expect(controller.preferences.reminderHour, 9);
    });

    test('category and query compose and clear independently', () async {
      final customRepo = _CategoryTestFridgeRepository();
      final customController = FridgeController(repository: customRepo);
      await customController.load();

      customController.setCategory('Rau củ');
      customController.setSearchQuery('cà');
      expect(customController.filteredItems.map((item) => item.id), [
        'item_tomato',
      ]);
      customController.setSearchQuery('');
      expect(
        customController.filteredItems.every(
          (item) => item.foodId != 'food_milk',
        ),
        isTrue,
      );
      customController.setCategory(null);
      expect(
        customController.filteredItems.length,
        customController.items.length,
      );
    });

    test(
      'exposes distinct categories and unknown category returns empty',
      () async {
        await controller.load();
        expect(controller.categories, contains('Rau củ'));
        expect(controller.categories, contains('Sữa & Bơ sữa'));

        controller.setCategory('Không tồn tại');
        expect(controller.filteredItems, isEmpty);

        controller.clearFilters();
        expect(controller.selectedCategory, isNull);
        expect(controller.searchQuery, isEmpty);
        expect(controller.filteredItems.length, controller.items.length);
      },
    );

    test(
      'refreshCatalog loads newly added foods and categories from server catalog',
      () async {
        final dynamicCatalog = _MutableFoodCatalogRepository();
        final repo = _CategoryTestFridgeRepository();
        final serverBackedController = FridgeController(
          repository: repo,
          catalogRepository: dynamicCatalog,
        );

        await serverBackedController.load();
        expect(serverBackedController.catalogFoods.map((f) => f.name), [
          'Cà chua',
        ]);
        expect(serverBackedController.categories, contains('Rau củ'));

        // Mô phỏng admin vừa thêm danh mục & thực phẩm mới sau khi user mở app.
        dynamicCatalog.categories.add('Hải sản');
        dynamicCatalog.items.add(
          const FoodCatalogItem(
            id: 'food_salmon',
            name: 'Cá hồi Na Uy',
            categoryName: 'Hải sản',
            tracksQuantity: true,
            iconKey: 'food',
          ),
        );

        await serverBackedController.refreshCatalog();
        expect(serverBackedController.isRefreshingCatalog, isFalse);
        expect(
          serverBackedController.catalogFoods.map((f) => f.name),
          contains('Cá hồi Na Uy'),
        );
        expect(serverBackedController.categories, contains('Hải sản'));
      },
    );
  });
}

class _MutableFoodCatalogRepository implements FoodCatalogRepository {
  final List<FoodCatalogItem> items = [
    const FoodCatalogItem(
      id: 'food_tomato',
      name: 'Cà chua',
      categoryName: 'Rau củ',
      tracksQuantity: true,
      iconKey: 'tomato',
    ),
  ];
  final List<String> categories = ['Rau củ'];

  @override
  Future<FoodCatalogItem?> getById(String id) async =>
      items.where((e) => e.id == id).firstOrNull;

  @override
  Future<List<String>> listCategories() async => List.of(categories);

  @override
  Future<List<String>> listMeasuringUnits() async => ['kg', 'g'];

  @override
  Future<List<FoodCatalogItem>> searchCatalog({
    String? query,
    int? limit,
    int? offset,
  }) async => List.of(items);
}

class _CategoryTestFridgeRepository implements MockFridgeRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<List<FoodCatalogItem>> getCatalogFoods() async {
    return [
      const FoodCatalogItem(
        id: 'food_tomato',
        name: 'Cà chua',
        categoryName: 'Rau củ',
        tracksQuantity: true,
        iconKey: 'tomato',
      ),
      const FoodCatalogItem(
        id: 'food_milk',
        name: 'Sữa tươi',
        categoryName: 'Sữa & Bơ sữa',
        tracksQuantity: true,
        iconKey: 'milk',
      ),
    ];
  }

  @override
  Future<List<FridgeItem>> getFridgeItems() async {
    return [
      FridgeItem(
        id: 'item_tomato',
        foodId: 'food_tomato',
        name: 'Cà chua',
        iconKey: 'tomato',
        quantity: 3,
        note: '',
      ),
      FridgeItem(
        id: 'item_milk',
        foodId: 'food_milk',
        name: 'Sữa tươi',
        iconKey: 'milk',
        quantity: 1,
        note: '',
      ),
    ];
  }

  @override
  Future<ReminderPreferences> getReminderPreferences() async {
    return const ReminderPreferences();
  }
}
