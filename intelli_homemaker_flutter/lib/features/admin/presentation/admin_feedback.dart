import 'package:flutter/material.dart';

import '../application/admin_list_controller.dart';

/// Chỉ báo thành công khi server đã trả lời xong và không có lỗi; lỗi (kể cả
/// lỗi tải ảnh) đã được báo riêng qua thanh báo lỗi của màn quản trị.
void showAdminSuccess(
  BuildContext context,
  AdminListController controller,
  String message,
) {
  if (!context.mounted || controller.errorMessage != null) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
