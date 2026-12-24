/// Lỗi nghiệp vụ do service ném lên cho endpoint.
///
/// Đây là exception Dart thuần (không thuộc protocol), nên Flutter client hiện
/// chỉ nhận lỗi chung từ server. Muốn client phân biệt được từng loại lỗi cần
/// một task riêng để thêm exception model (`exception:` trong `.spy.yaml`).
sealed class ServiceException implements Exception {
  const ServiceException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Dữ liệu đầu vào hoặc trạng thái vi phạm quy tắc nghiệp vụ.
final class ValidationException extends ServiceException {
  const ValidationException(super.message);
}

/// Tài nguyên không tồn tại (hoặc người gọi không được phép biết nó tồn tại).
final class NotFoundException extends ServiceException {
  const NotFoundException(super.message);
}

/// Người gọi đã đăng nhập nhưng không đủ quyền.
final class ForbiddenException extends ServiceException {
  const ForbiddenException(super.message);
}

/// Thao tác xung đột với dữ liệu đang tồn tại (ví dụ còn dữ liệu tham chiếu).
final class ConflictException extends ServiceException {
  const ConflictException(super.message);
}
