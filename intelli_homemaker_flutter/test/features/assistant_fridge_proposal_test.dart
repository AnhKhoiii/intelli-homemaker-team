import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/assistant_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/fridge_proposal_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/fridge_proposal.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/fridge_proposal_card.dart';
import 'package:intelli_homemaker_flutter/shared/theme/app_theme.dart';
import '../support/assistant_controllers.dart';
import '../support/assistant_chat_harness.dart';

class _Repository extends MockAssistantRepository {
  _Repository() : super(consented: true);

  final keys = <String>[];
  Completer<void>? gate;
  bool fail = false;
  FridgeApplyFailure? failure;
  final recentRecipeIds = <List<String>>[];
  String reply = '';

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) {
    this.recentRecipeIds.add(recentRecipeIds);
    final answer = super.ask(
      conversationId: conversationId,
      question: question,
    );
    if (reply.isEmpty) return answer;
    return answer.then(
      (a) => AssistantAnswer(text: reply, fridgeProposal: a.fridgeProposal),
    );
  }

  @override
  Future<FridgeApplyResult> applyFridgeChanges(FridgeProposal proposal) async {
    keys.add(proposal.applyKey);
    await gate?.future;
    if (fail) throw const FridgeApplyFailure();
    if (failure case final error?) throw error;
    return super.applyFridgeChanges(proposal);
  }
}

