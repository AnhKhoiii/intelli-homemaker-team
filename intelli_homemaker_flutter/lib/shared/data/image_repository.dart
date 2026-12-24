import 'dart:typed_data';

import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';

/// Nguồn ảnh (avatar người dùng, ảnh món ăn, ảnh công thức) và thao tác lưu
/// avatar của chính người đang đăng nhập.
abstract interface class ImageRepository {
  /// `false` khi chưa có kết nối tới server, nên bộ nhớ đệm không nên hỏi ảnh.
  bool get isAvailable;

  Future<Uint8List?> getMyAvatar();
  Future<Uint8List?> getUserAvatar(int appUserId);
  Future<Uint8List?> getFoodItemImage(UuidValue foodId);
  Future<Uint8List?> getMealRecipeImage(UuidValue recipeId);

  Future<void> saveMyAvatar(Uint8List bytes);
  Future<void> deleteMyAvatar();
}

/// Bản dùng khi chưa kết nối server: không có ảnh nào.
class OfflineImageRepository implements ImageRepository {
  const OfflineImageRepository();

  @override
  bool get isAvailable => false;

  @override
  Future<Uint8List?> getMyAvatar() async => null;

  @override
  Future<Uint8List?> getUserAvatar(int appUserId) async => null;

  @override
  Future<Uint8List?> getFoodItemImage(UuidValue foodId) async => null;

  @override
  Future<Uint8List?> getMealRecipeImage(UuidValue recipeId) async => null;

  @override
  Future<void> saveMyAvatar(Uint8List bytes) async {}

  @override
  Future<void> deleteMyAvatar() async {}
}

class ServerpodImageRepository implements ImageRepository {
  ServerpodImageRepository({required this.client});

  final Client client;

  @override
  bool get isAvailable => true;

  @override
  Future<Uint8List?> getMyAvatar() async =>
      _bytes(await client.image.getMyAvatar());

  @override
  Future<Uint8List?> getUserAvatar(int appUserId) async =>
      _bytes(await client.image.getUserAvatar(appUserId));

  @override
  Future<Uint8List?> getFoodItemImage(UuidValue foodId) async =>
      _bytes(await client.image.getFoodItemImage(foodId));

  @override
  Future<Uint8List?> getMealRecipeImage(UuidValue recipeId) async =>
      _bytes(await client.image.getMealRecipeImage(recipeId));

  @override
  Future<void> saveMyAvatar(Uint8List bytes) => client.image.createUserAvatar(
    ByteData.view(bytes.buffer, bytes.offsetInBytes, bytes.lengthInBytes),
  );

  @override
  Future<void> deleteMyAvatar() => client.image.deleteUserAvatar();

  Uint8List? _bytes(ByteData? data) => data?.buffer.asUint8List(
    data.offsetInBytes,
    data.lengthInBytes,
  );
}
