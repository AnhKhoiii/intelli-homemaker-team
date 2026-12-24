import 'package:intelli_homemaker_server/src/helpers/stated_amount_helper.dart';
import 'package:test/test.dart';

void main() {
  const units = ['kg', 'g', 'quả', 'hộp', 'bó', 'chai', 'lít', 'phần'];

  Set<double> numbers(String message) =>
      StatedAmountHelper.statedNumbers(message, units).values;

  group('AC-20 tập số được tính', () {
    final table = <String, Set<double>>{
      'Tôi nấu xong món bạn gợi ý': {},
      'vừa dùng 3 quả trứng': {3},
      'dùng 3 trứng': {3},
      'mua 3 lạng thịt': {3},
      'một cân rưỡi thịt': {1.5},
      'nửa cân thịt': {0.5},
      '1/2 kg thịt': {0.5},
      'một chục trứng': {10},
      'hai chục trứng': {20},
      'chục rưỡi trứng': {15},
      'mười hai quả trứng': {},
      'thịt nấu chín rồi': {},
      'nấu cho 4 người, dùng 4 quả trứng': {4},
      'nấu xong một món canh cho 4 người': {},
      'mua 2 hộp sữa, hạn 3 ngày nữa': {2},
      'mua 1kg thịt heo, hạn 20/12/2026': {1},
      // Các luật trong phần "Tách" và "Đọc số".
      'mua 300g thịt, mã F2 và x2': {300},
      'mua 1.000 g gạo': {1, 1000},
      'mua 1,5 kg gạo': {1.5},
      'một nửa quả bí': {0.5},
      '2 cân rưỡi': {2.5},
      'cân rưỡi thịt': {1.5},
      'hai chục rưỡi trứng': {25},
      'mười hai chục trứng': {},
      'hai mươi quả': {},
      'ba trăm gam thịt': {},
      'bao gạo năm nay': {},
      'mua 2-3 quả': {},
      'hạn 1/2': {},
      'ngày 5 mua rau': {},
      'mua 2, ngày mai nấu': {2},
      'mua 2 hộp sữa, 3 hôm nữa hết': {2},
    };

    table.forEach((message, expected) {
      test(message, () => expect(numbers(message), expected));
    });

    test('tin gõ Unicode tổ hợp cho cùng tập số', () {
      // "một cân rưỡi thịt, nửa quả" viết bằng chữ cái và dấu rời.
      const decomposed =
          'một cân rưỡi thịt, '
          'nửa quả';

      expect(numbers(decomposed), {1.5, 0.5});
    });

    test('phân số cho phép sai số 0,01, số khác thì không', () {
      final stated = StatedAmountHelper.statedNumbers(
        '1/3 kg thịt và 2 quả',
        units,
      );

      expect(stated.allows(0.33), isTrue);
      expect(stated.allows(0.3), isFalse);
      expect(stated.allows(2), isTrue);
      expect(stated.allows(2.005), isFalse);
    });

    test('đơn vị của server làm "một" được tính', () {
      expect(numbers('một vại dưa'), isEmpty);
      expect(
        StatedAmountHelper.statedNumbers('một vại dưa', ['vại nhỏ']).values,
        {1},
      );
    });
  });

  group('AC-21 giữ hạn', () {
    bool allows(String message, [DateTime? expiry]) =>
        StatedAmountHelper.allowsExpiry(
          message,
          expiry ?? DateTime.utc(2026, 12, 20),
        );

    for (final message in [
      'hạn tuần sau',
      '3 ngày nữa',
      'hết hạn thứ sáu',
      'hsd mai',
      'để tới chủ nhật',
      'ngày kia hỏng',
      'được hai tuần',
      '3 hôm nữa',
      'hai hôm nữa',
      'mua 2 hộp sữa, 3 hôm nữa hết',
    ]) {
      test('giữ: $message', () => expect(allows(message), isTrue));
    }

    for (final message in [
      'mua mấy thứ',
      'đồ ăn cho cả tuần',
      'lấy hộp kia',
      'mua 2 hộp sữa',
      'hôm nay mua 2 hộp sữa',
      'hôm qua mua sữa',
    ]) {
      test('bỏ: $message', () => expect(allows(message), isFalse));
    }

    test('có ngày trong tin thì phải trùng ngày, tháng và năm đã viết', () {
      expect(allows('mua sữa hạn 20/12'), isTrue);
      expect(
        allows('mua sữa hạn 20/12', DateTime.utc(2026, 12, 27)),
        isFalse,
      );
      expect(allows('hạn 20-12-2026'), isTrue);
      expect(allows('hạn 2026-12-20'), isTrue);
      expect(allows('hạn 20/12/2027'), isFalse);
      expect(allows('hạn tuần sau, thịt 21/12'), isFalse);
    });
  });
}
