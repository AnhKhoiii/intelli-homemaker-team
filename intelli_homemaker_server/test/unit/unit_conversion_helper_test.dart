import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/unit_conversion_helper.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

void main() {
  MeasuringUnit unit(String name, {MeasuringUnit? base, double? factor}) {
    final id = const Uuid().v7obj();
    return MeasuringUnit(
      id: id,
      name: name,
      baseUnitId: base?.id ?? id,
      scaleFactor: factor,
    );
  }

  final kg = unit('kg', factor: 1);
  final gram = unit('g', base: kg, factor: 0.001);
  final milligram = unit('mg', base: gram, factor: 0.001);
  final box = unit('hộp');
  final broken = unit('lỗi', base: kg, factor: 0);
  final map = {
    for (final u in [kg, gram, milligram, box, broken]) u.id!: u,
  };

  double? convert(double q, MeasuringUnit from, MeasuringUnit to) =>
      UnitConversionHelper.convert(q, from, to, map);

  test('quy đổi hai chiều, kể cả qua nhiều bậc', () {
    expect(convert(300, gram, kg), closeTo(0.3, 1e-12));
    expect(convert(0.3, kg, gram), closeTo(300, 1e-9));
    expect(convert(2000000, milligram, kg), closeTo(2, 1e-9));
    expect(convert(5, box, box), 5);
  });

  test('khác gốc hoặc hệ số đích bằng 0 thì null', () {
    expect(convert(1, box, gram), isNull);
    expect(convert(1, gram, broken), isNull);
  });
}
