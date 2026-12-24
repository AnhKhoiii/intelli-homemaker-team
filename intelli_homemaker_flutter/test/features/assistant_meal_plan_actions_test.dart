import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/action_proposal_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_failure.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/action_proposal_card.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/meal_suggestion_card.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_type.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_draft.dart';
import '../support/assistant_controllers.dart';
import '../support/assistant_chat_harness.dart';

DateTime _tomorrow() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + 1);
}

/// Trả về một thẻ món có công thức và hai đề xuất hành động.
class _Repository extends MockAssistantRepository {
  _Repository() : super(consented: true);

  final List<String?> askedFamilies = [];

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) async {
    askedFamilies.add(activeFamilyId);
    const canhChua = MealSuggestionView(
      recipeId: 'r1',
      name: 'Canh chua',
      missing: ['Dứa'],
      missingItems: [
        MissingItemView(foodItemId: 'f-dua', name: 'Dứa', quantity: 1),
      ],
    );
    return AssistantAnswer(
      text: 'Mình đã chuẩn bị đề xuất, bạn bấm xác nhận nhé.',
      conversationId: conversationId ?? 'conv-1',
      suggestions: const [canhChua],
      actions: [
        AssistantActionView(
          kind: AssistantActionKind.addToMealPlan,
          meal: canhChua,
          date: _tomorrow(),
          mealType: MealType.dinner,
        ),
        AssistantActionView(
          kind: AssistantActionKind.createShoppingTask,
          meal: canhChua,
          date: _tomorrow(),
        ),
      ],
    );
  }
}

Future<void> _openChatAndAsk(
  WidgetTester tester,
  _Repository repository, {
  VoidCallback? onMealPlanChanged,
  Future<void> Function(TaskDraft draft)? onCreateTask,
  String? familyName,
}) async {
  tester.view.physicalSize = const Size(900, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: buildAssistantChat(
        repository: repository,
        onGoToFamily: () {},
        familyName: familyName,
        onMealPlanChanged: onMealPlanChanged,
        onCreateTask: onCreateTask,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'Thêm canh chua tối mai');
  await tester.pump();
  await tester.tap(find.byTooltip('Gửi'));
  await tester.pumpAndSettle();
}

void main() {
  group('family binding', () {
    test('the chat keeps the family it was opened with', () async {
      final repository = _Repository()..familyId = 'family-a';
      final controller = assistantControllerFor(repository);
      await controller.send('một');

      repository.familyId = 'family-b';
      await controller.send('hai');

      expect(controller.familyGroupId, 'family-a');
      expect(repository.askedFamilies, ['family-a']);
      final refused = controller.messages.last;
      expect(refused.text, 'hai');
      expect(refused.error, AssistantFailure.familyChangedMessage);
      expect(refused.canRetry, isFalse);
    });

    test('opening after the family changed loads nothing', () async {
      final repository = _Repository()..familyId = 'family-a';
      final controller = assistantControllerFor(repository);
      repository.familyId = 'family-b';

      await controller.open();

      expect(controller.notice, AssistantFailure.familyChangedMessage);
      expect(controller.messages, isEmpty);
    });

    testWidgets('the AppBar names the family', (tester) async {
      await _openChatAndAsk(tester, _Repository(), familyName: 'Nhà Minh');

      expect(find.text('Gia đình: Nhà Minh'), findsOneWidget);
    });
  });

  group('add to meal plan', () {
    const withRecipe = MealSuggestionView(recipeId: 'r1', name: 'Canh chua');
    final day = DateTime(2026, 12, 9);

    test('adds once into the chat family, then reports a duplicate', () async {
      final repository = _Repository()..familyId = 'family-a';
      final controller = actionControllerFor(
        repository,
        assistantControllerFor(repository),
      );

      final first = await controller.addToMealPlan(
        withRecipe,
        date: day,
        mealType: MealType.dinner,
      );
      final second = await controller.addToMealPlan(
        withRecipe,
        date: day,
        mealType: MealType.dinner,
      );

      expect(first, AddToMealPlanOutcome.added);
      expect(second, AddToMealPlanOutcome.alreadyPlanned);
      expect(repository.plannedMeals, {'family-a|2026-12-9|dinner|r1'});
    });

    test('dishes without a recipe and a changed family are refused', () async {
      final repository = _Repository()..familyId = 'family-a';
      final controller = actionControllerFor(
        repository,
        assistantControllerFor(repository),
      );

      expect(
        await controller.addToMealPlan(
          const MealSuggestionView(name: 'Phở'),
          date: day,
          mealType: MealType.lunch,
        ),
        AddToMealPlanOutcome.noRecipe,
      );
      repository.familyId = 'family-b';
      expect(
        await controller.addToMealPlan(
          withRecipe,
          date: day,
          mealType: MealType.lunch,
        ),
        AddToMealPlanOutcome.familyChanged,
      );
      expect(repository.plannedMeals, isEmpty);
    });

    testWidgets('the card button picks tomorrow dinner', (tester) async {
      final repository = _Repository()..familyId = 'family-a';
      var changed = 0;
      await _openChatAndAsk(
        tester,
        repository,
        onMealPlanChanged: () => changed++,
      );

      final cardButton = find.descendant(
        of: find.byType(MealSuggestionCard),
        matching: find.text('Thêm vào lịch ăn'),
      );
      await tester.tap(cardButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ngày mai'));
      await tester.tap(find.text('Bữa tối'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Thêm vào lịch ăn'));
      await tester.pumpAndSettle();

      final t = _tomorrow();
      expect(repository.plannedMeals, {
        'family-a|${t.year}-${t.month}-${t.day}|dinner|r1',
      });
      expect(changed, 1);
      expect(
        find.text('Đã thêm "Canh chua" vào bữa tối ngày mai.'),
        findsOneWidget,
      );
    });
  });

  group('action proposals', () {
    Finder confirmOf(String description) => find.descendant(
      of: find.ancestor(
        of: find.text(description),
        matching: find.byType(ActionProposalCard),
      ),
      matching: find.text('Xác nhận'),
    );

    testWidgets('nothing runs until the meal plan proposal is confirmed', (
      tester,
    ) async {
      final repository = _Repository()..familyId = 'family-a';
      var changed = 0;
      await _openChatAndAsk(
        tester,
        repository,
        onMealPlanChanged: () => changed++,
      );

      expect(find.text('Xác nhận'), findsNWidgets(2));
      expect(repository.plannedMeals, isEmpty);

      await tester.tap(confirmOf('Thêm "Canh chua" vào bữa tối ngày mai'));
      await tester.pumpAndSettle();

      expect(repository.plannedMeals, hasLength(1));
      expect(changed, 1);
      expect(find.text('Đã xong'), findsOneWidget);
    });

    testWidgets('a shopping proposal opens the shopping sheet with its date', (
      tester,
    ) async {
      final repository = _Repository()..familyId = 'family-a';
      final drafts = <TaskDraft>[];
      await _openChatAndAsk(
        tester,
        repository,
        onCreateTask: (draft) async => drafts.add(draft),
      );

      await tester.tap(
        confirmOf('Tạo việc đi chợ cho "Canh chua", hạn ngày mai'),
      );
      await tester.pumpAndSettle();
      expect(drafts, isEmpty);

      await tester.tap(find.text('Tạo công việc'));
      await tester.pumpAndSettle();

      expect(drafts, hasLength(1));
      final t = _tomorrow();
      final due = drafts.single.dueDate!;
      expect(DateTime(due.year, due.month, due.day), t);
      expect(find.text('Đã xong'), findsOneWidget);
    });
  });
}
