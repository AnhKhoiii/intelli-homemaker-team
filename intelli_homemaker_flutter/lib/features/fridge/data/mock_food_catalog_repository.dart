import '../domain/food_catalog_item.dart';
import 'food_catalog_repository.dart';

class MockFoodCatalogRepository implements FoodCatalogRepository {
  MockFoodCatalogRepository({
    List<FoodCatalogItem>? initialItems,
    List<String>? initialCategories,
    List<String>? initialUnits,
  }) : _items = List<FoodCatalogItem>.from(initialItems ?? _defaultCatalog),
       _categories = List<String>.from(initialCategories ?? _defaultCategories),
       _units = List<String>.from(initialUnits ?? _defaultUnits);

  static const List<FoodCatalogItem> _defaultCatalog = [
    FoodCatalogItem(
      id: '018dc3f0-0000-7000-8000-000000000101',
      name: 'Sữa tươi',
      categoryName: 'Trứng & sữa',
      tracksQuantity: true,
      iconKey: 'milk',
    ),
    FoodCatalogItem(
      id: '018dc3f0-0000-7000-8000-000000000102',
      name: 'Trứng gà',
      categoryName: 'Trứng & sữa',
      tracksQuantity: true,
      iconKey: 'egg',
    ),
    FoodCatalogItem(
      id: '018dc3f0-0000-7000-8000-000000000103',
      name: 'Cà chua',
      categoryName: 'Rau củ',
      tracksQuantity: true,
      iconKey: 'tomato',
    ),
  ];

  static const List<String> _defaultCategories = [
    'Rau củ',
    'Trứng & sữa',
    'Thịt & hải sản',
    'Gia vị',
    'Đồ uống',
  ];

  static const List<String> _defaultUnits = [
    'kg',
    'g',
    'ml',
    'lít',
    'quả',
    'hộp',
    'bó',
    'phần',
  ];

  final List<FoodCatalogItem> _items;
  final List<String> _categories;
  final List<String> _units;

  @override
  Future<List<FoodCatalogItem>> searchCatalog({
    String? query,
    int? limit,
    int? offset,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 30));
    final q = query?.trim().toLowerCase() ?? '';
    final filtered = _items.where(
      (i) => q.isEmpty || i.name.toLowerCase().contains(q),
    );
    return List.unmodifiable(filtered.skip(offset ?? 0).take(limit ?? 50));
  }

  @override
  Future<FoodCatalogItem?> getById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final match = _items.where((i) => i.id == id);
    return match.isNotEmpty ? match.first : null;
  }

  @override
  Future<List<String>> listCategories() async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return List.unmodifiable(_categories);
  }

  @override
  Future<List<String>> listMeasuringUnits() async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return List.unmodifiable(_units);
  }
}
