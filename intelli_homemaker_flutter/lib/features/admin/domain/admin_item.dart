import 'dart:typed_data';

import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    show UuidValue;

/// Dung lượng ảnh tối đa (khớp giới hạn 2MB của server).
const int adminMaxImageBytes = 2 * 1024 * 1024;

/// Một dòng trong danh sách quản trị (người dùng, thực phẩm, danh mục, công thức).
class AdminItem {
  const AdminItem({
    this.id,
    required this.name,
    this.detail = '',
    this.extra = '',
    this.active = true,
    this.categoryId,
    this.unitName,
    this.description,
  });

  final UuidValue? id;
  final String name;
  final String detail;
  final String extra;
  final bool active;
  final UuidValue? categoryId;
  final String? unitName;
  final String? description;

  AdminItem copyWith({bool? active}) => AdminItem(
    id: id,
    name: name,
    detail: detail,
    extra: extra,
    active: active ?? this.active,
    categoryId: categoryId,
    unitName: unitName,
    description: description,
  );
}

/// Dữ liệu admin nhập khi thêm hoặc sửa một thực phẩm.
class FoodDraft {
  const FoodDraft({
    required this.name,
    this.categoryId,
    this.unitName,
    this.description,
    this.imageBytes,
    this.removeImage = false,
  });

  final String name;
  final UuidValue? categoryId;
  final String? unitName;
  final String? description;

  /// Ảnh admin vừa chọn. Chỉ đẩy lên server sau khi bản ghi đã có id.
  final Uint8List? imageBytes;
  final bool removeImage;
}

class CategoryDraft {
  const CategoryDraft({
    required this.name,
    this.description,
    this.imageBytes,
    this.removeImage = false,
  });

  final String name;
  final String? description;
  final Uint8List? imageBytes;
  final bool removeImage;
}

class UserDraft {
  const UserDraft({
    required this.name,
    required this.email,
    required this.isAdmin,
  });

  final String name;
  final String email;
  final bool isAdmin;
}

class RecipeDraft {
  const RecipeDraft({
    required this.name,
    required this.detail,
    required this.extra,
  });

  final String name;
  final String detail;
  final String extra;
}

/// Loại bản ghi có ảnh do admin quản lý.
enum AdminImageKind {
  food('thực phẩm'),
  category('danh mục');

  const AdminImageKind(this.label);

  final String label;
}

/// Chuỗi phụ gọn cho từng dòng thực phẩm (hiển thị đơn vị và mô tả).
String formatFoodExtra({String? unitName, String? description}) {
  final unit = unitName?.trim() ?? '';
  final desc = description?.trim() ?? '';
  final parts = [
    if (unit.isNotEmpty) unit,
    if (desc.isNotEmpty) desc,
  ];
  return parts.isEmpty ? 'Thực phẩm hệ thống' : parts.join(' · ');
}

/// Ô "Vai trò" là văn bản tự do; chứa "admin" hoặc "quản trị" nghĩa là cấp quyền.
bool wantsAdminRole(String roleText) {
  final text = roleText.trim().toLowerCase();
  return text.contains('admin') || text.contains('quản trị');
}
