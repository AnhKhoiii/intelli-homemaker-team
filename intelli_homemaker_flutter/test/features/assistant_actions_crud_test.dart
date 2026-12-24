import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/assistant_repositories.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/serverpod/assistant_action_mapper.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_failure.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/actions/action_proposal_registry.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/add_to_meal_plan_sheet.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/action_proposal_card.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/family_task_sheet.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_type.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_assignee.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_draft.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_item.dart';
import '../support/assistant_controllers.dart';
import '../support/assistant_chat_harness.dart';

protocol.MealSuggestion _protocolMeal(
  String name, {
  protocol.UuidValue? recipeId,
}) => protocol.MealSuggestion(
  recipeId: recipeId,
  name: name,
  reason: '',
  useSoon: const [],
  have: const [],
  missing: const [],
  missingItems: const [],
);

DateTime _tomorrow() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + 1);
}

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

class _CrudMockRepository extends MockAssistantRepository {
  _CrudMockRepository({this.actionsBuilder}) : super(consented: true);

  final List<AssistantActionView> Function()? actionsBuilder;

  final List<
    ({
      String familyGroupId,
      String? recipeId,
      String recipeName,
      DateTime date,
      MealType mealType,
    })
  >
  addedMeals = [];

  final List<
    ({
      String familyGroupId,
      String entryId,
      MealDish? dish,
      MealDish? newDish,
      DateTime? date,
      MealType? mealType,
    })
  >
  changedMeals = [];

  final List<({String entryId, MealDish dish})> removedDishes = [];

  /// Giá trị `merged` mà `changeMeal` trả về.
  bool mergeOnChange = false;

  /// Khác `null` thì `changeMeal` chờ tới khi nó hoàn tất.
  Completer<void>? changeGate;

  final List<({String familyGroupId, String entryId})> deletedMealPlans = [];

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) async {
    return AssistantAnswer(
      text: 'Mình đã chuẩn bị các đề xuất thao tác, bạn xác nhận nhé.',
      conversationId: conversationId ?? 'conv-crud',
      actions: actionsBuilder?.call() ?? const [],
    );
  }

  @override
  Future<MealPlanAddResult> addRecipeToMealPlan({
    required String familyGroupId,
    String? recipeId,
    required String recipeName,
    required DateTime date,
    required MealType mealType,
  }) async {
    addedMeals.add((
      familyGroupId: familyGroupId,
      recipeId: recipeId,
      recipeName: recipeName,
      date: date,
      mealType: mealType,
    ));
    return super.addRecipeToMealPlan(
      familyGroupId: familyGroupId,
      recipeId: recipeId,
      recipeName: recipeName,
      date: date,
      mealType: mealType,
    );
  }

  @override
  Future<bool> changeMeal({
    required String familyGroupId,
    required String entryId,
    MealDish? dish,
    MealDish? newDish,
    DateTime? date,
    MealType? mealType,
  }) async {
    changedMeals.add((
      familyGroupId: familyGroupId,
      entryId: entryId,
      dish: dish,
      newDish: newDish,
      date: date,
      mealType: mealType,
    ));
    await changeGate?.future;
    return mergeOnChange;
  }

  @override
  Future<void> removeDish({
    required String familyGroupId,
    required String entryId,
    required MealDish dish,
  }) async {
    removedDishes.add((entryId: entryId, dish: dish));
  }

  @override
  Future<void> deleteMealPlanEntry({
    required String familyGroupId,
    required String entryId,
  }) async {
    deletedMealPlans.add((familyGroupId: familyGroupId, entryId: entryId));
    await super.deleteMealPlanEntry(
      familyGroupId: familyGroupId,
      entryId: entryId,
    );
  }
}

