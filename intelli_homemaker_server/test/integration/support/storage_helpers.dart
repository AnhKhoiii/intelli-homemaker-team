import 'dart:typed_data';

import 'package:intelli_homemaker_server/src/services/image_service.dart';
import 'package:serverpod/serverpod.dart';

/// Đăng ký storage `datacloud` cho test server (`server.dart` không chạy trong
/// test). Gọi lại nhiều lần an toàn: lỗi "đã đăng ký" bị bỏ qua.
void ensureDataCloudStorage(Session session) {
  try {
    session.server.serverpod.addCloudStorage(
      DatabaseCloudStorage(ImageService.storageId),
    );
  } catch (_) {
    // Đã đăng ký ở test trước.
  }
}

/// Dữ liệu giả bắt đầu bằng magic bytes PNG, dài [length] byte.
ByteData fakePng([int length = 16]) {
  final bytes = Uint8List(length)
    ..setAll(0, const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  return ByteData.view(bytes.buffer);
}
