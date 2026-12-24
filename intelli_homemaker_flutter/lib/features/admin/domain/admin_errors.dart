/// Lỗi khi tải ảnh lên sau khi bản ghi đã được lưu.
class ImageUploadFailure implements Exception {
  const ImageUploadFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Đổi lỗi kỹ thuật thành câu báo cho admin.
String readableAdminError(Object e) {
  if (e is ImageUploadFailure) return e.message;
  final text = e.toString();
  if (text.contains('403') || text.contains('Insufficient')) {
    return 'Tài khoản chưa có quyền quản trị (Scope.admin).';
  }
  return 'Lỗi kết nối API: $text';
}
