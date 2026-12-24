# Intelli Homemaker Admin

## Chạy

Từ thư mục `intelli_homemaker_flutter`:

```powershell
flutter run -d chrome -t lib/admin_main.dart
```

Build web: `flutter build web -t lib/admin_main.dart --output build/admin_web`.

## Đăng nhập và phân quyền

- Khi client Serverpod khởi tạo được, app yêu cầu đăng nhập và chỉ cho tài khoản có quyền quản trị (`Scope.admin`) vào trang quản trị.
- Khi client không khởi tạo được, app hiển thị dữ liệu demo nằm trong bộ nhớ. Mọi thay đổi mất khi tải lại.

## Phạm vi khi đã kết nối server

| Mục | Chức năng |
|---|---|
| Người dùng | Xem danh sách (tối đa 100), cấp hoặc gỡ quyền quản trị cho tài khoản đã có (tìm theo email), khóa hoặc mở khóa, xóa |
| Thực phẩm | Thêm, sửa, xóa, gán danh mục, chọn đơn vị, tải lên hoặc gỡ ảnh |
| Danh mục | Thêm, sửa, xóa, tải lên hoặc gỡ ảnh |
| Công thức | Chỉ xem danh sách |

Tổng quan được tính từ dữ liệu đã tải. Các mục đều có tìm kiếm và lọc theo trạng thái.

## Hạn chế hiện tại

- Mục Công thức vẫn hiện nút thêm, sửa, xóa, nhưng các thao tác này không gọi server.
- "Tạm ngưng" chỉ được lưu lên server với người dùng. Ở các mục khác, trạng thái này chỉ thay đổi trên màn hình.
- Chưa có giao diện quản lý đơn vị đo, dù `AdminStore` đã có sẵn các hàm thêm, sửa, xóa qua `client.measuringUnitAdmin`.
