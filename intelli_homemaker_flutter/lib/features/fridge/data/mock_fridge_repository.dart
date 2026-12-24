import '../../../shared/utils/vietnam_date.dart';
import '../domain/food_catalog_item.dart';
import '../domain/fridge_item.dart';
import '../domain/fridge_item_draft.dart';
import '../domain/reminder_preferences.dart';
import 'fridge_repository.dart';

class MockFridgeRepository implements FridgeRepository {
  final DateTime Function() clock;

  MockFridgeRepository({this.clock = DateTime.now}) {
    _initFixtures();
  }

  late final List<FoodCatalogItem> _catalogFoods;
  late final List<FridgeItem> _items;
  ReminderPreferences _preferences = const ReminderPreferences();

  void _initFixtures() {
    _catalogFoods = [
      const FoodCatalogItem(
        id: 'food_milk',
        name: 'Sữa tươi',
        categoryName: 'Sữa & Bơ sữa',
        unitName: 'hộp',
        tracksQuantity: true,
        iconKey: 'milk',
      ),
      const FoodCatalogItem(
        id: 'food_egg',
        name: 'Trứng gà',
        categoryName: 'Trứng & Gia cầm',
        unitName: 'quả',
        tracksQuantity: true,
        iconKey: 'egg',
      ),
      const FoodCatalogItem(
        id: 'food_tomato',
        name: 'Cà chua',
        categoryName: 'Rau củ',
        unitName: 'quả',
        tracksQuantity: true,
        iconKey: 'tomato',
      ),
      const FoodCatalogItem(
        id: 'food_cabbage',
        name: 'Rau cải',
        categoryName: 'Rau củ',
        unitName: 'bó',
        tracksQuantity: true,
        iconKey: 'cabbage',
      ),
      const FoodCatalogItem(
        id: 'food_carrot',
        name: 'Cà rốt',
        categoryName: 'Rau củ',
        unitName: 'củ',
        tracksQuantity: true,
        iconKey: 'carrot',
      ),
      const FoodCatalogItem(
        id: 'food_ice',
        name: 'Đá viên',
        categoryName: 'Đồ uống & Đông lạnh',
        unitName: null,
        tracksQuantity: false,
        iconKey: 'ice',
      ),
      const FoodCatalogItem(
        id: 'food_chicken',
        name: 'Thịt gà',
        categoryName: 'Thịt tươi sống',
        unitName: 'khay',
        tracksQuantity: true,
        iconKey: 'chicken',
      ),
    ];

    final today = vietnamToday(now: clock());

    _items = [
      FridgeItem(
        id: 'item_1',
        foodId: 'food_milk',
        name: 'Sữa tươi',
        iconKey: 'milk',
        unitName: 'hộp',
        quantity: 1,
        expiryDate: today, // Today
        note: 'Dùng cho bữa sáng',
      ),
      FridgeItem(
        id: 'item_2',
        foodId: 'food_egg',
        name: 'Trứng gà',
        iconKey: 'egg',
        unitName: 'quả',
        quantity: 6,
        expiryDate: addCalendarDays(today, 2), // 2 days left
        note: 'Bảo quản ngăn mát',
      ),
      FridgeItem(
        id: 'item_3',
        foodId: 'food_cabbage',
        name: 'Rau cải',
        iconKey: 'cabbage',
        unitName: 'bó',
        quantity: 1,
        expiryDate: addCalendarDays(today, -1), // Expired yesterday
        note: 'Mua từ đầu tuần',
      ),
      FridgeItem(
        id: 'item_4',
        foodId: 'food_carrot',
        name: 'Cà rốt',
        iconKey: 'carrot',
        unitName: 'củ',
        quantity: 4,
        expiryDate: null, // No expiry date configured
        note: 'Dùng nấu súp',
      ),
      FridgeItem(
        id: 'item_5',
        foodId: 'food_ice',
        name: 'Đá viên',
        iconKey: 'ice',
        unitName: null,
        quantity: null,
        expiryDate: null,
        note: 'Làm đá uống nước',
      ),
      FridgeItem(
        id: 'item_6',
        foodId: 'food_chicken',
        name: 'Thịt gà',
        iconKey: 'chicken',
        unitName: 'khay',
        quantity: 1,
        expiryDate: addCalendarDays(today, 7),
        note: 'Gà ta làm sạch',
      ),
    ];
  }

  @override
  Future<List<FoodCatalogItem>> getCatalogFoods() async {
    return List.unmodifiable(_catalogFoods);
  }

  @override
  Future<List<FridgeItem>> getFridgeItems() async {
    return List.unmodifiable(_items);
  }

  @override
  Future<bool> addFridgeItem(FridgeItemDraft draft) async {
    final exists = _items.any((item) => item.foodId == draft.foodId);
    if (exists) {
      return false;
    }

    final catalogFood = _catalogFoods.firstWhere(
      (f) => f.id == draft.foodId,
      orElse: () =>
          throw StateError('Food not found in catalog: ${draft.foodId}'),
    );

    final newItem = FridgeItem(
      id: 'item_${DateTime.now().microsecondsSinceEpoch}',
      foodId: catalogFood.id,
      name: catalogFood.name,
      iconKey: catalogFood.iconKey,
      unitName: draft.unitName ?? catalogFood.unitName,
      quantity: draft.quantity,
      expiryDate: draft.expiryDate,
      note: draft.note,
    );

    _items.add(newItem);
    return true;
  }

  @override
  Future<void> updateFridgeItem(FridgeItem item) async {
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
    }
  }

  @override
  Future<ReminderPreferences> getReminderPreferences() async {
    return _preferences;
  }

  @override
  Future<void> saveReminderPreferences(ReminderPreferences preferences) async {
    _preferences = preferences;
  }
}