Future<void> _openChatAndAsk(
  WidgetTester tester,
  _CrudMockRepository repository, {
  VoidCallback? onMealPlanChanged,
  Future<void> Function(TaskDraft draft)? onCreateTask,
  Future<void> Function({
    required String taskId,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  })?
  onUpdateTask,
  Future<void> Function(String taskId)? onDeleteTask,
  Future<List<TaskAssignee>> Function()? onLoadAssignees,
}) async {
  tester.view.physicalSize = const Size(900, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: buildAssistantChat(
        repository: repository,
        onGoToFamily: () {},
        familyName: 'Gia đình A',
        onMealPlanChanged: onMealPlanChanged,
        onCreateTask: onCreateTask,
        onUpdateTask: onUpdateTask,
        onDeleteTask: onDeleteTask,
        onLoadAssignees: onLoadAssignees,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'Thực hiện giúp mình');
  await tester.pump();
  await tester.tap(find.byTooltip('Gửi'));
  await tester.pumpAndSettle();
}

void main() {
  group('AC-2: ánh xạ hành động thuần, không cần client', () {
    test(
      'AC-7, AC-8: sửa hoặc xóa việc không kèm ngày vẫn có thẻ, ngày null',
      () {
        final targetUuid = protocol.UuidValue.fromString(
          '018e0000-0000-7000-8000-000000000010',
        );
        for (final type in [
          protocol.AssistantActionType.updateTask,
          protocol.AssistantActionType.deleteTask,
        ]) {
          final view = assistantActionView(
            protocol.AssistantAction(
              type: type,
              meal: _protocolMeal('Đổ rác'),
              date: '',
              targetId: targetUuid,
              targetLabel: 'Đổ rác',
              title: type == protocol.AssistantActionType.updateTask
                  ? 'Đổ rác tối'
                  : null,
            ),
          );

          expect(view, isNotNull, reason: type.name);
          expect(view!.date, isNull, reason: type.name);
        }
      },
    );

    test('ánh xạ các loại hành động và trường metadata', () {
      final tomorrow = _tomorrow();
      final iso = _isoDate(tomorrow);
      final targetUuid = protocol.UuidValue.fromString(
        '018e0000-0000-7000-8000-000000000010',
      );
      final recipeUuid = protocol.UuidValue.fromString(
        '018e0000-0000-7000-8000-000000000020',
      );

      final unsavedSnack = assistantActionView(
        protocol.AssistantAction(
          type: protocol.AssistantActionType.addToMealPlan,
          meal: _protocolMeal('Sữa chua dầm'),
          date: iso,
          mealType: 'snack',
          isUnsavedMeal: true,
        ),
      );
      expect(unsavedSnack, isNotNull);
      expect(unsavedSnack!.kind, AssistantActionKind.addToMealPlan);
      expect(unsavedSnack.mealType, MealType.snack);
      expect(unsavedSnack.isUnsavedMeal, isTrue);
      expect(unsavedSnack.meal.recipeId, isNull);

      final updateMeal = assistantActionView(
        protocol.AssistantAction(
          type: protocol.AssistantActionType.updateMealPlan,
          meal: _protocolMeal('Phở bò', recipeId: recipeUuid),
          date: iso,
          mealType: 'dinner',
          targetId: targetUuid,
          targetLabel: '09/12 - bữa trưa: Bún chả',
          isUnsavedMeal: false,
        ),
      );
      expect(updateMeal!.kind, AssistantActionKind.updateMealPlan);
      expect(updateMeal.targetId, targetUuid.uuid);
      expect(updateMeal.targetLabel, '09/12 - bữa trưa: Bún chả');
      expect(updateMeal.mealType, MealType.dinner);

      // Chuyển một món: không có ngày vẫn hợp lệ, món đi theo đề xuất.
      final moveDish = assistantActionView(
        protocol.AssistantAction(
          type: protocol.AssistantActionType.updateMealPlan,
          meal: _protocolMeal('Canh chua'),
          date: '',
          mealType: 'lunch',
          targetId: targetUuid,
          targetLabel: '09/12 - bữa tối: Canh chua, Cá kho',
          targetDish: protocol.MealDishRef(name: 'Canh chua'),
          newDish: protocol.MealDishRef(name: 'Lẩu', recipeId: recipeUuid),
          keptDishes: ['Cá kho'],
        ),
      );
      expect(moveDish!.date, isNull);
      expect(moveDish.targetDish?.name, 'Canh chua');
      expect(moveDish.newDish?.recipeId, recipeUuid.uuid);
      expect(moveDish.keptDishes, ['Cá kho']);

      final deleteMeal = assistantActionView(
        protocol.AssistantAction(
          type: protocol.AssistantActionType.deleteMealPlan,
          meal: _protocolMeal('Bún chả'),
          date: '',
          targetId: targetUuid,
          targetLabel: '09/12 - bữa trưa: Bún chả',
        ),
      );
      expect(deleteMeal!.kind, AssistantActionKind.deleteMealPlan);
      expect(deleteMeal.date, isNull);
      expect(deleteMeal.targetId, targetUuid.uuid);

      final createTask = assistantActionView(
        protocol.AssistantAction(
          type: protocol.AssistantActionType.createFamilyTask,
          meal: _protocolMeal('Lau bếp'),
          date: '',
          title: 'Lau bếp',
          description: 'Lau mặt bếp và bồn rửa',
        ),
      );
      expect(createTask!.kind, AssistantActionKind.createFamilyTask);
      expect(createTask.title, 'Lau bếp');
      expect(createTask.description, 'Lau mặt bếp và bồn rửa');
      expect(createTask.date, isNull);

      final updateTask = assistantActionView(
        protocol.AssistantAction(
          type: protocol.AssistantActionType.updateTask,
          meal: _protocolMeal('Đổ rác'),
          date: iso,
          targetId: targetUuid,
          targetLabel: 'Đổ rác',
          isCompleted: true,
        ),
      );
      expect(updateTask!.kind, AssistantActionKind.updateTask);
      expect(updateTask.isCompleted, isTrue);
      expect(updateTask.date, tomorrow);

      final deleteTask = assistantActionView(
        protocol.AssistantAction(
          type: protocol.AssistantActionType.deleteTask,
          meal: _protocolMeal('Đổ rác'),
          date: '',
          targetId: targetUuid,
          targetLabel: 'Đổ rác',
        ),
      );
      expect(deleteTask!.kind, AssistantActionKind.deleteTask);
      expect(deleteTask.targetId, targetUuid.uuid);

      final ignoredRecipe = assistantActionView(
        protocol.AssistantAction(
          type: protocol.AssistantActionType.createRecipe,
          meal: _protocolMeal('Canh bí'),
          date: '',
        ),
      );
      expect(ignoredRecipe, isNull);
    });

    test('từ chối ngày không hợp lệ thay vì chuẩn hóa sang ngày khác', () {
      for (final date in ['2030-02-30', '2030-13-01', 'không phải ngày']) {
        expect(
          assistantActionView(
            protocol.AssistantAction(
              type: protocol.AssistantActionType.addToMealPlan,
              meal: _protocolMeal('Canh chua'),
              date: date,
            ),
          ),
          isNull,
          reason: date,
        );
      }
    });
  });

  group('AC-5: AddToMealPlan món tự do và bữa phụ', () {
    testWidgets(
      'addToMealPlan with isUnsavedMeal=true shows Món tự do, snack shows Bữa phụ, and confirm saves',
      (tester) async {
        final tomorrow = _tomorrow();
        final repo = _CrudMockRepository(
          actionsBuilder: () => [
            AssistantActionView(
              kind: AssistantActionKind.addToMealPlan,
              meal: const MealSuggestionView(name: 'Sữa chua trái cây'),
              date: tomorrow,
              mealType: MealType.snack,
              isUnsavedMeal: true,
            ),
          ],
        )..familyId = 'family-a';

        var mealPlanChanged = 0;
        await _openChatAndAsk(
          tester,
          repo,
          onMealPlanChanged: () => mealPlanChanged++,
        );

        expect(find.text('Món tự do'), findsOneWidget);
        expect(find.text('Bữa phụ'), findsOneWidget);

        await tester.tap(find.text('Xác nhận'));
        await tester.pumpAndSettle();

        expect(repo.addedMeals, hasLength(1));
        expect(repo.addedMeals.single.recipeId, isNull);
        expect(repo.addedMeals.single.recipeName, 'Sữa chua trái cây');
        expect(repo.addedMeals.single.mealType, MealType.snack);
        expect(mealPlanChanged, 1);
        expect(find.text('Đã xong'), findsOneWidget);
      },
    );

    testWidgets(
      'AddToMealPlanSheet displays Món tự do badge and selects Bữa phụ',
      (tester) async {
        MealPlanSlot? picked;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () async {
                    picked = await showAddToMealPlanSheet(
                      context,
                      dishName: 'Bánh flan tự làm',
                      now: DateTime(2026, 12, 9, 12),
                      isUnsavedMeal: true,
                    );
                  },
                  child: const Text('Mở sheet'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Mở sheet'));
        await tester.pumpAndSettle();

        expect(find.text('Món tự do'), findsOneWidget);
        expect(find.text('Bữa phụ'), findsOneWidget);

        await tester.tap(find.text('Bữa phụ'));
        await tester.pump();
        await tester.tap(
          find.widgetWithText(FilledButton, 'Thêm vào lịch ăn'),
        );
        await tester.pumpAndSettle();

        expect(picked, isNotNull);
        expect(picked!.mealType, MealType.snack);
      },
    );
  });

  group('AC-5: updateMealPlan', () {
    testWidgets('chuyển một món: thẻ nói rõ món, nơi đến và món giữ nguyên', (
      tester,
    ) async {
      final tomorrow = _tomorrow();
      final repo = _CrudMockRepository(
        actionsBuilder: () => [
          AssistantActionView(
            kind: AssistantActionKind.updateMealPlan,
            meal: const MealSuggestionView(name: 'Canh chua'),
            date: tomorrow,
            mealType: MealType.dinner,
            targetId: 'entry-1',
            targetLabel: 'Hôm nay - bữa trưa: Canh chua, Cá kho',
            targetDish: const MealDish(recipeId: 'r2', name: 'Canh chua'),
            keptDishes: const ['Cá kho'],
          ),
        ],
      )..familyId = 'family-a';

      var mealPlanChanged = 0;
      await _openChatAndAsk(
        tester,
        repo,
        onMealPlanChanged: () => mealPlanChanged++,
      );

      expect(find.text('Chuyển "Canh chua"'), findsOneWidget);
      expect(
        find.text('Sang: Bữa tối, ngày mai. Giữ nguyên: Cá kho'),
        findsOneWidget,
      );
      expect(find.text('Xác nhận sửa'), findsOneWidget);

      await tester.tap(find.text('Xác nhận sửa'));
      await tester.pumpAndSettle();

      final sent = repo.changedMeals.single;
      expect(sent.entryId, 'entry-1');
      expect(sent.mealType, MealType.dinner);
      expect(sent.dish?.name, 'Canh chua');
      expect(sent.newDish, isNull);
      expect(mealPlanChanged, 1);
      expect(find.text('Đã xong'), findsOneWidget);
    });

    testWidgets('đổi món: tiêu đề Đổi "X" thành "Y", không có ngày thì không '
        'có dòng Sang', (tester) async {
      final repo = _CrudMockRepository(
        actionsBuilder: () => [
          AssistantActionView(
            kind: AssistantActionKind.updateMealPlan,
            meal: const MealSuggestionView(name: 'Phở gà'),
            targetId: 'entry-1',
            targetDish: const MealDish(name: 'Phở bò'),
            newDish: const MealDish(recipeId: 'r2', name: 'Phở gà'),
          ),
        ],
      )..familyId = 'family-a';

      await _openChatAndAsk(tester, repo);

      expect(find.text('Đổi "Phở bò" thành "Phở gà"'), findsOneWidget);
      expect(find.textContaining('Sang:'), findsNothing);
      await tester.tap(find.text('Xác nhận sửa'));
      await tester.pumpAndSettle();

      final sent = repo.changedMeals.single;
      expect(sent.date, isNull);
      expect(sent.newDish?.recipeId, 'r2');
    });

    testWidgets('AC-17: đóng chat khi đang ghi thì lịch ăn vẫn được tải lại', (
      tester,
    ) async {
      final gate = Completer<void>();
      final repo = _CrudMockRepository(
        actionsBuilder: () => [
          AssistantActionView(
            kind: AssistantActionKind.updateMealPlan,
            meal: const MealSuggestionView(name: 'Canh chua'),
            date: _tomorrow(),
            targetId: 'entry-1',
            targetDish: const MealDish(name: 'Canh chua'),
          ),
        ],
      )..familyId = 'family-a';
      repo.changeGate = gate;
      var changed = 0;
      await _openChatAndAsk(
        tester,
        repo,
        onMealPlanChanged: () => changed++,
      );

      await tester.tap(find.text('Xác nhận sửa'));
      await tester.pump();
      Navigator.of(tester.element(find.byType(ActionProposalCard))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(ActionProposalCard), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();

      expect(changed, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('gộp với món có sẵn thì báo câu gộp', (tester) async {
      final repo = _CrudMockRepository(
        actionsBuilder: () => [
          AssistantActionView(
            kind: AssistantActionKind.updateMealPlan,
            meal: const MealSuggestionView(name: 'Canh chua'),
            date: _tomorrow(),
            targetId: 'entry-1',
            targetDish: const MealDish(name: 'Canh chua'),
          ),
        ],
      )..familyId = 'family-a';
      repo.mergeOnChange = true;

      await _openChatAndAsk(tester, repo);
      await tester.tap(find.text('Xác nhận sửa'));
      await tester.pumpAndSettle();

      expect(find.text('Đã chuyển và gộp với món có sẵn.'), findsWidgets);
    });

    testWidgets('bỏ một món: thẻ đỏ, hỏi lại, rồi gọi removeDish', (
      tester,
    ) async {
      var changed = 0;
      final repo = _CrudMockRepository(
        actionsBuilder: () => [
          AssistantActionView(
            kind: AssistantActionKind.deleteMealPlan,
            meal: const MealSuggestionView(name: 'Cá kho'),
            targetId: 'entry-1',
            targetLabel: 'bữa tối',
            targetDish: const MealDish(name: 'Cá kho'),
            keptDishes: const ['Canh chua'],
          ),
        ],
      )..familyId = 'family-a';

      await _openChatAndAsk(
        tester,
        repo,
        onMealPlanChanged: () => changed++,
      );

      expect(find.text('Bỏ "Cá kho" khỏi bữa tối'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Bỏ món'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ món khỏi lịch ăn?'), findsOneWidget);
      expect(repo.removedDishes, isEmpty);

      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();

      expect(repo.removedDishes.single.dish.name, 'Cá kho');
      expect(repo.deletedMealPlans, isEmpty);
      expect(changed, 1);
    });
  });

  group('AC-5: createFamilyTask và FamilyTaskSheet', () {
    testWidgets(
      'createFamilyTask opens FamilyTaskSheet prefilled, lets user pick assignee and saves',
      (tester) async {
        final tomorrow = _tomorrow();
        final repo = _CrudMockRepository(
          actionsBuilder: () => [
            AssistantActionView(
              kind: AssistantActionKind.createFamilyTask,
              meal: const MealSuggestionView(name: 'Dọn tủ lạnh'),
              date: tomorrow,
              title: 'Dọn tủ lạnh [DONE]',
              description: 'Bỏ đồ hỏng [PERSONAL]',
            ),
          ],
        )..familyId = 'family-a';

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
        final createdDrafts = <TaskDraft>[];

        await _openChatAndAsk(
          tester,
          repo,
          onCreateTask: (draft) async => createdDrafts.add(draft),
          onLoadAssignees: () async => const [memberA, memberB],
        );

        await tester.tap(find.text('Tạo công việc'));
        await tester.pumpAndSettle();

        expect(find.byType(FamilyTaskSheet), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(FamilyTaskSheet),
            matching: find.text('Dọn tủ lạnh'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(FamilyTaskSheet),
            matching: find.text('Bỏ đồ hỏng'),
          ),
          findsOneWidget,
        );
        expect(find.textContaining('[DONE]'), findsNothing);
        expect(find.textContaining('[PERSONAL]'), findsNothing);

        // Đổi người thực hiện sang Lan Chi.
        await tester.tap(find.byType(DropdownButtonFormField<TaskAssignee>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lan Chi').last);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Lưu công việc'));
        await tester.pumpAndSettle();

        expect(createdDrafts, hasLength(1));
        expect(createdDrafts.single.title, 'Dọn tủ lạnh');
        expect(createdDrafts.single.description, 'Bỏ đồ hỏng');
        expect(createdDrafts.single.scope, TaskScope.family);
        expect(createdDrafts.single.assignee, memberB);
        expect(createdDrafts.single.dueDate, tomorrow);
        expect(find.text('Đã xong'), findsOneWidget);
      },
    );
  });

  group('AC-5: updateTask', () {
    testWidgets(
      'shows completion summary and calls update handler on confirm',
      (tester) async {
        final repo = _CrudMockRepository(
          actionsBuilder: () => [
            AssistantActionView(
              kind: AssistantActionKind.updateTask,
              meal: const MealSuggestionView(name: 'Rửa bát'),
              targetId: 'task-9',
              targetLabel: 'Rửa bát',
              isCompleted: true,
            ),
          ],
        )..familyId = 'family-a';

        final updates =
            <
              ({
                String taskId,
                String? title,
                String? description,
                DateTime? dueDate,
                bool? isCompleted,
              })
            >[];

        await _openChatAndAsk(
          tester,
          repo,
          onUpdateTask:
              ({
                required taskId,
                title,
                description,
                dueDate,
                isCompleted,
              }) async {
                updates.add((
                  taskId: taskId,
                  title: title,
                  description: description,
                  dueDate: dueDate,
                  isCompleted: isCompleted,
                ));
              },
        );

        expect(find.textContaining('Rửa bát'), findsWidgets);
        expect(find.text('Đánh dấu hoàn thành'), findsOneWidget);

        await tester.tap(find.text('Xác nhận'));
        await tester.pumpAndSettle();

        expect(updates, hasLength(1));
        expect(updates.single.taskId, 'task-9');
        expect(updates.single.isCompleted, isTrue);
        expect(find.text('Đã xong'), findsOneWidget);
      },
    );

    testWidgets(
      'shows reopen summary when isCompleted is false and meets 48dp targets',
      (tester) async {
        final repo = _CrudMockRepository(
          actionsBuilder: () => [
            AssistantActionView(
              kind: AssistantActionKind.updateTask,
              meal: const MealSuggestionView(name: 'Lau nhà'),
              targetId: 'task-10',
              targetLabel: 'Lau nhà',
              isCompleted: false,
            ),
          ],
        )..familyId = 'family-a';

        await _openChatAndAsk(
          tester,
          repo,
          onUpdateTask:
              ({
                required taskId,
                title,
                description,
                dueDate,
                isCompleted,
              }) async {},
        );

        expect(find.text('Mở lại công việc'), findsOneWidget);
        final confirmBtn = find.widgetWithText(FilledButton, 'Xác nhận');
        expect(tester.getSize(confirmBtn).height, greaterThanOrEqualTo(48));
      },
    );
  });

  group('AC-5: xác nhận xóa và kiểm tra gia đình', () {
    testWidgets(
      'deleteMealPlan shows red button, opens AlertDialog; Hủy does not delete, Xóa deletes',
      (tester) async {
        final repo = _CrudMockRepository(
          actionsBuilder: () => [
            AssistantActionView(
              kind: AssistantActionKind.deleteMealPlan,
              meal: const MealSuggestionView(name: 'Bún bò'),
              targetId: 'entry-del-1',
              targetLabel: '10/12 - bữa tối: Bún bò',
            ),
          ],
        )..familyId = 'family-a';

        var mealPlanChanged = 0;
        await _openChatAndAsk(
          tester,
          repo,
          onMealPlanChanged: () => mealPlanChanged++,
        );

        final deleteBtn = find.widgetWithText(FilledButton, 'Xóa lịch ăn');
        expect(deleteBtn, findsOneWidget);
        final buttonStyle = tester.widget<FilledButton>(deleteBtn).style;
        expect(
          buttonStyle?.backgroundColor?.resolve({}),
          AppColors.danger,
        );
        expect(tester.getSize(deleteBtn).height, greaterThanOrEqualTo(48));

        // Bấm nút đỏ mở AlertDialog -> bấm Hủy không xóa.
        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);

        await tester.tap(find.text('Hủy'));
        await tester.pumpAndSettle();
        expect(repo.deletedMealPlans, isEmpty);
        expect(mealPlanChanged, 0);

        // Bấm lại -> bấm Xóa mới gọi xóa.
        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Xóa'));
        await tester.pumpAndSettle();

        expect(repo.deletedMealPlans, hasLength(1));
        expect(repo.deletedMealPlans.single.entryId, 'entry-del-1');
        expect(mealPlanChanged, 1);
        expect(find.text('Đã xong'), findsOneWidget);
      },
    );

    testWidgets(
      'deleteTask shows red button, opens AlertDialog; Hủy does not delete, Xóa deletes',
      (tester) async {
        final repo = _CrudMockRepository(
          actionsBuilder: () => [
            AssistantActionView(
              kind: AssistantActionKind.deleteTask,
              meal: const MealSuggestionView(name: 'Quét sân'),
              targetId: 'task-del-1',
              targetLabel: 'Quét sân',
            ),
          ],
        )..familyId = 'family-a';

        final deletedTaskIds = <String>[];
        await _openChatAndAsk(
          tester,
          repo,
          onDeleteTask: (id) async => deletedTaskIds.add(id),
        );

        final deleteBtn = find.widgetWithText(FilledButton, 'Xóa công việc');
        expect(deleteBtn, findsOneWidget);
        final buttonStyle = tester.widget<FilledButton>(deleteBtn).style;
        expect(
          buttonStyle?.backgroundColor?.resolve({}),
          AppColors.danger,
        );
        expect(tester.getSize(deleteBtn).height, greaterThanOrEqualTo(48));

        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);

        await tester.tap(find.text('Hủy'));
        await tester.pumpAndSettle();
        expect(deletedTaskIds, isEmpty);

        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Xóa'));
        await tester.pumpAndSettle();

        expect(deletedTaskIds, ['task-del-1']);
        expect(find.text('Đã xong'), findsOneWidget);
      },
    );

    testWidgets(
      'refuses executing all CRUD actions when activeFamilyId changed',
      (tester) async {
        final repo = _CrudMockRepository()..familyId = 'family-a';
        final tasks = FakeAssistantTaskActions();
        final registry = ActionProposalRegistry.standard(
          actions: actionControllerFor(repo, assistantControllerFor(repo)),
          mealPlans: repo,
          tasks: tasks,
          recipes: FakeAssistantRecipeActions(),
          onMealPlanChanged: () {},
        );
        final context = await pumpChatContext(tester);
        final tomorrow = _tomorrow();

        // Đổi gia đình đang chọn trong app.
        repo.familyId = 'family-b';

        final addUnsaved = AssistantActionView(
          kind: AssistantActionKind.addToMealPlan,
          meal: const MealSuggestionView(name: 'Chè bưởi'),
          date: tomorrow,
          mealType: MealType.snack,
          isUnsavedMeal: true,
        );
        final updateMeal = AssistantActionView(
          kind: AssistantActionKind.updateMealPlan,
          meal: const MealSuggestionView(recipeId: 'r1', name: 'Phở'),
          date: tomorrow,
          mealType: MealType.dinner,
          targetId: 'entry-1',
          targetLabel: 'Hôm nay - bữa trưa',
        );
        final deleteMeal = AssistantActionView(
          kind: AssistantActionKind.deleteMealPlan,
          meal: const MealSuggestionView(name: 'Phở'),
          targetId: 'entry-1',
          targetLabel: 'Hôm nay - bữa trưa',
        );
        final updateTask = AssistantActionView(
          kind: AssistantActionKind.updateTask,
          meal: const MealSuggestionView(name: 'Lau nhà'),
          targetId: 'task-1',
          targetLabel: 'Lau nhà',
          isCompleted: true,
        );
        final deleteTask = AssistantActionView(
          kind: AssistantActionKind.deleteTask,
          meal: const MealSuggestionView(name: 'Lau nhà'),
          targetId: 'task-1',
          targetLabel: 'Lau nhà',
        );

        final all = [
          addUnsaved,
          updateMeal,
          deleteMeal,
          updateTask,
          deleteTask,
        ];
        for (final action in all) {
          // ignore: use_build_context_synchronously
          await registry.handlerFor(action.kind)!.confirm(context, action);
        }

        for (final action in all) {
          expect(action.status, ActionStatus.failed, reason: '${action.kind}');
          expect(action.note, AssistantFailure.familyChangedMessage);
        }

        expect(repo.addedMeals, isEmpty);
        expect(repo.changedMeals, isEmpty);
        expect(repo.deletedMealPlans, isEmpty);
        expect(tasks.updated, isEmpty);
        expect(tasks.deleted, isEmpty);
      },
    );
  });
}
