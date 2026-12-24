import 'dart:typed_data';

import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';

/// Lưu và xóa ảnh của một công thức. Việc đọc ảnh đi qua `ImageRepository`.
abstract interface class RecipeImageRepository {
  /// `false` khi chưa có kết nối tới server, nên không đồng bộ ảnh.
  bool get isAvailable;

  Future<void> saveImage(String recipeId, Uint8List bytes);
  Future<void> deleteImage(String recipeId);
}

/// Bản dùng khi chưa kết nối server: không làm gì.
class OfflineRecipeImageRepository implements RecipeImageRepository {
  const OfflineRecipeImageRepository();

  @override
  bool get isAvailable => false;

  @override
  Future<void> saveImage(String recipeId, Uint8List bytes) async {}

  @override
  Future<void> deleteImage(String recipeId) async {}
}

class ServerpodRecipeImageRepository implements RecipeImageRepository {
  ServerpodRecipeImageRepository({required this.client});

  final Client client;

  @override
  bool get isAvailable => true;

  @override
  Future<void> saveImage(String recipeId, Uint8List bytes) =>
      client.image.createMealRecipeImage(
        UuidValue.fromString(recipeId),
        ByteData.view(bytes.buffer, bytes.offsetInBytes, bytes.lengthInBytes),
      );

  @override
  Future<void> deleteImage(String recipeId) =>
      client.image.deleteMealRecipeImage(UuidValue.fromString(recipeId));
}
