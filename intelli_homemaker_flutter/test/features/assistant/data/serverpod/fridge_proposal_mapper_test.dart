import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;
import 'package:intelli_homemaker_flutter/features/assistant/data/serverpod/fridge_proposal_mapper.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/fridge_proposal.dart';

// covers: AC-2
void main() {
  protocol.UuidValue uuid(String value) => protocol.UuidValue.fromString(value);

  const familyUuid = '018e0000-0000-7000-8000-00000000fa01';
  const foodUuid = '018e0000-0000-7000-8000-0000000000b1';
  const fridgeItemUuid = '018e0000-0000-7000-8000-0000000000f1';
  const unitGramUuid = '018e0000-0000-7000-8000-0000000000u1';
  const unitKgUuid = '018e0000-0000-7000-8000-0000000000u2';
  const extraUnitUuid = '018e0000-0000-7000-8000-0000000000u3';

  protocol.MeasuringUnit makeUnit(String id, String name, double scale) =>
      protocol.MeasuringUnit(
        id: uuid(id),
        name: name,
        baseUnitId: uuid(unitGramUuid),
        scaleFactor: scale,
      );

  group('fridgeUnitsFor & fridgeProposalView', () {
    test('collects units from lines, stockOptions, and extra units', () {
      final gram = makeUnit(unitGramUuid, 'g', 1);
      final kg = makeUnit(unitKgUuid, 'kg', 1000);
      final extra = makeUnit(extraUnitUuid, 'lạng', 100);

      final proposal = protocol.FridgeChangeProposal(
        familyGroupId: uuid(familyUuid),
        missingFromFridge: const [],
        lines: [
          protocol.FridgeChangeLine(
            kind: protocol.FridgeChangeKind.deduct,
            rawName: 'Thịt bò',
            quantity: 200,
            measuringUnit: gram,
            issues: const [],
            stockOptions: [
              protocol.FridgeStockOption(
                fridgeItemId: uuid(fridgeItemUuid),
                quantity: 1,
                measuringUnit: kg,
              ),
            ],
          ),
        ],
      );

      final units = fridgeUnitsFor(proposal, extra: [extra]);
      expect(
        units.byId.keys,
        containsAll([unitGramUuid, unitKgUuid, extraUnitUuid]),
      );
      expect(units.byId[unitKgUuid]?.scaleFactor, 1000);
    });

    test(
      'maps all four FridgeChangeKind values and falls back to raw fields',
      () {
        final gram = makeUnit(unitGramUuid, 'g', 1);
        final expiry = DateTime.utc(2026, 12, 20);

        final proposal = protocol.FridgeChangeProposal(
          familyGroupId: uuid(familyUuid),
          recipeName: 'Phở bò',
          missingFromFridge: const ['Hành'],
          lines: [
            protocol.FridgeChangeLine(
              kind: protocol.FridgeChangeKind.add,
              rawName: 'Thịt bò raw',
              rawUnit: 'g',
              foodItem: protocol.FoodItem(id: uuid(foodUuid), name: 'Thịt bò'),
              quantity: 500,
              measuringUnit: gram,
              expiry: expiry,
              stockOptions: const [],
              issues: const [],
            ),
            protocol.FridgeChangeLine(
              kind: protocol.FridgeChangeKind.deduct,
              fridgeItemId: uuid(fridgeItemUuid),
              rawName: 'Gia vị lạ',
              rawUnit: 'nhúm',
              quantity: 1,
              stockOptions: const [],
              issues: const [],
            ),
            protocol.FridgeChangeLine(
              kind: protocol.FridgeChangeKind.update,
              fridgeItemId: uuid(fridgeItemUuid),
              rawName: 'Sữa',
              quantity: 2,
              stockOptions: const [],
              issues: const [],
            ),
            protocol.FridgeChangeLine(
              kind: protocol.FridgeChangeKind.delete,
              fridgeItemId: uuid(fridgeItemUuid),
              rawName: 'Cà chua',
              stockOptions: const [],
              issues: const [],
            ),
          ],
        );

        final units = fridgeUnitsFor(proposal);
        final view = fridgeProposalView(proposal, units);

        expect(view.familyGroupId, familyUuid);
        expect(view.applyKey, isNotEmpty);
        expect(view.recipeName, 'Phở bò');
        expect(view.missingFromFridge, ['Hành']);
        expect(view.lines.map((l) => l.kind), [
          FridgeLineKind.add,
          FridgeLineKind.deduct,
          FridgeLineKind.update,
          FridgeLineKind.delete,
        ]);
        expect(view.lines[0].name, 'Thịt bò');
        expect(view.lines[0].unitName, 'g');
        expect(view.lines[0].expiry, expiry);
        expect(view.lines[1].name, 'Gia vị lạ');
        expect(view.lines[1].unitName, 'nhúm');
      },
    );
  });

  group('fridgeChangeInputs', () {
    test(
      'maps sendable lines with add null fridgeItemId and delete zero qty fallback',
      () {
        final units = FridgeUnits({
          unitGramUuid: const FridgeUnit(
            baseUnitId: unitGramUuid,
            scaleFactor: 1,
            name: 'g',
          ),
        });
        final proposal = FridgeProposal(
          units: units,
          familyGroupId: familyUuid,
          applyKey: 'key-1',
          lines: [
            FridgeProposalLine(
              kind: FridgeLineKind.add,
              fridgeItemId: fridgeItemUuid,
              name: 'Trứng',
              foodItemId: foodUuid,
              quantity: 6,
              unitId: unitGramUuid,
            ),
            FridgeProposalLine(
              kind: FridgeLineKind.delete,
              fridgeItemId: fridgeItemUuid,
              name: 'Cà chua',
              foodItemId: foodUuid,
              quantity: null,
              unitId: null,
            ),
          ],
        );

        final inputs = fridgeChangeInputs(proposal);
        expect(inputs, hasLength(2));

        expect(inputs[0].kind, protocol.FridgeChangeKind.add);
        expect(inputs[0].fridgeItemId, isNull);
        expect(inputs[0].foodItemId, uuid(foodUuid));
        expect(inputs[0].quantity, 6);
        expect(inputs[0].measuringUnitId, uuid(unitGramUuid));

        expect(inputs[1].kind, protocol.FridgeChangeKind.delete);
        expect(inputs[1].fridgeItemId, uuid(fridgeItemUuid));
        expect(inputs[1].quantity, 0);
        expect(inputs[1].measuringUnitId, uuid(unitGramUuid));
      },
    );

    test('falls back to zero UUID when unitId is null and no units exist', () {
      final proposal = FridgeProposal(
        units: const FridgeUnits({}),
        familyGroupId: familyUuid,
        applyKey: 'key-2',
        lines: [
          FridgeProposalLine(
            kind: FridgeLineKind.delete,
            fridgeItemId: fridgeItemUuid,
            name: 'Cà chua',
            foodItemId: foodUuid,
          ),
        ],
      );

      final inputs = fridgeChangeInputs(proposal);
      expect(
        inputs.single.measuringUnitId.uuid,
        '00000000-0000-0000-0000-000000000000',
      );
    });
  });
}
