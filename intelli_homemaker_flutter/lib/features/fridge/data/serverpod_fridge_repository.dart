import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../../client.dart' as app_client;
import '../../../shared/utils/catalog_fetch_helper.dart';
import '../../../shared/utils/vietnam_date.dart';
import '../domain/food_catalog_item.dart';
import '../domain/fridge_item.dart';
import '../domain/fridge_item_draft.dart';
import '../domain/reminder_preferences.dart';
import 'fridge_repository.dart';

/// Repository quản lý thực phẩm trong tủ lạnh kết nối Serverpod Endpoint ([FridgeItemEndpoint]).
class ServerpodFridgeRepository implements FridgeRepository {
  ServerpodFridgeRepository({
    this.client,
    this.activeFamilyGroupIdProvider,
  });

  final protocol.Client? client;
  final protocol.UuidValue? Function()? activeFamilyGroupIdProvider;

  protocol.Client get _client => client ?? app_client.client;

  ReminderPreferences _preferences = const ReminderPreferences();
  List<protocol.MeasuringUnit>? _cachedUnits;
  final Map<String, protocol.UuidValue> _itemUnitIdCache = {};

  @override
  Future<List<FoodCatalogItem>> getCatalogFoods() async {
    try {
      final items = await fetchAllFoodItems(_client);
      Map<String, protocol.Category> categoryByFoodId = const {};
      try {
        final cats = await fetchAllCategories(_client);
        categoryByFoodId = await fetchPrimaryCategoryByFoodId(_client, cats);
      } catch (_) {}
      return items.map((f) {
        final cat = f.id == null ? null : categoryByFoodId[f.id!.uuid];
        final parsed = parseFoodDescription(f.description);
        return FoodCatalogItem(
          id: f.id!.uuid,
          name: f.name,
          categoryName: cat?.name ?? 'Chưa phân loại',
          unitName: parsed.unitName ?? 'phần',
          tracksQuantity: true,
          iconKey: _guessIconKey(f.name),
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<FridgeItem>> getFridgeItems() async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) return const [];

    const pageSize = 100;
    final items = <protocol.FridgeItem>[];
    var offset = 0;
    while (true) {
      final batch = await _client.fridgeItem.listByFamily(
        familyId,
        limit: pageSize,
        offset: offset,
      );
      items.addAll(batch);
      if (batch.length < pageSize) break;
      offset += batch.length;
    }
    return items.map(_mapFridgeItem).toList();
  }

  @override
  Future<bool> addFridgeItem(FridgeItemDraft draft) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) {
      throw StateError('Chưa chọn nhóm gia đình.');
    }

    final foodId = protocol.UuidValue.fromString(draft.foodId);
    final unitId = await _resolveMeasuringUnit(unitName: draft.unitName);

    final item = protocol.FridgeItem(
      familyId: familyId,
      foodItemId: foodId,
      quantity: draft.quantity ?? 1.0,
      measuringUnitId: unitId,
      expiry: _toInstant(draft.expiryDate),
    );

    final created = await _client.fridgeItem.create(item);
    if (created.id != null) {
      _itemUnitIdCache[created.id!.uuid] = unitId;
    }
    return true;
  }

  @override
  Future<void> updateFridgeItem(FridgeItem item) async {
    final familyId = activeFamilyGroupIdProvider?.call();
    if (familyId == null) {
      throw StateError('Chưa chọn nhóm gia đình.');
    }

    final cachedUnitId = _itemUnitIdCache[item.id];
    final unitId = await _resolveMeasuringUnit(
      unitName: item.unitName,
      preferredUnitId: cachedUnitId,
    );

    final updated = protocol.FridgeItem(
      id: protocol.UuidValue.fromString(item.id),
      familyId: familyId,
      foodItemId: protocol.UuidValue.fromString(item.foodId),
      quantity: item.quantity ?? 1.0,
      measuringUnitId: unitId,
      expiry: _toInstant(item.expiryDate),
    );

    await _client.fridgeItem.update(updated);
    _itemUnitIdCache[item.id] = unitId;
  }

  Future<void> deleteFridgeItem(String itemId) async {
    await _client.fridgeItem.delete(protocol.UuidValue.fromString(itemId));
    _itemUnitIdCache.remove(itemId);
  }

  @override
  Future<ReminderPreferences> getReminderPreferences() async {
    return _preferences;
  }

  @override
  Future<void> saveReminderPreferences(ReminderPreferences preferences) async {
    _preferences = preferences;
  }

  FridgeItem _mapFridgeItem(protocol.FridgeItem item) {
    final foodName = item.foodItem?.name ?? 'Thực phẩm';
    final itemId = item.id!.uuid;
    _itemUnitIdCache[itemId] = item.measuringUnitId;
    return FridgeItem(
      id: itemId,
      foodId: item.foodItemId.uuid,
      name: foodName,
      iconKey: _guessIconKey(foodName),
      unitName: item.measuringUnit?.name ?? 'phần',
      quantity: item.quantity,
      expiryDate: item.expiry == null
          ? null
          : vietnamCalendarDate(item.expiry!),
      note: '',
    );
  }

  static DateTime? _toInstant(DateTime? calendarDate) =>
      calendarDate == null ? null : vietnamStartOfDay(calendarDate);

  Future<protocol.UuidValue> _resolveMeasuringUnit({
    String? unitName,
    protocol.UuidValue? preferredUnitId,
  }) async {
    if (_cachedUnits == null || _cachedUnits!.isEmpty) {
      try {
        _cachedUnits = await _client.measuringUnit.list(limit: 100);
      } catch (_) {
        _cachedUnits = const [];
      }
    }

    if (_cachedUnits != null && _cachedUnits!.isNotEmpty) {
      if (unitName != null && unitName.trim().isNotEmpty) {
        final target = unitName.trim().toLowerCase();
        for (final u in _cachedUnits!) {
          if (u.name.trim().toLowerCase() == target) {
            return u.id!;
          }
        }
        const aliases = <String, List<String>>{
          'kg': ['kilogram', 'kilo'],
          'g': ['gram', 'gr'],
          'lít': ['l', 'lit', 'liter', 'litre'],
        };
        final altTargets = aliases[target] ?? const [];
        for (final u in _cachedUnits!) {
          if (altTargets.contains(u.name.trim().toLowerCase())) {
            return u.id!;
          }
        }
      }
      if (preferredUnitId != null) {
        return preferredUnitId;
      }
      return _cachedUnits!.first.id!;
    }

    if (preferredUnitId != null) {
      return preferredUnitId;
    }

    throw StateError('Không tìm thấy đơn vị đo lường hợp lệ trong hệ thống.');
  }

  static String _guessIconKey(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('sữa')) return 'milk';
    if (lower.contains('trứng')) return 'egg';
    if (lower.contains('cà chua')) return 'tomato';
    if (lower.contains('rau') || lower.contains('cải')) return 'cabbage';
    if (lower.contains('cà rốt')) return 'carrot';
    if (lower.contains('gà') || lower.contains('thịt')) return 'chicken';
    if (lower.contains('đá')) return 'ice';
    return 'fridge_item';
  }
}
