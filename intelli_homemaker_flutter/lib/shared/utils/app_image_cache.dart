import 'package:flutter/foundation.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';

import '../data/image_repository.dart';

/// Bộ nhớ đệm ảnh. Lấy ảnh qua [ImageRepository] được truyền vào, không biết
/// gì về `client`. Widget gọi qua các hàm static, `main.dart` gắn bản thật bằng
/// [install].
class AppImageCache {
  AppImageCache({required this.images, bool Function()? isSignedIn})
    : isSignedIn = isSignedIn ?? (() => true);

  final ImageRepository images;
  final bool Function() isSignedIn;

  final Map<String, Uint8List?> _foodCache = {};
  final Map<int, Uint8List?> _userAvatarCache = {};
  final Map<String, Uint8List?> _mealRecipeCache = {};

  static AppImageCache instance = AppImageCache(
    images: const OfflineImageRepository(),
  );

  static final ValueNotifier<Uint8List?> myAvatarNotifier =
      ValueNotifier<Uint8List?>(null);

  /// Thay bộ nhớ đệm đang dùng, và xóa ảnh cũ.
  static void install(AppImageCache cache) {
    instance = cache;
    myAvatarNotifier.value = null;
  }

  static void setMyAvatar(Uint8List? bytes) {
    myAvatarNotifier.value = bytes;
  }

  static Future<Uint8List?> getMyAvatar({bool forceRefresh = false}) =>
      instance._loadMyAvatar(forceRefresh: forceRefresh);

  static Future<Uint8List?> getFoodItemImage(
    String? foodId, {
    bool forceRefresh = false,
  }) => instance._loadFoodItemImage(foodId, forceRefresh: forceRefresh);

  static Future<Uint8List?> getUserAvatar(
    int? appUserId, {
    bool forceRefresh = false,
  }) => instance._loadUserAvatar(appUserId, forceRefresh: forceRefresh);

  static Future<Uint8List?> getMealRecipeImage(
    String? recipeId, {
    bool forceRefresh = false,
  }) => instance._loadMealRecipeImage(recipeId, forceRefresh: forceRefresh);

  static void setMealRecipeImage(String recipeId, Uint8List? bytes) {
    if (bytes == null) {
      instance._mealRecipeCache.remove(recipeId);
    } else {
      instance._mealRecipeCache[recipeId] = bytes;
    }
  }

  static void clear() {
    instance._foodCache.clear();
    instance._userAvatarCache.clear();
    instance._mealRecipeCache.clear();
    myAvatarNotifier.value = null;
  }

  Future<Uint8List?> _loadMyAvatar({required bool forceRefresh}) async {
    if (!images.isAvailable || !isSignedIn()) return null;
    if (!forceRefresh && myAvatarNotifier.value != null) {
      return myAvatarNotifier.value;
    }
    try {
      final bytes = await images.getMyAvatar();
      if (bytes != null) {
        myAvatarNotifier.value = bytes;
        return bytes;
      }
    } catch (_) {}
    return null;
  }

  Future<Uint8List?> _loadFoodItemImage(
    String? foodId, {
    required bool forceRefresh,
  }) async {
    if (foodId == null || foodId.isEmpty || !images.isAvailable) return null;
    if (!forceRefresh && _foodCache.containsKey(foodId)) {
      return _foodCache[foodId];
    }
    try {
      final bytes = await images.getFoodItemImage(
        UuidValue.fromString(foodId),
      );
      if (bytes != null) {
        _foodCache[foodId] = bytes;
        return bytes;
      }
    } catch (_) {
      return null;
    }
    _foodCache[foodId] = null;
    return null;
  }

  Future<Uint8List?> _loadUserAvatar(
    int? appUserId, {
    required bool forceRefresh,
  }) async {
    if (appUserId == null) return null;
    if (!forceRefresh && _userAvatarCache.containsKey(appUserId)) {
      return _userAvatarCache[appUserId];
    }
    if (!images.isAvailable) return null;
    try {
      final bytes = await images.getUserAvatar(appUserId);
      if (bytes != null) {
        _userAvatarCache[appUserId] = bytes;
        return bytes;
      }
    } catch (_) {
      return null;
    }
    _userAvatarCache[appUserId] = null;
    return null;
  }

  Future<Uint8List?> _loadMealRecipeImage(
    String? recipeId, {
    required bool forceRefresh,
  }) async {
    if (recipeId == null || recipeId.isEmpty) return null;
    if (!forceRefresh && _mealRecipeCache.containsKey(recipeId)) {
      return _mealRecipeCache[recipeId];
    }
    if (!images.isAvailable) return null;
    try {
      final bytes = await images.getMealRecipeImage(
        UuidValue.fromString(recipeId),
      );
      if (bytes != null) {
        _mealRecipeCache[recipeId] = bytes;
        return bytes;
      }
    } catch (_) {
      return null;
    }
    _mealRecipeCache[recipeId] = null;
    return null;
  }
}
