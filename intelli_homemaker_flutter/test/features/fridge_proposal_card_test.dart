import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;
import 'package:intelli_homemaker_flutter/features/assistant/application/assistant_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/serverpod_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/fridge_proposal.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/fridge_proposal_card.dart';
import 'package:intelli_homemaker_flutter/shared/theme/app_theme.dart';

const _familyUuid = '018e0000-0000-7000-8000-000000000001';
const _applyUuid = '018e0000-0000-7000-8000-000000000002';
const _foodUuid = '018e0000-0000-7000-8000-000000000003';
const _unitKgUuid = '018e0000-0000-7000-8000-000000000004';
const _unitHopUuid = '018e0000-0000-7000-8000-000000000005';
const _fridgeItemUpdateUuid = '018e0000-0000-7000-8000-000000000006';
const _fridgeItemDeleteUuid = '018e0000-0000-7000-8000-000000000007';
const _fridgeItemDeductUuid = '018e0000-0000-7000-8000-000000000008';

class _FakeFridgeItemEndpoint extends Fake
    implements protocol.EndpointFridgeItem {
  List<protocol.FridgeChangeInput> lastSent = const [];
  protocol.FridgeChangeResult nextResult = protocol.FridgeChangeResult(
    addedCount: 0,
    deductedCount: 0,
    removedCount: 0,
    updatedCount: 0,
    alreadyApplied: false,
  );

  @override
  Future<protocol.FridgeChangeResult> applyChanges(
    protocol.UuidValue familyGroupId,
    protocol.UuidValue applyKey,
    List<protocol.FridgeChangeInput> lines,
  ) async {
    lastSent = lines;
    return nextResult;
  }
}

class _FakeMeasuringUnitEndpoint extends Fake
    implements protocol.EndpointMeasuringUnit {
  @override
  Future<List<protocol.MeasuringUnit>> list({
    String? query,
    protocol.UuidValue? baseUnitId,
    int? limit,
    int? offset,
  }) async => [
    protocol.MeasuringUnit(
      id: protocol.UuidValue.fromString(_unitKgUuid),
      name: 'kg',
      baseUnitId: protocol.UuidValue.fromString(_unitKgUuid),
    ),
    protocol.MeasuringUnit(
      id: protocol.UuidValue.fromString(_unitHopUuid),
      name: 'hộp',
      baseUnitId: protocol.UuidValue.fromString(_unitHopUuid),
    ),
  ];
}

class _FakeAssistantEndpoint extends Fake
    implements protocol.EndpointAssistant {
  protocol.AssistantReply? nextReply;

  @override
  Future<protocol.AssistantReply> ask(
    protocol.UuidValue familyGroupId,
    protocol.UuidValue? conversationId,
    String question, {
    List<protocol.UuidValue>? recentRecipeIds,
  }) async => nextReply!;
}

class _FakeClient extends Fake implements protocol.Client {
  _FakeClient({
    required this.fridgeItem,
    required this.assistant,
    required this.measuringUnit,
  });

  @override
  final _FakeFridgeItemEndpoint fridgeItem;

  @override
  final _FakeAssistantEndpoint assistant;

  @override
  final _FakeMeasuringUnitEndpoint measuringUnit;
}

FridgeUnits _units() => const FridgeUnits({
  _unitKgUuid: FridgeUnit(baseUnitId: _unitKgUuid, name: 'kg'),
  _unitHopUuid: FridgeUnit(baseUnitId: _unitHopUuid, name: 'hộp'),
});

