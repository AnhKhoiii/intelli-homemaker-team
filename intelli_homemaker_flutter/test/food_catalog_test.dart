import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/food_catalog_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_food_catalog_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/food_catalog_item.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/fridge_item_draft.dart';

class FailingFoodCatalogRepository implements FoodCatalogRepository {
  bool shouldFail = true;

  @override
  Future<List<FoodCatalogItem>> searchCatalog({
    String? query,
    int? limit,
    int? offset,
  }) async {
    if (shouldFail) throw Exception('Server catalog error');
    return [];
  }

  @override
  Future<FoodCatalogItem?> getById(String id) async {
    if (shouldFail) throw Exception('Get food item error');
    return null;
  }

  @override
  Future<List<String>> listCategories() async {
    if (shouldFail) throw Exception('Get categories error');
    return [];
  }

  @override
  Future<List<String>> listMeasuringUnits() async {
    if (shouldFail) throw Exception('Get units error');
    return [];
  }
}

void main() {
  group('MockFoodCatalogRepository', () {
    late MockFoodCatalogRepository repository;

    setUp(() {
      repository = MockFoodCatalogRepository();
    });

    test('searchCatalog with empty query returns all default items', () async {
      final items = await repository.searchCatalog();
      expect(items, isNotEmpty);
      expect(items.length, greaterThanOrEqualTo(3));
    });

    test('searchCatalog with query filters items case-insensitively', () async {
      final results = await repository.searchCatalog(query: 'trứng');
      expect(results, isNotEmpty);
      expect(
        results.every((item) => item.name.toLowerCase().contains('trứng')),
        isTrue,
      );
    });

    test('searchCatalog with limit and offset respects pagination', () async {
      final page1 = await repository.searchCatalog(limit: 2, offset: 0);
      final page2 = await repository.searchCatalog(limit: 2, offset: 2);

      expect(page1.length, 2);
      expect(page2.length, 1);
      expect(page1.first.id, isNot(page2.first.id));
    });

    test('getById returns item or null if not found', () async {
      final item = await repository.getById(
        '018dc3f0-0000-7000-8000-000000000101',
      );
      expect(item, isNotNull);
      expect(item?.id, '018dc3f0-0000-7000-8000-000000000101');

      final notFound = await repository.getById('99999');
      expect(notFound, isNull);
    });

    test('listCategories returns categories list', () async {
      final categories = await repository.listCategories();
      expect(categories, isNotEmpty);
      expect(categories, contains('Rau củ'));
    });

    test('listMeasuringUnits returns measuring units list', () async {
      final units = await repository.listMeasuringUnits();
      expect(units, isNotEmpty);
      expect(units, contains('kg'));
    });
  });

  group('FridgeController with FoodCatalogRepository integration', () {
    late MockFridgeRepository fridgeRepo;
    late MockFoodCatalogRepository catalogRepo;
    late FridgeController controller;

    setUp(() async {
      fridgeRepo = MockFridgeRepository();
      catalogRepo = MockFoodCatalogRepository();
      controller = FridgeController(
        repository: fridgeRepo,
        catalogRepository: catalogRepo,
      );
      await controller.load();
    });

    tearDown(() {
      controller.dispose();
    });

    test('isUsingServerCatalog is true when catalogRepository is provided', () {
      expect(controller.isUsingServerCatalog, isTrue);
    });

    test('searchCatalog queries repository and returns matches', () async {
      final results = await controller.searchCatalog('sữa');
      expect(results, isNotEmpty);
      expect(
        results.every((r) => r.name.toLowerCase().contains('sữa')),
        isTrue,
      );
    });

    test('searchCatalog empty string returns full catalog', () async {
      final results = await controller.searchCatalog('');
      expect(results.length, greaterThanOrEqualTo(3));
    });

    test(
      'searchCatalog handles error gracefully and returns empty list',
      () async {
        final failingCtrl = FridgeController(
          repository: fridgeRepo,
          catalogRepository: FailingFoodCatalogRepository(),
        );
        await failingCtrl.load();

        final results = await failingCtrl.searchCatalog('thịt');
        expect(results, isEmpty);

        failingCtrl.dispose();
      },
    );

    test('local inventory is decoupled from catalog repository', () async {
      final initialInventory = controller.items.length;
      expect(initialInventory, greaterThan(0));

      const draft = FridgeItemDraft(
        foodId: 'food_tomato',
        quantity: 3,
      );
      final added = await controller.addItem(draft);
      expect(added, isTrue);

      expect(controller.items.length, initialInventory + 1);
    });
  });
}
