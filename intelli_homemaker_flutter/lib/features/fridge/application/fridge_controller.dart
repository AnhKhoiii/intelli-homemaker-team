import 'package:flutter/foundation.dart';
import '../../../shared/utils/vietnam_date.dart';
import '../data/food_catalog_repository.dart';
import '../data/fridge_repository.dart';
import '../domain/food_catalog_item.dart';
import '../domain/fridge_item.dart';
import '../domain/fridge_item_draft.dart';
import '../domain/reminder_preferences.dart';

class FridgeController extends ChangeNotifier {
  FridgeController({
    required this.repository,
    this.catalogRepository,
    this.clock = DateTime.now,
  });

  final FridgeRepository repository;
  final FoodCatalogRepository? catalogRepository;
  final DateTime Function() clock;

  /// Hôm nay theo giờ Việt Nam, dùng cho mọi phép tính hạn dùng.
  DateTime get today => vietnamToday(now: clock());

  List<FridgeItem> _items = const [];
  List<FoodCatalogItem> _catalogFoods = const [];
  List<String> _serverCategories = const [];
  List<String> _serverUnits = const [];
  ReminderPreferences _preferences = const ReminderPreferences();
  String _searchQuery = '';
  String? _selectedCategory;
  bool _isLoading = false;
  bool _isRefreshingCatalog = false;
  String? _errorMessage;

  List<FridgeItem> get items => List.unmodifiable(_items);
  List<FoodCatalogItem> get catalogFoods => List.unmodifiable(_catalogFoods);
  List<String> get availableUnits => List.unmodifiable(_serverUnits);
  ReminderPreferences get preferences => _preferences;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  bool get isRefreshingCatalog => _isRefreshingCatalog;
  String? get errorMessage => _errorMessage;
  bool get isUsingServerCatalog => catalogRepository != null;

  List<String> get categories {
    final set = <String>{};
    for (final c in _serverCategories) {
      if (c.trim().isNotEmpty) set.add(c.trim());
    }
    for (final c in _catalogFoods) {
      if (c.categoryName.trim().isNotEmpty) {
        set.add(c.categoryName.trim());
      }
    }
    return List.unmodifiable(set.toList());
  }

  FoodCatalogItem? getCatalogItem(String foodId) {
    try {
      return _catalogFoods.firstWhere((c) => c.id == foodId);
    } catch (_) {
      return null;
    }
  }

  List<FridgeItem> get filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    final category = _selectedCategory;

    final catalogCategoryMap = {
      for (final c in _catalogFoods) c.id: c.categoryName,
    };

    return _items.where((item) {
      if (category != null) {
        final itemCategory = catalogCategoryMap[item.foodId];
        if (itemCategory != category) {
          return false;
        }
      }
      if (query.isNotEmpty) {
        final matchesName = item.name.toLowerCase().contains(query);
        final matchesNote = item.note.toLowerCase().contains(query);
        if (!matchesName && !matchesNote) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  int get attentionCount {
    final today = this.today;
    return _items.where((item) {
      if (item.expiryDate == null) return false;
      // Expired, today or <= 3 days
      return daysBetween(today, item.expiryDate!) <= 3;
    }).length;
  }

  Future<void> _loadCatalogData() async {
    if (catalogRepository != null) {
      final results = await Future.wait([
        catalogRepository!.searchCatalog(),
        catalogRepository!.listCategories(),
        catalogRepository!.listMeasuringUnits(),
      ]);
      _catalogFoods = results[0] as List<FoodCatalogItem>;
      _serverCategories = results[1] as List<String>;
      _serverUnits = results[2] as List<String>;
    } else {
      _catalogFoods = await repository.getCatalogFoods();
    }
  }

  /// Tải lại danh mục thực phẩm mới nhất từ server (vd. khi admin vừa thêm món mới).
  Future<void> refreshCatalog() async {
    _isRefreshingCatalog = true;
    notifyListeners();
    try {
      await _loadCatalogData();
    } catch (_) {
      // Giữ nguyên danh sách hiện có nếu làm mới nền bị lỗi.
    } finally {
      _isRefreshingCatalog = false;
      notifyListeners();
    }
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _loadCatalogData();
      final items = await repository.getFridgeItems();
      final preferences = await repository.getReminderPreferences();

      _items = items;
      _preferences = preferences;
    } catch (e) {
      _errorMessage = 'Không thể tải dữ liệu tủ lạnh: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<FoodCatalogItem>> searchCatalog(String query) async {
    if (catalogRepository != null) {
      try {
        return await catalogRepository!.searchCatalog(query: query);
      } catch (_) {
        return [];
      }
    }
    final q = query.trim().toLowerCase();
    return _catalogFoods
        .where((c) => q.isEmpty || c.name.toLowerCase().contains(q))
        .toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    notifyListeners();
  }

  Future<bool> addItem(FridgeItemDraft draft) async {
    final success = await repository.addFridgeItem(draft);
    if (success) {
      _items = await repository.getFridgeItems();
      notifyListeners();
    }
    return success;
  }

  Future<void> updateItem(FridgeItem item) async {
    await repository.updateFridgeItem(item);
    _items = await repository.getFridgeItems();
    notifyListeners();
  }

  Future<void> savePreferences(ReminderPreferences value) async {
    _preferences = value;
    await repository.saveReminderPreferences(value);
    notifyListeners();
  }
}
