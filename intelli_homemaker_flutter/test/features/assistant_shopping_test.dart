import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/shopping_task.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/meal_suggestion_card.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/shopping_task_sheet.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_assignee.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_draft.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_item.dart';

void main() {
  group('shoppingTaskFrom', () {
    const pineapple = MissingItemView(
      foodItemId: 'food-1',
      name: 'Dứa',
      quantity: 0.5,
      unitId: 'unit-1',
      unitName: 'quả',
    );
    const scallion = MissingItemView(
      foodItemId: 'food-2',
      name: 'Hành lá',
      quantity: 1,
      unitId: 'unit-2',
      unitName: 'bó',
    );
    const tomato = MissingItemView(
      foodItemId: 'food-3',
      name: 'Cà chua',
      quantity: 0,
    );
    const egg = MissingItemView(
      foodItemId: 'food-4',
      name: 'Trứng',
      quantity: 2.0,
      unitId: 'unit-3',
      unitName: 'quả',
    );
    const assignee = TaskAssignee(
      id: '1',
      name: 'Minh Châu',
      avatarText: 'MC',
    );

    test(
      'excludes unticked items and lists chosen then unmatched in description',
      () {
        const suggestion = MealSuggestionView(
          name: 'Canh chua cá',
          missing: ['dua', 'Hành lá', 'Cà chua', 'Trứng', 'Rau ngổ', 'Ớt hiểm'],
          missingItems: [pineapple, scallion, tomato, egg],
        );
        final due = DateTime(2026, 12, 10);

        final draft = shoppingTaskFrom(
          suggestion,
          chosen: const [pineapple, tomato, egg],
          assignee: assignee,
          dueDate: due,
        );

        expect(draft.title, 'Đi chợ: Canh chua cá');
        expect(draft.scope, TaskScope.family);
        expect(draft.assignee, assignee);
        expect(draft.dueDate, due);
        expect(draft.items, hasLength(3));
        expect(draft.items[0].foodItemId, 'food-1');
        expect(draft.items[0].name, 'Dứa');
        expect(draft.items[0].quantity, 0.5);
        expect(draft.items[0].measuringUnitId, 'unit-1');
        expect(draft.items[0].unitName, 'quả');
        expect(draft.items[1].foodItemId, 'food-3');
        expect(draft.items[1].name, 'Cà chua');
        expect(draft.items[1].unitName, isNull);
        expect(
          draft.description,
          'Cần mua: Dứa (0,5 quả), Cà chua, Trứng (2 quả), Rau ngổ, Ớt hiểm',
        );
      },
    );

    test('truncates long titles to at most 150 characters', () {
      final longName = 'Món rất dài ${'a' * 200}';
      final suggestion = MealSuggestionView(
        name: longName,
        missing: const ['Dứa'],
        missingItems: const [pineapple],
      );

      final draft = shoppingTaskFrom(
        suggestion,
        chosen: const [pineapple],
      );

      expect(draft.title.length, lessThanOrEqualTo(maxShoppingTaskTitleLength));
      expect(draft.title.endsWith('…'), isTrue);
      expect(draft.description, 'Cần mua: Dứa (0,5 quả)');
    });

    test(
      'returns null description when nothing is chosen and no unmatched',
      () {
        const suggestion = MealSuggestionView(
          name: 'Canh chua cá',
          missing: ['Dứa'],
          missingItems: [pineapple],
        );

        final draft = shoppingTaskFrom(
          suggestion,
          chosen: const [],
        );

        expect(draft.description, isNull);
        expect(draft.items, isEmpty);
      },
    );

    test(
      'truncates long unmatched descriptions to at most 1000 characters',
      () {
        final suggestion = MealSuggestionView(
          name: 'Lẩu thập cẩm',
          missing: [for (var i = 0; i < 80; i++) 'Nguyên liệu đặc biệt số $i'],
        );

        final draft = shoppingTaskFrom(
          suggestion,
          chosen: const [],
        );

        expect(draft.description, isNotNull);
        expect(
          draft.description!.length,
          lessThanOrEqualTo(maxTaskDescriptionLength),
        );
        expect(draft.description!.endsWith('…'), isTrue);
      },
    );

    test(
      'strips [PERSONAL] and [DONE] tags case-insensitively from title and description',
      () {
        const taggedItem = MissingItemView(
          foodItemId: 'food-tag',
          name: 'Hành [done]',
          quantity: 1,
          unitName: 'bó',
        );
        const suggestion = MealSuggestionView(
          name: 'Rau [PERSONAL]',
          missing: ['Hành [done]', 'Muối [DONE]', 'Tiêu [personal]'],
          missingItems: [taggedItem],
        );

        final draft = shoppingTaskFrom(
          suggestion,
          chosen: const [taggedItem],
        );

        expect(draft.title, 'Đi chợ: Rau');
        expect(draft.description, 'Cần mua: Hành (1 bó), Muối, Tiêu');
        expect(
          draft.title.toLowerCase(),
          isNot(anyOf(contains('[personal]'), contains('[done]'))),
        );
        expect(
          draft.description!.toLowerCase(),
          isNot(anyOf(contains('[personal]'), contains('[done]'))),
        );
      },
    );

    test(
      'does not duplicate long recipe ingredient names and omits them when unticked',
      () {
        const fullName =
            'Nước tương đậu nành lên men tự nhiên không chất bảo quản đóng chai lớn';
        final flattenedName = fullName.substring(0, 60);
        const longItem = MissingItemView(
          foodItemId: 'food-long',
          name: fullName,
          quantity: 1,
          unitId: 'unit-bottle',
          unitName: 'chai',
        );
        final suggestion = MealSuggestionView(
          recipeId: 'recipe-1',
          name: 'Thịt kho tàu',
          missing: [flattenedName],
          missingItems: const [longItem],
        );

        expect(unmatchedMissingNames(suggestion), isEmpty);

        final tickedDraft = shoppingTaskFrom(
          suggestion,
          chosen: const [longItem],
        );
        expect(tickedDraft.description, 'Cần mua: $fullName (1 chai)');

        final untickedDraft = shoppingTaskFrom(
          suggestion,
          chosen: const [],
        );
        expect(untickedDraft.description, isNull);
      },
    );

    test(
      'unmatchedMissingNames strips control tags before normalizing and deduplicating',
      () {
        const suggestion = MealSuggestionView(
          name: 'Canh rau',
          missing: ['[DONE]', ' [personal] ', 'Muối [DONE]', 'Muối'],
        );

        expect(unmatchedMissingNames(suggestion), ['Muối']);
        expect(
          unmatchedMissingNames(
            const MealSuggestionView(name: 'Món lạ', missing: ['[DONE]']),
          ),
          isEmpty,
        );
      },
    );

    test(
      'formatMissingItemLabel handles small decimals up to 3 places, rounding to 0, and non-finite quantities',
      () {
        MissingItemView salt(double qty) => MissingItemView(
          foodItemId: 'food-salt',
          name: 'Muối',
          quantity: qty,
          unitName: 'kg',
        );

        expect(formatMissingItemLabel(salt(0.002)), 'Muối (0,002 kg)');
        expect(formatMissingItemLabel(salt(1.250)), 'Muối (1,25 kg)');
        expect(formatMissingItemLabel(salt(0.0001)), 'Muối');
        expect(formatMissingItemLabel(salt(double.nan)), 'Muối');
        expect(formatMissingItemLabel(salt(double.infinity)), 'Muối');
      },
    );
  });

  group('MealSuggestionCard shopping button', () {
    testWidgets('shows button only when missing is non-empty', (tester) async {
      MealSuggestionView? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                MealSuggestionCard(
                  suggestion: const MealSuggestionView(
                    name: 'Trứng chiên',
                    have: ['Trứng'],
                  ),
                  onOpenRecipe: (_) {},
                  onAddToShopping: (s) => tapped = s,
                ),
                MealSuggestionCard(
                  suggestion: const MealSuggestionView(
                    name: 'Canh chua',
                    missing: ['Dứa'],
                  ),
                  onOpenRecipe: (_) {},
                  onAddToShopping: (s) => tapped = s,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Thêm vào đi chợ'), findsOneWidget);
      await tester.tap(find.text('Thêm vào đi chợ'));
      await tester.pump();
      expect(tapped?.name, 'Canh chua');
    });

    testWidgets(
      'hides button when sheet would have neither matched items nor unmatched names',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  MealSuggestionCard(
                    suggestion: const MealSuggestionView(
                      recipeId: 'recipe-1',
                      name: 'Phở bò',
                      missing: ['Thịt bò'],
                    ),
                    onOpenRecipe: (_) {},
                    onAddToShopping: (_) {},
                  ),
                  MealSuggestionCard(
                    suggestion: const MealSuggestionView(
                      name: 'Món lạ',
                      missing: ['  [DONE]  '],
                    ),
                    onOpenRecipe: (_) {},
                    onAddToShopping: (_) {},
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Thêm vào đi chợ'), findsNothing);
      },
    );
  });

  group('ShoppingTaskSheet', () {
    const pineapple = MissingItemView(
      foodItemId: 'food-1',
      name: 'Dứa',
      quantity: 0.5,
      unitId: 'unit-1',
      unitName: 'quả',
    );
    const scallion = MissingItemView(
      foodItemId: 'food-2',
      name: 'Hành lá',
    );
    const suggestion = MealSuggestionView(
      name: 'Canh chua cá',
      missing: ['Dứa', 'Hành lá'],
      missingItems: [pineapple, scallion],
    );

    Future<void> openSheet(
      WidgetTester tester, {
      required Future<void> Function(TaskDraft draft) onCreateTask,
      Future<List<TaskAssignee>> Function()? onLoadAssignees,
      MealSuggestionView item = suggestion,
    }) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => ShoppingTaskSheet(
                      suggestion: item,
                      onCreateTask: onCreateTask,
                      onLoadAssignees: onLoadAssignees,
                    ),
                  );
                },
                child: const Text('Mở'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mở'));
      await tester.pumpAndSettle();
    }

    testWidgets('tapping Hủy closes sheet without creating a task', (
      tester,
    ) async {
      final created = <TaskDraft>[];
      await openSheet(
        tester,
        onCreateTask: (draft) async => created.add(draft),
      );

      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();

      expect(created, isEmpty);
      expect(find.byType(ShoppingTaskSheet), findsNothing);
    });

    testWidgets('tapping Tạo công việc creates task with chosen items only', (
      tester,
    ) async {
      final created = <TaskDraft>[];
      const member = TaskAssignee(
        id: '1',
        name: 'Minh Châu',
        avatarText: 'MC',
      );
      await openSheet(
        tester,
        onCreateTask: (draft) async => created.add(draft),
        onLoadAssignees: () async => const [member],
      );

      await tester.tap(find.text('Hành lá'));
      await tester.pump();
      await tester.tap(find.text('Tạo công việc'));
      await tester.pumpAndSettle();

      expect(created, hasLength(1));
      expect(created.single.title, 'Đi chợ: Canh chua cá');
      expect(created.single.scope, TaskScope.family);
      expect(created.single.assignee, member);
      expect(created.single.items, hasLength(1));
      expect(created.single.items.single.foodItemId, 'food-1');
      expect(find.text('Đã thêm vào công việc'), findsOneWidget);
    });

    testWidgets(
      'disables Tạo công việc when nothing is chosen and no unmatched',
      (tester) async {
        await openSheet(
          tester,
          onCreateTask: (_) async {},
        );

        await tester.tap(find.text('Dứa (0,5 quả)'));
        await tester.pump();
        await tester.tap(find.text('Hành lá'));
        await tester.pump();

        final button = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Tạo công việc'),
        );
        expect(button.onPressed, isNull);
      },
    );

    testWidgets(
      'disables Tạo công việc and hides raw tag when missing only contains control tags',
      (tester) async {
        await openSheet(
          tester,
          item: const MealSuggestionView(
            name: 'Món lạ',
            missing: ['[DONE]'],
          ),
          onCreateTask: (_) async {},
        );

        expect(find.textContaining('[DONE]'), findsNothing);
        final button = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Tạo công việc'),
        );
        expect(button.onPressed, isNull);
      },
    );

    testWidgets(
      'disables assignee dropdown and due-date field while submitting',
      (tester) async {
        final completer = Completer<void>();
        const memberA = TaskAssignee(
          id: '1',
          name: 'Minh Châu',
          avatarText: 'MC',
        );
        const memberB = TaskAssignee(
          id: '2',
          name: 'Lan Chi',
          avatarText: 'LC',
        );
        await openSheet(
          tester,
          onCreateTask: (_) => completer.future,
          onLoadAssignees: () async => const [memberA, memberB],
        );

        await tester.tap(find.text('Tạo công việc'));
        await tester.pump();

        final dropdown = tester.widget<DropdownButton<TaskAssignee>>(
          find.byType(DropdownButton<TaskAssignee>),
        );
        expect(dropdown.onChanged, isNull);

        final dueDateField = tester.widget<TextFormField>(
          find.byType(TextFormField),
        );
        expect(dueDateField.enabled, isFalse);

        completer.complete();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'rejects title containing only control tags and disables submit',
      (tester) async {
        await openSheet(tester, onCreateTask: (_) async {});

        await tester.enterText(find.byType(TextField).first, '  [DONE]  ');
        await tester.pump();

        expect(find.text('Vui lòng nhập tên công việc'), findsOneWidget);
        final button = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Tạo công việc'),
        );
        expect(button.onPressed, isNull);
      },
    );

    testWidgets(
      'shows inline Vietnamese error inside sheet on creation error',
      (
        tester,
      ) async {
        await openSheet(
          tester,
          onCreateTask: (_) async => throw Exception('network'),
        );

        await tester.tap(find.text('Tạo công việc'));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(ShoppingTaskSheet),
            matching: find.text('Không thể tạo công việc. Bạn thử lại nhé.'),
          ),
          findsOneWidget,
        );
        expect(find.byType(SnackBar), findsNothing);
        expect(find.byType(ShoppingTaskSheet), findsOneWidget);
      },
    );

    testWidgets(
      'sheet close button and primary actions meet 48dp touch targets',
      (tester) async {
        await openSheet(tester, onCreateTask: (_) async {});

        final closeButton = find.byTooltip('Đóng');
        expect(closeButton, findsOneWidget);
        expect(tester.getSize(closeButton).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(closeButton).height, greaterThanOrEqualTo(48));

        final submitButton = find.widgetWithText(
          ElevatedButton,
          'Tạo công việc',
        );
        expect(tester.getSize(submitButton).height, greaterThanOrEqualTo(48));

        final cancelButton = find.widgetWithText(OutlinedButton, 'Hủy');
        expect(tester.getSize(cancelButton).height, greaterThanOrEqualTo(48));
      },
    );
  });
}
