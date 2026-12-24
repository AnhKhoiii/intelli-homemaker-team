import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/serverpod_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/domain/fridge_item_draft.dart';

final _familyId = UuidValue.fromString('018e0000-0000-7000-8000-000000000001');
final _unitId = UuidValue.fromString('018e0000-0000-7000-8000-000000000004');
const _foodId = '018e0000-0000-7000-8000-000000000003';

class _FakeFridgeEndpoint extends Fake implements EndpointFridgeItem {
  _FakeFridgeEndpoint([this.expiry]);

  final DateTime? expiry;
  final List<DateTime?> sent = [];

  @override
  Future<List<FridgeItem>> listByFamily(
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async => [
    FridgeItem(
      id: UuidValue.fromString('018e0000-0000-7000-8000-000000000002'),
      familyId: familyGroupId,
      foodItemId: UuidValue.fromString(_foodId),
      measuringUnitId: _unitId,
      expiry: expiry,
    ),
  ];

  @override
  Future<FridgeItem> create(FridgeItem item) async {
    sent.add(item.expiry);
    return item;
  }

  @override
  Future<FridgeItem> update(FridgeItem item) async {
    sent.add(item.expiry);
    return item;
  }
}

class _FakeUnitEndpoint extends Fake implements EndpointMeasuringUnit {
  @override
  Future<List<MeasuringUnit>> list({
    UuidValue? baseUnitId,
    String? query,
    int? limit,
    int? offset,
  }) async => [
    MeasuringUnit(id: _unitId, name: 'hộp', baseUnitId: _unitId),
  ];
}

class _FakeClient extends Fake implements Client {
  _FakeClient(this.fridgeItem);

  @override
  final EndpointFridgeItem fridgeItem;

  @override
  final EndpointMeasuringUnit measuringUnit = _FakeUnitEndpoint();
}

ServerpodFridgeRepository _repository(_FakeFridgeEndpoint endpoint) =>
    ServerpodFridgeRepository(
      client: _FakeClient(endpoint),
      activeFamilyGroupIdProvider: () => _familyId,
    );

Future<DateTime?> _loadExpiry(DateTime? fromServer) async {
  final items = await _repository(
    _FakeFridgeEndpoint(fromServer),
  ).getFridgeItems();
  return items.single.expiryDate;
}

void main() {
  test('reads the expiry as a Vietnam calendar date', () async {
    expect(
      await _loadExpiry(DateTime.utc(2026, 12, 4, 17)),
      DateTime.utc(2026, 12, 5),
    );
    expect(
      await _loadExpiry(DateTime.utc(2026, 12, 4, 16, 59, 59)),
      DateTime.utc(2026, 12, 4),
    );
  });

  test('writes Vietnam midnight of the picked date', () async {
    final endpoint = _FakeFridgeEndpoint(DateTime.utc(2026, 12, 4, 17));
    final repository = _repository(endpoint);

    await repository.addFridgeItem(
      FridgeItemDraft(
        foodId: _foodId,
        quantity: 1,
        expiryDate: DateTime.utc(2026, 12, 5),
        note: '',
        unitName: 'hộp',
      ),
    );
    final item = (await repository.getFridgeItems()).single;
    await repository.updateFridgeItem(item);

    expect(endpoint.sent, [
      DateTime.utc(2026, 12, 4, 17),
      DateTime.utc(2026, 12, 4, 17),
    ]);
  });

  test('keeps a missing expiry empty', () async {
    expect(await _loadExpiry(null), isNull);
  });
}
