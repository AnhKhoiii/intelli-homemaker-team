import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/action_proposal_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/actions/action_proposal_handler.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/actions/action_proposal_registry.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/action_proposal_card.dart';

import '../support/assistant_chat_harness.dart';

/// Sổ đăng ký các lớp xử lý đề xuất (spec 0008, AC-4).
class _FakeHandler implements ActionProposalHandler {
  _FakeHandler(this.kind);

  @override
  final AssistantActionKind kind;

  final List<AssistantActionView> confirmed = [];

  @override
  ActionCardContent content(AssistantActionView action, DateTime now) =>
      const ActionCardContent(
        title: 'Loại đề xuất giả',
        icon: Icons.star,
        confirmLabel: 'Làm đi',
        confirmIcon: Icons.bolt,
      );

  @override
  List<Widget> details(
    BuildContext context,
    AssistantActionView action,
    DateTime now,
  ) => const [Text('Chi tiết giả')];

  @override
  Future<void> confirm(
    BuildContext chatContext,
    AssistantActionView action,
  ) async => confirmed.add(action);
}

ActionProposalRegistry _standard() {
  final repository = MockAssistantRepository();
  return ActionProposalRegistry.standard(
    actions: ActionProposalController(
      mealPlans: repository,
      familyGroupId: 'family-a',
      isFamilyCurrent: () => true,
    ),
    mealPlans: repository,
    tasks: FakeAssistantTaskActions(),
    recipes: FakeAssistantRecipeActions(),
    onMealPlanChanged: () {},
  );
}

void main() {
  test('AC-4: sổ chuẩn có đúng một lớp cho mỗi AssistantActionKind', () {
    final registry = _standard();
    for (final kind in AssistantActionKind.values) {
      final handler = registry.handlerFor(kind);
      expect(handler, isNotNull, reason: 'thiếu lớp cho ${kind.name}');
      expect(handler!.kind, kind);
    }
    expect(registry.kinds.toSet(), AssistantActionKind.values.toSet());
    expect(registry.kinds, hasLength(AssistantActionKind.values.length));
  });

  test('AC-4: đăng ký trùng loại thì ném ArgumentError', () {
    expect(
      () => ActionProposalRegistry([
        _FakeHandler(AssistantActionKind.updateTask),
        _FakeHandler(AssistantActionKind.updateTask),
      ]),
      throwsArgumentError,
    );
  });

  test('AC-4: loại chưa đăng ký trả null', () {
    final registry = ActionProposalRegistry([
      _FakeHandler(AssistantActionKind.updateTask),
    ]);
    expect(registry.handlerFor(AssistantActionKind.deleteTask), isNull);
  });

  testWidgets('AC-4: lớp giả hiện được và xác nhận được qua thẻ chung', (
    tester,
  ) async {
    final handler = _FakeHandler(AssistantActionKind.updateTask);
    final registry = ActionProposalRegistry([handler]);
    final action = AssistantActionView(
      kind: AssistantActionKind.updateTask,
      meal: const MealSuggestionView(name: 'x'),
    );
    final context = await pumpChatContext(tester);
    final confirmed = <AssistantActionView>[];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: ActionProposalCard(
            action: action,
            handler: registry.handlerFor(action.kind)!,
            onConfirm: confirmed.add,
          ),
        ),
      ),
    );
    expect(find.text('Loại đề xuất giả'), findsOneWidget);
    expect(find.text('Chi tiết giả'), findsOneWidget);
    expect(find.text('Làm đi'), findsOneWidget);

    await tester.tap(find.text('Làm đi'));
    await tester.pump();
    expect(confirmed, [action]);

    // Màn chat gọi `confirm` của lớp với context của chính nó.
    await registry.handlerFor(action.kind)!.confirm(context, action);
    expect(handler.confirmed, [action]);
  });
}
