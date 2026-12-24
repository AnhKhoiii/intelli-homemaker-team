import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:test/test.dart';

void main() {
  test('lỗi xác nhận tủ đi qua JSON rồi vẫn đọc lại được', () {
    final sent = FridgeChangeException(
      code: FridgeChangeErrorCode.rowGone,
      message: 'Tủ đã thay đổi.',
      lineIndexes: [0, 2],
    );

    // Đúng đường app đi khi server trả lỗi 400.
    final received = Protocol().deserializeByClassName({
      'className': 'FridgeChangeException',
      'data': sent.toJson(),
    });

    expect(received, isA<FridgeChangeException>());
    final error = received as FridgeChangeException;
    expect(error.code, FridgeChangeErrorCode.rowGone);
    expect(error.message, 'Tủ đã thay đổi.');
    expect(error.lineIndexes, [0, 2]);
  });
}
