import 'dart:typed_data';

import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    show UuidValue;

import '../domain/admin_item.dart';

/// Mỗi mảng quản trị có một interface nhỏ riêng, để controller của mảng đó
/// chỉ biết những hàm nó cần.
abstract interface class AdminUserRepository {
  Future<List<AdminItem>> list();
  Future<void> add(UserDraft draft);
  Future<void> setAdmin(UuidValue id, bool isAdmin);
  Future<void> setBlocked(UuidValue id, bool blocked);
  Future<void> delete(UuidValue id);
}

abstract interface class AdminFoodRepository {
  Future<List<AdminItem>> list();

  /// Trả về id của thực phẩm vừa tạo (dùng để đẩy ảnh lên).
  Future<UuidValue?> create(FoodDraft draft);

  Future<void> update(
    UuidValue id,
    FoodDraft draft, {
    required UuidValue? previousCategoryId,
  });
  Future<void> delete(UuidValue id);
}

abstract interface class AdminCategoryRepository {
  Future<List<AdminItem>> list();
  Future<UuidValue?> create(CategoryDraft draft);
  Future<void> update(UuidValue id, CategoryDraft draft);
  Future<void> delete(UuidValue id);
}

abstract interface class AdminUnitRepository {
  /// Tên các đơn vị đo, để admin chọn đơn vị mặc định cho thực phẩm.
  Future<List<String>> listNames();
}

abstract interface class AdminRecipeRepository {
  Future<List<AdminItem>> list();
  Future<void> add(RecipeDraft draft);
  Future<void> update(UuidValue id, RecipeDraft draft);
  Future<void> delete(UuidValue id);
}

abstract interface class AdminImageRepository {
  /// `false` khi chưa có kết nối tới server nên không cần hỏi ảnh.
  bool get isAvailable;

  Future<Uint8List?> fetch(AdminImageKind kind, UuidValue id);
  Future<void> upload(AdminImageKind kind, UuidValue id, Uint8List bytes);
  Future<void> remove(AdminImageKind kind, UuidValue id);
}
