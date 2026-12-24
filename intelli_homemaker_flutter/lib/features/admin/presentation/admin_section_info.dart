import 'package:flutter/material.dart';

import '../domain/admin_section.dart';

/// Chữ và biểu tượng của từng mảng quản trị.
extension AdminSectionInfo on AdminSection {
  String get title => switch (this) {
    AdminSection.overview => 'Tổng quan',
    AdminSection.users => 'Người dùng',
    AdminSection.foods => 'Thực phẩm',
    AdminSection.categories => 'Danh mục',
    AdminSection.recipes => 'Công thức',
  };

  /// Danh từ số ít viết thường, dùng trong "Thêm ...", "Tìm kiếm ...".
  String get singular => switch (this) {
    AdminSection.users => 'người dùng',
    AdminSection.foods => 'thực phẩm',
    AdminSection.categories => 'danh mục',
    AdminSection.recipes => 'công thức',
    AdminSection.overview => '',
  };

  IconData get icon => switch (this) {
    AdminSection.overview => Icons.dashboard_outlined,
    AdminSection.users => Icons.people_outline,
    AdminSection.foods => Icons.kitchen_outlined,
    AdminSection.categories => Icons.category_outlined,
    AdminSection.recipes => Icons.menu_book_outlined,
  };

  String get shortcutNote => switch (this) {
    AdminSection.overview => '',
    AdminSection.users => 'Theo dõi trạng thái tài khoản',
    AdminSection.foods => 'Cập nhật danh mục dùng chung',
    AdminSection.categories => 'Phân loại thực phẩm kèm ảnh',
    AdminSection.recipes => 'Quản lý thư viện món ăn',
  };
}