Widget _wrapCard({
  required FridgeProposal proposal,
  ValueChanged<FridgeProposalLine>? onRemoveLine,
  void Function(FridgeProposalLine, String)? onSelectRow,
  VoidCallback? onConfirm,
  VoidCallback? onDismiss,
  void Function(FridgeProposalLine, VoidCallback)? onEdit,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(
      body: SingleChildScrollView(
        child: FridgeProposalCard(
          proposal: proposal,
          onRemoveLine: onRemoveLine ?? (_) {},
          onSelectRow: onSelectRow ?? (_, _) {},
          onConfirm: onConfirm ?? () {},
          onDismiss: onDismiss ?? () {},
          onEdit: onEdit,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'hiển thị đủ 4 nhãn Thêm, Trừ, Sửa, Xóa; dòng Xóa màu danger và chỉ đọc không báo thiếu số lượng',
    (tester) async {
      final addLine = FridgeProposalLine(
        kind: FridgeLineKind.add,
        name: 'Cà chua',
        foodItemId: _foodUuid,
        quantity: 2,
        unitId: _unitKgUuid,
        unitName: 'kg',
      );
      final deductLine = FridgeProposalLine(
        kind: FridgeLineKind.deduct,
        name: 'Thịt heo',
        foodItemId: _foodUuid,
        quantity: 1,
        unitId: _unitKgUuid,
        unitName: 'kg',
        fridgeItemId: _fridgeItemDeductUuid,
        stockRows: const [
          FridgeStockRow(
            id: _fridgeItemDeductUuid,
            quantity: 3,
            unitId: _unitKgUuid,
            unitName: 'kg',
          ),
        ],
      );
      final updateLine = FridgeProposalLine(
        kind: FridgeLineKind.update,
        name: 'Trứng gà',
        foodItemId: _foodUuid,
        fridgeItemId: _fridgeItemUpdateUuid,
        quantity: 6,
        unitId: _unitHopUuid,
        unitName: 'hộp',
        expiry: DateTime.utc(2026, 12, 24, 17),
      );
      final deleteLine = FridgeProposalLine(
        kind: FridgeLineKind.delete,
        name: 'Sữa tươi',
        foodItemId: _foodUuid,
        fridgeItemId: _fridgeItemDeleteUuid,
        quantity: null,
        unitId: _unitHopUuid,
        unitName: 'hộp',
        expiry: DateTime.utc(2026, 12, 19, 17),
      );

      final proposal = FridgeProposal(
        familyGroupId: _familyUuid,
        applyKey: _applyUuid,
        units: _units(),
        lines: [addLine, deductLine, updateLine, deleteLine],
      );

      await tester.pumpWidget(
        _wrapCard(proposal: proposal, onEdit: (_, change) => change()),
      );

      expect(find.text('Thêm Cà chua: 2 kg'), findsOneWidget);
      expect(find.text('Trừ Thịt heo: 1 kg'), findsOneWidget);
      expect(find.text('Sửa Trứng gà: 6 hộp'), findsOneWidget);
      expect(find.text('Xóa Sữa tươi: hộp'), findsOneWidget);
      expect(find.text('Hạn 20/12/2026'), findsOneWidget);
      expect(find.text('Thiếu số lượng hoặc đơn vị'), findsNothing);
      expect(proposal.canConfirm, isTrue);

      final deleteText = tester.widget<Text>(find.text('Xóa Sữa tươi: hộp'));
      expect(deleteText.style?.color, AppColors.danger);

      // Dòng Xóa không sinh thêm ô sửa (chỉ có 3 TextFormField cho Thêm, Trừ, Sửa).
      expect(find.byType(TextFormField), findsNWidgets(3));
      // Dòng Xóa vẫn có nút bỏ dòng với tooltip và touch target tối thiểu 48dp.
      final removeDeleteButton = find.byTooltip('Bỏ dòng Sữa tươi');
      expect(removeDeleteButton, findsOneWidget);
      expect(
        tester.getSize(removeDeleteButton).height,
        greaterThanOrEqualTo(AppTouchTarget.min),
      );
      expect(
        tester.getSize(removeDeleteButton).width,
        greaterThanOrEqualTo(AppTouchTarget.min),
      );
    },
  );

  testWidgets(
    'dòng Sửa cho phép chỉnh số lượng, đơn vị, hạn dùng (UTC+7) và gửi đúng FridgeChangeKind.update',
    (tester) async {
      final updateLine = FridgeProposalLine(
        kind: FridgeLineKind.update,
        name: 'Thịt heo',
        foodItemId: _foodUuid,
        fridgeItemId: _fridgeItemUpdateUuid,
        quantity: 1,
        unitId: _unitKgUuid,
        unitName: 'kg',
        expiry: DateTime.utc(2026, 12, 19, 17),
      );
      final proposal = FridgeProposal(
        familyGroupId: _familyUuid,
        applyKey: _applyUuid,
        units: _units(),
        lines: [updateLine],
      );

      final fridgeEndpoint = _FakeFridgeItemEndpoint()
        ..nextResult = protocol.FridgeChangeResult(
          addedCount: 0,
          deductedCount: 0,
          removedCount: 0,
          updatedCount: 1,
          alreadyApplied: false,
        );
      final repo = ServerpodAssistantRepository(
        client: _FakeClient(
          fridgeItem: fridgeEndpoint,
          assistant: _FakeAssistantEndpoint(),
          measuringUnit: _FakeMeasuringUnitEndpoint(),
        ),
        activeFamilyGroupIdProvider: () =>
            protocol.UuidValue.fromString(_familyUuid),
      );
      final controller = AssistantController(repository: repo);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: ListenableBuilder(
                listenable: controller,
                builder: (_, _) => FridgeProposalCard(
                  proposal: proposal,
                  onRemoveLine: (l) =>
                      controller.removeProposalLine(proposal, l),
                  onSelectRow: (l, id) =>
                      controller.selectStockRow(proposal, l, id),
                  onConfirm: () => controller.confirmProposal(proposal),
                  onDismiss: () => controller.dismissProposal(proposal),
                  onEdit: (l, change) =>
                      controller.editLine(proposal, l, change),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Số lượng'),
        '2,5',
      );
      await tester.pump();

      await tester.tap(find.text('kg').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('hộp').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Đổi hạn dùng'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('22'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(updateLine.quantity, 2.5);
      expect(updateLine.unitId, _unitHopUuid);
      expect(updateLine.expiry, DateTime.utc(2026, 12, 21, 17));

      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();

      expect(fridgeEndpoint.lastSent, hasLength(1));
      final sent = fridgeEndpoint.lastSent.single;
      expect(sent.kind, protocol.FridgeChangeKind.update);
      expect(sent.fridgeItemId?.uuid, _fridgeItemUpdateUuid);
      expect(sent.foodItemId.uuid, _foodUuid);
      expect(sent.quantity, 2.5);
      expect(sent.measuringUnitId.uuid, _unitHopUuid);
      expect(sent.expiry, DateTime.utc(2026, 12, 21, 17));
      expect(proposal.result?.updatedCount, 1);
    },
  );

  test(
    'dòng Xóa gửi đúng FridgeChangeKind.delete kể cả khi số lượng bằng 0 hoặc null',
    () async {
      final fridgeEndpoint = _FakeFridgeItemEndpoint()
        ..nextResult = protocol.FridgeChangeResult(
          addedCount: 0,
          deductedCount: 0,
          removedCount: 2,
          updatedCount: 0,
          alreadyApplied: false,
        );
      final repo = ServerpodAssistantRepository(
        client: _FakeClient(
          fridgeItem: fridgeEndpoint,
          assistant: _FakeAssistantEndpoint(),
          measuringUnit: _FakeMeasuringUnitEndpoint(),
        ),
        activeFamilyGroupIdProvider: () =>
            protocol.UuidValue.fromString(_familyUuid),
      );

      final expiry = DateTime.utc(2026, 12, 19, 17);
      final proposal = FridgeProposal(
        familyGroupId: _familyUuid,
        applyKey: _applyUuid,
        units: _units(),
        lines: [
          FridgeProposalLine(
            kind: FridgeLineKind.delete,
            name: 'Sữa chua',
            foodItemId: _foodUuid,
            fridgeItemId: _fridgeItemDeleteUuid,
            quantity: null,
            unitId: _unitHopUuid,
            unitName: 'hộp',
            expiry: expiry,
          ),
          FridgeProposalLine(
            kind: FridgeLineKind.delete,
            name: 'Bơ',
            foodItemId: _foodUuid,
            fridgeItemId: _fridgeItemUpdateUuid,
            quantity: 0,
            unitId: _unitKgUuid,
            unitName: 'kg',
          ),
        ],
      );

      expect(proposal.canConfirm, isTrue);
      final result = await repo.applyFridgeChanges(proposal);

      expect(result.removedCount, 2);
      expect(fridgeEndpoint.lastSent, hasLength(2));
      expect(fridgeEndpoint.lastSent[0].kind, protocol.FridgeChangeKind.delete);
      expect(
        fridgeEndpoint.lastSent[0].fridgeItemId?.uuid,
        _fridgeItemDeleteUuid,
      );
      expect(fridgeEndpoint.lastSent[0].quantity, 0);
      expect(fridgeEndpoint.lastSent[0].expiry, expiry);
      expect(fridgeEndpoint.lastSent[1].kind, protocol.FridgeChangeKind.delete);
      expect(
        fridgeEndpoint.lastSent[1].fridgeItemId?.uuid,
        _fridgeItemUpdateUuid,
      );
      expect(fridgeEndpoint.lastSent[1].quantity, 0);
    },
  );

  testWidgets('bỏ một dòng Xóa khỏi thẻ thì dòng đó không được gửi đi', (
    tester,
  ) async {
    final keepDelete = FridgeProposalLine(
      kind: FridgeLineKind.delete,
      name: 'Sữa cũ',
      foodItemId: _foodUuid,
      fridgeItemId: _fridgeItemDeleteUuid,
      quantity: 1,
      unitId: _unitHopUuid,
      unitName: 'hộp',
    );
    final skipDelete = FridgeProposalLine(
      kind: FridgeLineKind.delete,
      name: 'Rau cải',
      foodItemId: _foodUuid,
      fridgeItemId: _fridgeItemUpdateUuid,
      quantity: 0.5,
      unitId: _unitKgUuid,
      unitName: 'kg',
    );
    final proposal = FridgeProposal(
      familyGroupId: _familyUuid,
      applyKey: _applyUuid,
      units: _units(),
      lines: [keepDelete, skipDelete],
    );

    final fridgeEndpoint = _FakeFridgeItemEndpoint()
      ..nextResult = protocol.FridgeChangeResult(
        addedCount: 0,
        deductedCount: 0,
        removedCount: 1,
        updatedCount: 0,
        alreadyApplied: false,
      );
    final repo = ServerpodAssistantRepository(
      client: _FakeClient(
        fridgeItem: fridgeEndpoint,
        assistant: _FakeAssistantEndpoint(),
        measuringUnit: _FakeMeasuringUnitEndpoint(),
      ),
      activeFamilyGroupIdProvider: () =>
          protocol.UuidValue.fromString(_familyUuid),
    );
    final controller = AssistantController(repository: repo);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => FridgeProposalCard(
                proposal: proposal,
                onRemoveLine: (l) => controller.removeProposalLine(proposal, l),
                onSelectRow: (l, id) =>
                    controller.selectStockRow(proposal, l, id),
                onConfirm: () => controller.confirmProposal(proposal),
                onDismiss: () => controller.dismissProposal(proposal),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Bỏ dòng Rau cải'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Rau cải'), findsNothing);
    expect(find.text('Xóa Sữa cũ: 1 hộp'), findsOneWidget);

    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();

    expect(fridgeEndpoint.lastSent, hasLength(1));
    expect(
      fridgeEndpoint.lastSent.single.fridgeItemId?.uuid,
      _fridgeItemDeleteUuid,
    );
  });

  testWidgets(
    'thông báo kết quả hiển thị đầy đủ updatedCount và removedCount khi áp dụng thành công',
    (tester) async {
      final proposal = FridgeProposal(
        familyGroupId: _familyUuid,
        applyKey: _applyUuid,
        units: _units(),
        lines: [
          FridgeProposalLine(
            kind: FridgeLineKind.update,
            name: 'Thịt heo',
            foodItemId: _foodUuid,
            fridgeItemId: _fridgeItemUpdateUuid,
            quantity: 2,
            unitId: _unitKgUuid,
            unitName: 'kg',
          ),
          FridgeProposalLine(
            kind: FridgeLineKind.delete,
            name: 'Sữa cũ',
            foodItemId: _foodUuid,
            fridgeItemId: _fridgeItemDeleteUuid,
            quantity: 1,
            unitId: _unitHopUuid,
            unitName: 'hộp',
          ),
        ],
      );
      proposal
        ..result = const FridgeApplyResult(
          addedCount: 1,
          deductedCount: 2,
          updatedCount: 3,
          removedCount: 4,
        )
        ..status = FridgeProposalStatus.applied;

      await tester.pumpWidget(_wrapCard(proposal: proposal));

      expect(
        find.text('Đã cập nhật tủ: thêm 1, trừ 2, sửa 3, xóa 4'),
        findsOneWidget,
      );
    },
  );

  test(
    'mapper ServerpodAssistantRepository ánh xạ đúng update và delete từ server',
    () async {
      final assistantEndpoint = _FakeAssistantEndpoint()
        ..nextReply = protocol.AssistantReply(
          text: 'Đã tạo đề xuất',
          suggestions: const [],
          allergyApplied: false,
          actions: const [],
          fridgeProposal: protocol.FridgeChangeProposal(
            familyGroupId: protocol.UuidValue.fromString(_familyUuid),
            missingFromFridge: const [],
            lines: [
              protocol.FridgeChangeLine(
                kind: protocol.FridgeChangeKind.update,
                rawName: 'Thịt heo',
                foodItem: protocol.FoodItem(
                  id: protocol.UuidValue.fromString(_foodUuid),
                  name: 'Thịt heo',
                ),
                quantity: 2,
                measuringUnit: protocol.MeasuringUnit(
                  id: protocol.UuidValue.fromString(_unitKgUuid),
                  name: 'kg',
                  baseUnitId: protocol.UuidValue.fromString(_unitKgUuid),
                ),
                fridgeItemId: protocol.UuidValue.fromString(
                  _fridgeItemUpdateUuid,
                ),
                stockOptions: const [],
                issues: const [],
              ),
              protocol.FridgeChangeLine(
                kind: protocol.FridgeChangeKind.delete,
                rawName: 'Sữa tươi',
                foodItem: protocol.FoodItem(
                  id: protocol.UuidValue.fromString(_foodUuid),
                  name: 'Sữa tươi',
                ),
                quantity: 1,
                measuringUnit: protocol.MeasuringUnit(
                  id: protocol.UuidValue.fromString(_unitHopUuid),
                  name: 'hộp',
                  baseUnitId: protocol.UuidValue.fromString(_unitHopUuid),
                ),
                fridgeItemId: protocol.UuidValue.fromString(
                  _fridgeItemDeleteUuid,
                ),
                stockOptions: const [],
                issues: const [],
              ),
            ],
          ),
        );

      final repo = ServerpodAssistantRepository(
        client: _FakeClient(
          fridgeItem: _FakeFridgeItemEndpoint(),
          assistant: assistantEndpoint,
          measuringUnit: _FakeMeasuringUnitEndpoint(),
        ),
        activeFamilyGroupIdProvider: () =>
            protocol.UuidValue.fromString(_familyUuid),
      );

      final answer = await repo.ask(question: 'Sửa thịt thành 2kg và xóa sữa');
      final proposal = answer.fridgeProposal!;
      expect(proposal.lines, hasLength(2));
      expect(proposal.lines[0].kind, FridgeLineKind.update);
      expect(proposal.lines[0].fridgeItemId, _fridgeItemUpdateUuid);
      expect(proposal.lines[1].kind, FridgeLineKind.delete);
      expect(proposal.lines[1].fridgeItemId, _fridgeItemDeleteUuid);

      // Kiểm tra MockAssistantRepository đếm đúng updatedCount và removedCount.
      final mockRepo = MockAssistantRepository(consented: true);
      final mockResult = await mockRepo.applyFridgeChanges(proposal);
      expect(mockResult.updatedCount, 1);
      expect(mockResult.removedCount, 1);
    },
  );
}
