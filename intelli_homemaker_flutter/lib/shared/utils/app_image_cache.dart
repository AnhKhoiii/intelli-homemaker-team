import 'package:flutter/foundation.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';

import '../../client.dart';

class AppImageCache {
  static final Map<String, Uint8List?> _foodCache = {};
  static final Map<int, Uint8List?> _userAvatarCache = {};
  static final Map<String, Uint8List?> _mealRecipeCache = {};
  static final ValueNotifier<Uint8List?> myAvatarNotifier =
      ValueNotifier<Uint8List?>(null);

  static void setMyAvatar(Uint8List? bytes) {
    myAvatarNotifier.value = bytes;
  }

  static Future<Uint8List?> getMyAvatar({bool forceRefresh = false}) async {
    if (!isClientReady || !defaultAuthClient.isAuthenticated) return null;
    if (!forceRefresh && myAvatarNotifier.value != null) {
      return myAvatarNotifier.value;
    }
    try {
      final data = await client.image.getMyAvatar();
      if (data != null) {
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        myAvatarNotifier.value = bytes;
        return bytes;
      }
    } catch (_) {}
    return null;
  }

  static Future<Uint8List?> getFoodItemImage(
    String? foodId, {
    bool forceRefresh = false,
  }) async {
    if (foodId == null || foodId.isEmpty || !isClientReady) return null;
    if (!forceRefresh && _foodCache.containsKey(foodId)) {
      return _foodCache[foodId];
    }
    try {
      final uuid = UuidValue.fromString(foodId);
      final data = await client.image.getFoodItemImage(uuid);
      if (data != null) {
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        _foodCache[foodId] = bytes;
        return bytes;
      }
    } catch (_) {
      return null;
    }
    _foodCache[foodId] = null;
    return null;
  }

  static Future<Uint8List?> getUserAvatar(
    int? appUserId, {
    bool forceRefresh = false,
  }) async {
    if (appUserId == null) return null;
    if (!forceRefresh && _userAvatarCache.containsKey(appUserId)) {
      return _userAvatarCache[appUserId];
    }
    if (!isClientReady) return null;
    try {
      final data = await client.image.getUserAvatar(appUserId);
      if (data != null) {
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        _userAvatarCache[appUserId] = bytes;
        return bytes;
      }
    } catch (_) {
      return null;
    }
    _userAvatarCache[appUserId] = null;
    return null;
  }

  static Future<Uint8List?> getMealRecipeImage(
    String? recipeId, {
    bool forceRefresh = false,
  }) async {
    if (recipeId == null || recipeId.isEmpty) return null;
    if (!forceRefresh && _mealRecipeCache.containsKey(recipeId)) {
      return _mealRecipeCache[recipeId];
    }
    if (!isClientReady) return null;
    try {
      final uuid = UuidValue.fromString(recipeId);
      final data = await client.image.getMealRecipeImage(uuid);
      if (data != null) {
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        _mealRecipeCache[recipeId] = bytes;
        return bytes;
      }
    } catch (_) {
      return null;
    }
    _mealRecipeCache[recipeId] = null;
    return null;
  }

  static void setMealRecipeImage(String recipeId, Uint8List? bytes) {
    if (bytes == null) {
      _mealRecipeCache.remove(recipeId);
    } else {
      _mealRecipeCache[recipeId] = bytes;
    }
  }

  static void clear() {
    _foodCache.clear();
    _userAvatarCache.clear();
    _mealRecipeCache.clear();
    myAvatarNotifier.value = null;
  }
}
