import '../domain/food_catalog_item.dart';

abstract interface class FoodCatalogRepository {
  Future<List<FoodCatalogItem>> searchCatalog({
    String? query,
    int? limit,
    int? offset,
  });
  Future<FoodCatalogItem?> getById(String id);
  Future<List<String>> listCategories();
  Future<List<String>> listMeasuringUnits();
}
