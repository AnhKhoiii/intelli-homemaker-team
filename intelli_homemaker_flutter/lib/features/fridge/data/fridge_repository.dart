import '../domain/food_catalog_item.dart';
import '../domain/fridge_item.dart';
import '../domain/fridge_item_draft.dart';
import '../domain/reminder_preferences.dart';

abstract interface class FridgeRepository {
  Future<List<FoodCatalogItem>> getCatalogFoods();
  Future<List<FridgeItem>> getFridgeItems();
  Future<bool> addFridgeItem(FridgeItemDraft draft);
  Future<void> updateFridgeItem(FridgeItem item);
  Future<ReminderPreferences> getReminderPreferences();
  Future<void> saveReminderPreferences(ReminderPreferences preferences);
}
