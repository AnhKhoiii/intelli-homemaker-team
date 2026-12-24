import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'package:intelli_homemaker_flutter/shared/data/image_repository.dart';
import 'package:intelli_homemaker_flutter/shared/utils/app_image_cache.dart';

class _FakeImages implements ImageRepository {
  _FakeImages({this.available = true});
  final bool available;
  int myAvatarCalls = 0;
  int foodCalls = 0;
  final bytes = Uint8List.fromList([1, 2, 3]);

  @override
  bool get isAvailable => available;
  @override
  Future<Uint8List?> getMyAvatar() async {
    myAvatarCalls++;
    return bytes;
  }

  @override
  Future<Uint8List?> getUserAvatar(int appUserId) async => null;
  @override
  Future<Uint8List?> getFoodItemImage(UuidValue foodId) async {
    foodCalls++;
    return bytes;
  }

  @override
  Future<Uint8List?> getMealRecipeImage(UuidValue recipeId) async => null;
  @override
  Future<void> saveMyAvatar(Uint8List bytes) async {}
  @override
  Future<void> deleteMyAvatar() async {}
}

void main() {
  const foodId = '22222222-2222-2222-2222-222222222222';
  tearDown(
    () => AppImageCache.install(
      AppImageCache(images: const OfflineImageRepository()),
    ),
  );

  test('loads through the injected repository and caches the result', () async {
    final images = _FakeImages();
    AppImageCache.install(AppImageCache(images: images));
    await AppImageCache.getFoodItemImage(foodId);
    final again = await AppImageCache.getFoodItemImage(foodId);
    expect(again, images.bytes);
    expect(images.foodCalls, 1);
  });

  test('does not ask the repository when it is unavailable', () async {
    final images = _FakeImages(available: false);
    AppImageCache.install(AppImageCache(images: images));
    expect(await AppImageCache.getFoodItemImage(foodId), isNull);
    expect(await AppImageCache.getMyAvatar(), isNull);
    expect(images.foodCalls + images.myAvatarCalls, 0);
  });

  test('my avatar needs a signed in user', () async {
    final images = _FakeImages();
    var signedIn = false;
    AppImageCache.install(
      AppImageCache(images: images, isSignedIn: () => signedIn),
    );
    expect(await AppImageCache.getMyAvatar(), isNull);
    signedIn = true;
    expect(await AppImageCache.getMyAvatar(), images.bytes);
    expect(AppImageCache.myAvatarNotifier.value, images.bytes);
  });
}
