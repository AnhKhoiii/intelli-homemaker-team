import 'package:intelli_homemaker_server/src/helpers/vietnam_date_helper.dart';
import 'package:test/test.dart';

void main() {
  test('date đổi ngày lúc 17:00 UTC', () {
    expect(
      VietnamDateHelper.date(DateTime.utc(2027, 12, 4, 16, 59, 59)),
      DateTime.utc(2027, 12, 4),
    );
    expect(
      VietnamDateHelper.date(DateTime.utc(2027, 12, 4, 17)),
      DateTime.utc(2027, 12, 5),
    );
  });

  test('startOfDay làm tròn về 00:00 giờ Việt Nam, giữ giá trị rỗng', () {
    expect(
      VietnamDateHelper.startOfDay(DateTime.utc(2027, 12, 5, 5)),
      DateTime.utc(2027, 12, 4, 17),
    );
    expect(VietnamDateHelper.startOfDay(null), isNull);
  });

  test('sameDay so theo ngày Việt Nam', () {
    final stored = DateTime.utc(2027, 12, 4, 17);
    expect(
      VietnamDateHelper.sameDay(stored, DateTime.utc(2027, 12, 5, 15)),
      isTrue,
    );
    expect(
      VietnamDateHelper.sameDay(stored, DateTime.utc(2027, 12, 5, 17)),
      isFalse,
    );
    expect(VietnamDateHelper.sameDay(null, null), isTrue);
    expect(VietnamDateHelper.sameDay(stored, null), isFalse);
  });

  test('sameDay does not let the UTC date change the Vietnam calendar day', () {
    expect(
      VietnamDateHelper.sameDay(
        DateTime.utc(2027, 12, 4, 16, 59, 59),
        DateTime.utc(2027, 12, 4, 16),
      ),
      isTrue,
    );
    expect(
      VietnamDateHelper.sameDay(
        DateTime.utc(2027, 12, 4, 16, 59, 59),
        DateTime.utc(2027, 12, 4, 17),
      ),
      isFalse,
    );
  });
}
