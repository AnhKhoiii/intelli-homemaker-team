import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import '../../../client.dart' as app_client;
import '../../../shared/utils/catalog_fetch_helper.dart';
import '../domain/food_catalog_item.dart';
import 'food_catalog_repository.dart';

class ServerpodFoodCatalogRepository implements FoodCatalogRepository {
  ServerpodFoodCatalogRepository({this.client});

  final Client? client;
  Client get _client => client ?? app_client.client;

  @override
  Future<List<FoodCatalogItem>> searchCatalog({
    String? query,
    int? limit,
    int? offset,
  }) async {
    final cleanQuery = query?.trim();
    final effectiveQuery = cleanQuery == null || cleanQuery.isEmpty
        ? null
        : cleanQuery;

    final items = limit == null && (offset == null || offset == 0)
        ? await fetchAllFoodItems(_client, query: effectiveQuery)
        : await _client.foodItem.search(
            query: effectiveQuery,
            limit: limit ?? 50,
            offset: offset,
          );

    if (items.isEmpty) return const [];

    Map<String, Category> categoryByFoodId = const {};
    try {
      final cats = await fetchAllCategories(_client);
      categoryByFoodId = await fetchPrimaryCategoryByFoodId(_client, cats);
    } catch (_) {}

    return items.map((item) {
      final cat = item.id == null ? null : categoryByFoodId[item.id!.uuid];
      final parsed = parseFoodDescription(item.description);
      return _mapFoodItem(
        item,
        categoryName: cat?.name ?? 'Chưa phân loại',
        unitName: parsed.unitName,
      );
    }).toList();
  }

  @override
  Future<FoodCatalogItem?> getById(String id) async {
    try {
      final uuid = UuidValue.fromString(id);
      final item = await _client.foodItem.getById(uuid);
      String categoryName = 'Chưa phân loại';
      try {
        final cats = await _client.category.listCategoriesForFoodItem(uuid);
        if (cats.isNotEmpty) {
          categoryName = cats.first.name;
        }
      } catch (_) {}
      final parsed = parseFoodDescription(item.description);
      return _mapFoodItem(
        item,
        categoryName: categoryName,
        unitName: parsed.unitName,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<String>> listCategories() async {
    try {
      final cats = await fetchAllCategories(_client);
      return cats.map((c) => c.name).toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<String>> listMeasuringUnits() async {
    try {
      final units = await _client.measuringUnit.list(limit: 100);
      return units.map((u) => u.name).toList();
    } catch (_) {
      return [];
    }
  }

  FoodCatalogItem _mapFoodItem(
    FoodItem item, {
    String categoryName = 'Chưa phân loại',
    String? unitName,
  }) {
    return FoodCatalogItem(
      id: item.id!.uuid,
      name: item.name,
      categoryName: categoryName,
      unitName: unitName,
      tracksQuantity: true,
      iconKey: 'food',
    );
  }
}