void main() {
  late _Repository repository;
  late List<String> changed;
  late AssistantController chat;
  late FridgeProposalController controller;

  setUp(() {
    repository = _Repository();
    changed = [];
    chat = assistantControllerFor(repository);
    controller = fridgeControllerFor(
      repository,
      chat: chat,
      onFridgeChanged: changed.add,
    );
  });

  Future<FridgeProposal> propose() async {
    await chat.send('Tôi vừa mua thịt');
    return chat.messages.last.fridgeProposal!;
  }

  test('bấm xác nhận hai lần chỉ ghi một lần và báo tủ đổi', () async {
    final proposal = await propose();
    repository.gate = Completer<void>();

    final first = controller.confirmProposal(proposal);
    final second = controller.confirmProposal(proposal);
    repository.gate!.complete();
    await Future.wait([first, second]);

    expect(repository.keys, hasLength(1));
    expect(proposal.status, FridgeProposalStatus.applied);
    expect(changed, ['mock-family']);
  });

  test('lỗi giữ nguyên thẻ và thử lại cùng khóa', () async {
    final proposal = await propose();
    repository.fail = true;
    await controller.confirmProposal(proposal);

    expect(proposal.status, FridgeProposalStatus.editing);
    expect(proposal.error, FridgeApplyFailure.retryMessage);
    expect(proposal.lines, hasLength(1));
    expect(changed, isEmpty);

    repository.fail = false;
    await controller.confirmProposal(proposal);
    expect(repository.keys.toSet(), hasLength(1));
    expect(proposal.status, FridgeProposalStatus.applied);
  });

  test('bỏ qua hoặc bỏ hết dòng thì không gọi server', () async {
    final dismissed = await propose();
    controller.dismissProposal(dismissed);
    await controller.confirmProposal(dismissed);

    final emptied = await propose();
    controller.removeProposalLine(emptied, emptied.lines.single);
    await controller.confirmProposal(emptied);

    expect(repository.keys, isEmpty);
    expect(dismissed.status, FridgeProposalStatus.dismissed);
    expect(emptied.canConfirm, isFalse);
  });

  group('dòng trừ', () {
    const units = FridgeUnits({
      'kg': FridgeUnit(baseUnitId: 'kg'),
      'g': FridgeUnit(baseUnitId: 'kg', scaleFactor: 0.001),
      'hop': FridgeUnit(baseUnitId: 'hop'),
    });

    FridgeStockRow row(String id, double quantity, [String unit = 'kg']) =>
        FridgeStockRow(
          id: id,
          quantity: quantity,
          unitId: unit,
          unitName: unit,
        );

    FridgeProposalLine deduct(
      double quantity,
      List<FridgeStockRow> rows, {
      String unit = 'kg',
    }) => FridgeProposalLine(
      kind: FridgeLineKind.deduct,
      name: 'Thịt',
      foodItemId: 'food',
      quantity: quantity,
      unitId: unit,
      unitName: unit,
      stockRows: rows,
      fridgeItemId: rows.isEmpty ? null : rows.first.id,
    );

    FridgeProposal card(List<FridgeProposalLine> lines) => FridgeProposal(
      familyGroupId: 'family',
      applyKey: 'key',
      units: units,
      lines: lines,
    );

    testWidgets('thẻ vẽ dòng trừ trên màn hẹp, chọn được dòng khác', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 700)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final line = deduct(1500, [row('a', 1), row('b', 2)], unit: 'g');
      final proposal = card([line, deduct(1, [])]);
      String? picked;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: FridgeProposalCard(
                proposal: proposal,
                onRemoveLine: (_) {},
                onSelectRow: (_, rowId) => picked = rowId,
                onConfirm: () {},
                onDismiss: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('1500 g = 1,5 kg'), findsOneWidget);
      expect(
        find.text(
          'Trừ 1 kg từ dòng không ghi hạn, 0,5 kg từ dòng không ghi hạn',
        ),
        findsOneWidget,
      );
      expect(find.text('Tủ không có món này'), findsOneWidget);
      await tester.tap(find.text('Từ dòng 1 kg, không ghi hạn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Từ dòng 2 kg, không ghi hạn').last);
      await tester.pumpAndSettle();

      expect(picked, 'b');
      expect(tester.takeException(), isNull);
    });

    test('chia từ dòng đã chọn và báo phần không đủ', () {
      final line = deduct(3500, [row('a', 1), row('b', 2)], unit: 'g');
      final proposal = card([line]);

      final plan = proposal.planFor(line);

      expect(plan.takes.map((t) => (t.row.id, t.amount)), [
        ('a', 1),
        ('b', 2),
      ]);
      expect(plan.shortfall, closeTo(500, 1e-6));
      expect(proposal.canConfirm, isTrue);
    });

    test('hai dòng cùng dòng tủ thì dòng sau lấy phần còn lại như server', () {
      final rows = [row('a', 2), row('b', 2)];
      final first = deduct(2, rows);
      final second = deduct(3, rows);
      final proposal = card([first, second]);

      expect(proposal.planFor(first).takes.map((t) => (t.row.id, t.amount)), [
        ('a', 2),
      ]);
      final plan = proposal.planFor(second);
      expect(plan.takes.map((t) => (t.row.id, t.amount)), [('b', 2)]);
      expect(plan.shortfall, closeTo(1, 1e-6));
    });

    testWidgets('thẻ báo khi một dòng phải lấy từ dòng tủ khác dòng chọn', (
      tester,
    ) async {
      final rows = [row('a', 2), row('b', 2)];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: FridgeProposalCard(
                proposal: card([deduct(2, rows), deduct(1, rows)]),
                onRemoveLine: (_) {},
                onSelectRow: (_, _) {},
                onConfirm: () {},
                onDismiss: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Trừ 1 kg từ dòng không ghi hạn'), findsOneWidget);
    });

    test('đơn vị lệch thì khóa, đổi dòng tủ thì mở', () {
      final line = deduct(1, [row('a', 1, 'hop'), row('b', 1)]);
      final proposal = card([line]);

      expect(proposal.issueOf(line), FridgeLineIssue.unitMismatch);
      expect(proposal.canConfirm, isFalse);

      controller.selectStockRow(proposal, line, 'b');
      expect(proposal.canConfirm, isTrue);
    });

    test('món tủ không có không được gửi và không chặn dòng khác', () {
      final missing = deduct(1, []);
      final ok = deduct(1, [row('a', 1)]);

      expect(card([missing]).canConfirm, isFalse);
      expect(card([missing, ok]).canConfirm, isTrue);
      expect(card([missing, ok]).sendableLines, [ok]);
    });

    test('rowGone tô đúng dòng trong các dòng đã gửi', () async {
      final missing = deduct(1, []);
      final gone = deduct(1, [row('a', 1)]);
      final proposal = card([missing, gone]);
      repository.failure = const FridgeApplyFailure('Tủ đã thay đổi.', [0]);

      await controller.confirmProposal(proposal);

      expect(proposal.failedLines, {gone});
      controller.removeProposalLine(proposal, gone);
      expect(proposal.failedLines, isEmpty);
    });
  });

  test('gửi công thức của các thẻ món đang hiện ở lượt sau', () async {
    await chat.send('Hôm nay nấu gì');
    await chat.send('Tôi nấu xong rồi');
    await chat.send('Tủ còn gì');

    expect(repository.recentRecipeIds, [
      <String>[],
      ['mock-recipe'],
      ['mock-recipe'],
    ]);
  });

  testWidgets('thẻ ghi công thức và nguyên liệu tủ không có', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: FridgeProposalCard(
            proposal: FridgeProposal(
              familyGroupId: 'family',
              applyKey: 'key',
              recipeName: 'Canh chua cá',
              missingFromFridge: const ['Dứa', 'Me'],
              lines: [],
            ),
            onRemoveLine: (_) {},
            onSelectRow: (_, _) {},
            onConfirm: () {},
            onDismiss: () {},
          ),
        ),
      ),
    );

    expect(find.text('Từ công thức: Canh chua cá'), findsOneWidget);
    expect(find.text('Tủ không có: Dứa, Me'), findsOneWidget);
  });

  testWidgets('thẻ hiện dòng thêm và đổi chữ sau khi xác nhận', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: buildAssistantChat(
          repository: repository,
          onGoToFamily: () {},
          onFridgeChanged: changed.add,
          onOpenFridge: () => changed.add('mở tủ'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Tôi vừa mua thịt');
    await tester.pump();
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();

    expect(find.text('Thêm Thịt heo: 1 kg'), findsOneWidget);
    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();

    expect(find.text('Đã cập nhật tủ: thêm 1, trừ 0'), findsOneWidget);
    expect(changed, ['mock-family']);
    await tester.tap(find.text('Xem tủ lạnh'));
    expect(changed.last, 'mở tủ');
  });

  test('thẻ mới khóa thẻ cũ chưa xác nhận', () async {
    final first = await propose();
    final second = await propose();

    expect(first.status, FridgeProposalStatus.superseded);
    await controller.confirmProposal(first);
    expect(repository.keys, isEmpty);
    expect(second.canConfirm, isTrue);
  });

  test('thẻ cũ đang gửi mà lỗi thì không mở lại', () async {
    final first = await propose();
    repository
      ..gate = Completer<void>()
      ..fail = true;
    final sending = controller.confirmProposal(first);
    await propose();
    repository.gate!.complete();
    await sending;

    expect(first.status, FridgeProposalStatus.superseded);
  });

  testWidgets('sửa dòng chưa khớp: tìm món, số lượng, đơn vị', (tester) async {
    final line = FridgeProposalLine(name: 'thịt ba rọi');
    final proposal = FridgeProposal(
      familyGroupId: 'family',
      applyKey: 'key',
      units: const FridgeUnits({
        'kg': FridgeUnit(baseUnitId: 'kg', name: 'kg'),
      }),
      lines: [line],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => FridgeProposalCard(
                proposal: proposal,
                onRemoveLine: (_) {},
                onSelectRow: (_, _) {},
                onConfirm: () {},
                onDismiss: () {},
                onEdit: (l, change) => controller.editLine(proposal, l, change),
                searchFoods: controller.searchFoods,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Chưa có trong danh mục: thịt ba rọi'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Tìm món trong danh mục'),
      'heo',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thịt heo'));
    await tester.pumpAndSettle();
    expect(find.text('Thiếu số lượng hoặc đơn vị'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Số lượng'),
      '0,5',
    );
    await tester.tap(find.text('Đơn vị'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('kg').last);
    await tester.pumpAndSettle();

    expect(line.foodItemId, 'mock-food');
    expect(line.quantity, 0.5);
    expect(line.unitId, 'kg');
    expect(proposal.canConfirm, isTrue);
    expect(find.text('Thêm Thịt heo: 0,5 kg'), findsOneWidget);
  });

  testWidgets('chọn hạn lưu 00:00 giờ Việt Nam của ngày đó', (tester) async {
    final line = FridgeProposalLine(
      name: 'Thịt heo',
      foodItemId: 'food',
      expiry: DateTime.utc(2026, 12, 19, 17),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: FridgeProposalCard(
              proposal: FridgeProposal(
                familyGroupId: 'family',
                applyKey: 'key',
                lines: [line],
              ),
              onRemoveLine: (_) {},
              onSelectRow: (_, _) {},
              onConfirm: () {},
              onDismiss: () {},
              onEdit: (_, change) => change(),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Hạn 20/12/2026'), findsOneWidget);
    await tester.tap(find.text('Đổi hạn dùng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('22'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(line.expiry, DateTime.utc(2026, 12, 21, 17));
  });
}
