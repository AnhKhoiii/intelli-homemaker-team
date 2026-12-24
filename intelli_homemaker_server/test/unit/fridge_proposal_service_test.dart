import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/fridge_proposal_service.dart';
import 'package:serverpod/serverpod.dart' show Uuid;
import 'package:test/test.dart';

void main() {
  final kgId = const Uuid().v7obj();
  final gramId = const Uuid().v7obj();
  final kg = MeasuringUnit(id: kgId, name: 'kg', baseUnitId: kgId);
  final gram = MeasuringUnit(
    id: gramId,
    name: 'g',
    baseUnitId: kgId,
    scaleFactor: 0.001,
  );
  final pork = FoodItem(id: const Uuid().v7obj(), name: 'Thịt heo');
  final tomato = FoodItem(id: const Uuid().v7obj(), name: 'Cà chua');
  // 07/12/2026 theo giờ Việt Nam.
  final now = DateTime.utc(2026, 12, 7, 3);

  FridgeChangeProposal? build(
    List<Object?> changes, {
    String message = 'mua 1 kg thịt heo, hạn tuần sau',
    MealRecipe? cooked,
    List<FridgeItem> stock = const [],
    List<FridgeItem>? sent,
    DroppedValues? dropped,
  }) => FridgeProposalService().build(
    changes,
    familyGroupId: const Uuid().v7obj(),
    latestUserMessage: message,
    cooked: cooked,
    dropped: dropped,
    sent: sent ?? stock,
    stock: stock,
    catalog: [pork, tomato],
    units: [kg, gram],
    now: now,
  );

  Map<String, Object?> add({
    String kind = 'add',
    String name = 'Thịt heo',
    Object? quantity = 1,
    String? unit = 'kg',
    String? expiry,
    String? ref,
  }) => {
    'kind': kind,
    'ref': ref,
    'name': name,
    'quantity': quantity,
    'unit': unit,
    'expiry': expiry,
  };

  test('bỏ kind lạ, mã F sai kèm tên lạ và phần tử không phải object', () {
    final proposal = build([
      add(kind: 'unknown'),
      add(kind: 'deduct', ref: 'F99', name: 'Món lạ'),
      'rác',
    ]);

    expect(proposal, isNull);
  });

  test('số lượng không dương hữu hạn thành missingAmount', () {
    final lines = build([
      add(quantity: -1),
      add(quantity: 0),
      add(quantity: double.nan),
      add(quantity: 'hai'),
    ])!.lines;

    expect(lines.map((l) => l.quantity), everyElement(isNull));
    expect(
      lines.map((l) => l.issues),
      everyElement(contains(FridgeChangeIssue.missingAmount)),
    );
  });

  test('chỉ giữ 20 dòng đầu và cắt tên còn 60 ký tự', () {
    final proposal = build([
      for (var i = 0; i < 25; i++) add(name: 'a' * 80),
    ])!;

    expect(proposal.lines, hasLength(20));
    expect(proposal.lines.first.rawName, hasLength(60));
  });

  test('hạn sai định dạng, ngày không có thật hoặc đã qua thì bỏ', () {
    final lines = build([
      add(expiry: '20/12/2026'),
      add(expiry: '2027-02-31'),
      add(expiry: '2026-12-06'),
      add(expiry: '2026-12-07'),
    ])!.lines;

    expect(lines.map((l) => l.expiry), [
      null,
      null,
      null,
      DateTime.utc(2026, 12, 6, 17),
    ]);
  });

  FridgeItem row(FoodItem food) => FridgeItem(
    id: const Uuid().v7obj(),
    familyId: const Uuid().v7obj(),
    foodItemId: food.id!,
    foodItem: food,
    measuringUnitId: kgId,
    quantity: 5,
  );

  MealRecipe recipe(Map<FoodItem, double> ingredients) => MealRecipe(
    id: const Uuid().v7obj(),
    name: 'Thịt heo xào cà chua',
    step: [],
    ingredients: [
      for (final MapEntry(:key, :value) in ingredients.entries)
        FoodItemInstance(foodItem: key, quantity: value, measuringUnit: kg),
    ],
  );

  test('AC-20 số người dùng không nói thành missingAmount và được đếm', () {
    final dropped = DroppedValues();

    final lines = build(
      [add(quantity: 300), add(kind: 'deduct', quantity: 200, ref: 'F1')],
      message: 'Tôi nấu xong món Thịt heo xào cà chua bạn gợi ý',
      stock: [row(pork)],
      dropped: dropped,
    )!.lines;

    expect(lines.map((l) => l.quantity), [null, null]);
    expect(
      lines.map((l) => l.issues),
      everyElement(contains(FridgeChangeIssue.missingAmount)),
    );
    expect(dropped.quantity, 2);
  });

  test('AC-20 vẫn đếm số của mục sau đó bị bỏ vì tên lạ', () {
    final dropped = DroppedValues();

    final proposal = build(
      [add(kind: 'deduct', name: 'Món lạ', quantity: 7)],
      dropped: dropped,
    );

    expect(proposal, isNull);
    expect(dropped.quantity, 1);
  });

  test('AC-5 dòng AI mất số nhường cho công thức, số lạc món cũng vậy', () {
    final dropped = DroppedValues();

    final lines = build(
      [
        add(kind: 'deduct', quantity: 0.3, ref: 'F1'),
        add(kind: 'deduct', name: 'Cà chua', quantity: 0.3, ref: 'F2'),
      ],
      message: 'nấu xong rồi, dùng 0,3 kg thịt',
      cooked: recipe({pork: 0.5, tomato: 0.2}),
      stock: [row(pork), row(tomato)],
      dropped: dropped,
    )!.lines;

    expect(
      {for (final l in lines) l.foodItem!.name: l.quantity},
      {'Thịt heo': 0.3, 'Cà chua': 0.2},
    );
    expect(dropped.quantity, 1);
  });

  test('AC-21 hạn người dùng không nhắc thì để trống và được đếm', () {
    final dropped = DroppedValues();

    final lines = build(
      [add(expiry: '2026-12-20'), add(kind: 'deduct', expiry: '2026-12-20')],
      message: 'mua 1 kg thịt heo',
      dropped: dropped,
    )!.lines;

    expect(lines.map((l) => l.expiry), everyElement(isNull));
    expect(dropped.expiry, 1);
  });

  test('update đổi hạn dùng cho F1 giữ nguyên số lượng và đơn vị hiện tại', () {
    final currentExpiry = DateTime.utc(2026, 12, 10, 17);
    final item = FridgeItem(
      id: const Uuid().v7obj(),
      familyId: const Uuid().v7obj(),
      foodItemId: pork.id!,
      foodItem: pork,
      measuringUnitId: kgId,
      quantity: 5,
      expiry: currentExpiry,
    );
    final dropped = DroppedValues();

    final line = build(
      [
        add(
          kind: 'update',
          ref: 'F1',
          quantity: null,
          unit: null,
          expiry: '2026-12-20',
        ),
      ],
      message: 'đổi hạn dùng thịt heo thành 20/12/2026',
      stock: [item],
      dropped: dropped,
    )!.lines.single;

    expect(line.kind, FridgeChangeKind.update);
    expect(line.fridgeItemId, item.id);
    expect(line.foodItem?.id, pork.id);
    expect(line.quantity, 5);
    expect(line.measuringUnit?.id, kgId);
    expect(line.expiry, DateTime.utc(2026, 12, 19, 17));
    expect(line.issues, isEmpty);
    expect(dropped.quantity, 0);
  });

  test('update đổi số lượng và đơn vị cho F1 giữ nguyên hạn dùng hiện tại', () {
    final currentExpiry = DateTime.utc(2026, 12, 10, 17);
    final item = FridgeItem(
      id: const Uuid().v7obj(),
      familyId: const Uuid().v7obj(),
      foodItemId: pork.id!,
      foodItem: pork,
      measuringUnitId: kgId,
      quantity: 5,
      expiry: currentExpiry,
    );
    final dropped = DroppedValues();

    final line = build(
      [
        add(
          kind: 'update',
          ref: 'F1',
          quantity: 500,
          unit: 'g',
          expiry: '2026-12-25',
        ),
      ],
      message: 'sửa lại thịt heo còn 500 g',
      stock: [item],
      dropped: dropped,
    )!.lines.single;

    expect(line.kind, FridgeChangeKind.update);
    expect(line.fridgeItemId, item.id);
    expect(line.quantity, 500);
    expect(line.measuringUnit?.id, gramId);
    expect(line.expiry, currentExpiry);
    expect(line.issues, isEmpty);
    expect(dropped.expiry, 1);
  });

  test(
    'update gặp đơn vị lạ thì báo missingAmount, không kế thừa đơn vị cũ',
    () {
      final item = row(pork);

      final line = build(
        [add(kind: 'update', ref: 'F1', quantity: 5, unit: 'lạng')],
        message: 'sửa thịt heo còn 5 lạng',
        stock: [item],
      )!.lines.single;

      expect(line.measuringUnit, isNull);
      expect(line.rawUnit, 'lạng');
      expect(line.issues, [FridgeChangeIssue.missingAmount]);
    },
  );

  test(
    'delete cho F1 điền đủ thông tin hiện tại và không lỗi thiếu số lượng',
    () {
      final currentExpiry = DateTime.utc(2026, 12, 10, 17);
      final item = FridgeItem(
        id: const Uuid().v7obj(),
        familyId: const Uuid().v7obj(),
        foodItemId: pork.id!,
        foodItem: pork,
        measuringUnitId: kgId,
        quantity: 5,
        expiry: currentExpiry,
      );

      final line = build(
        [add(kind: 'delete', ref: 'F1', quantity: null, unit: null)],
        message: 'bỏ thịt heo trong tủ đi vì hỏng rồi',
        stock: [item],
      )!.lines.single;

      expect(line.kind, FridgeChangeKind.delete);
      expect(line.fridgeItemId, item.id);
      expect(line.foodItem?.id, pork.id);
      expect(line.quantity, 5);
      expect(line.measuringUnit?.id, kgId);
      expect(line.expiry, currentExpiry);
      expect(line.issues, isEmpty);
    },
  );

  test(
    'update và delete với ref không hợp lệ hoặc không có trong stock bị bỏ qua',
    () {
      final item = row(pork);

      final proposal = build(
        [
          add(kind: 'update', ref: 'F99', quantity: 3),
          add(kind: 'update', ref: null, quantity: 3),
          add(kind: 'delete', ref: 'F99', quantity: null, unit: null),
          add(kind: 'delete', ref: null, quantity: null, unit: null),
          add(kind: 'update', ref: 'F1', quantity: 3),
        ],
        message: 'sửa thịt heo còn 3 kg',
        sent: [item],
        stock: const [],
      );

      expect(proposal, isNull);
    },
  );
}
