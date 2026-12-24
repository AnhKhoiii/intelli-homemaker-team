import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/assistant_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/serverpod_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_failure.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/assistant_chat_screen.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/add_to_meal_plan_sheet.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/family_task_sheet.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_type.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_assignee.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_draft.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_item.dart';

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
      DateTime date,
      MealType? mealType,
      String? recipeId,
      String? dishName,
      bool isUnsavedMeal,
    })
  >
  updatedMealPlans = [];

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
  Future<void> updateMealPlanEntry({
    required String familyGroupId,
    required String entryId,
    required DateTime date,
    MealType? mealType,
    String? recipeId,
    String? dishName,
    bool isUnsavedMeal = false,
  }) async {
    updatedMealPlans.add((
      familyGroupId: familyGroupId,
      entryId: entryId,
      date: date,
      mealType: mealType,
      recipeId: recipeId,
      dishName: dishName,
      isUnsavedMeal: isUnsavedMeal,
    ));
    await super.updateMealPlanEntry(
      familyGroupId: familyGroupId,
      entryId: entryId,
      date: date,
      mealType: mealType,
      recipeId: recipeId,
      dishName: dishName,
      isUnsavedMeal: isUnsavedMeal,
    );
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
      home: AssistantChatScreen(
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
  group('ServerpodAssistantRepository action mapper', () {
    test('maps all 7 CRUD action types and new metadata fields', () {
      final tomorrow = _tomorrow();
      final iso = _isoDate(tomorrow);
      final targetUuid = protocol.UuidValue.fromString(
        '018e0000-0000-7000-8000-000000000010',
      );
      final recipeUuid = protocol.UuidValue.fromString(
        '018e0000-0000-7000-8000-000000000020',
      );

      final unsavedSnack = ServerpodAssistantRepository.mapActionView(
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

      final updateMeal = ServerpodAssistantRepository.mapActionView(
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

      final deleteMeal = ServerpodAssistantRepository.mapActionView(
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

      final createTask = ServerpodAssistantRepository.mapActionView(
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

      final updateTask = ServerpodAssistantRepository.mapActionView(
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

      final deleteTask = ServerpodAssistantRepository.mapActionView(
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

      final ignoredRecipe = ServerpodAssistantRepository.mapActionView(
        protocol.AssistantAction(
          type: protocol.AssistantActionType.createRecipe,
          meal: _protocolMeal('Canh bí'),
          date: '',
        ),
      );
      expect(ignoredRecipe, isNull);
    });
  });

  group('AddToMealPlan unsaved & snack', () {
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

  group('updateMealPlan', () {
    testWidgets('shows targetLabel, Xác nhận sửa button, and calls update', (
      tester,
    ) async {
      final tomorrow = _tomorrow();
      final repo = _CrudMockRepository(
        actionsBuilder: () => [
          AssistantActionView(
            kind: AssistantActionKind.updateMealPlan,
            meal: const MealSuggestionView(recipeId: 'r2', name: 'Phở gà'),
            date: tomorrow,
            mealType: MealType.dinner,
            targetId: 'entry-1',
            targetLabel: 'Hôm nay - bữa trưa: Cơm tấm',
          ),
        ],
      )..familyId = 'family-a';

      var mealPlanChanged = 0;
      await _openChatAndAsk(
        tester,
        repo,
        onMealPlanChanged: () => mealPlanChanged++,
      );

      expect(
        find.textContaining('Hôm nay - bữa trưa: Cơm tấm'),
        findsOneWidget,
      );
      expect(find.text('Xác nhận sửa'), findsOneWidget);

      await tester.tap(find.text('Xác nhận sửa'));
      await tester.pumpAndSettle();

      expect(repo.updatedMealPlans, hasLength(1));
      expect(repo.updatedMealPlans.single.entryId, 'entry-1');
      expect(repo.updatedMealPlans.single.mealType, MealType.dinner);
      expect(repo.updatedMealPlans.single.recipeId, 'r2');
      expect(mealPlanChanged, 1);
      expect(find.text('Đã xong'), findsOneWidget);
    });
  });

  group('createFamilyTask & FamilyTaskSheet', () {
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

  group('updateTask', () {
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

  group('Review Focus #5: delete confirmation dialogs & family guard', () {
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

    test(
      'refuses executing all CRUD actions when activeFamilyId changed',
      () async {
        final repo = _CrudMockRepository()..familyId = 'family-a';
        final controller = AssistantController(repository: repo);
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

        final resAdd = await controller.confirmMealPlanAction(addUnsaved);
        final resUpdateMeal = await controller.confirmMealPlanAction(
          updateMeal,
        );
        final resDeleteMeal = await controller.confirmMealPlanAction(
          deleteMeal,
        );

        var updateTaskCalled = false;
        final resUpdateTask = await controller.confirmUpdateTaskAction(
          updateTask,
          (_) async => updateTaskCalled = true,
        );

        var deleteTaskCalled = false;
        final resDeleteTask = await controller.confirmDeleteTaskAction(
          deleteTask,
          (_) async => deleteTaskCalled = true,
        );

        expect(resAdd.done, isFalse);
        expect(resAdd.message, AssistantFailure.familyChangedMessage);
        expect(resUpdateMeal.done, isFalse);
        expect(resUpdateMeal.message, AssistantFailure.familyChangedMessage);
        expect(resDeleteMeal.done, isFalse);
        expect(resDeleteMeal.message, AssistantFailure.familyChangedMessage);
        expect(resUpdateTask.done, isFalse);
        expect(resUpdateTask.message, AssistantFailure.familyChangedMessage);
        expect(resDeleteTask.done, isFalse);
        expect(resDeleteTask.message, AssistantFailure.familyChangedMessage);

        expect(repo.addedMeals, isEmpty);
        expect(repo.updatedMealPlans, isEmpty);
        expect(repo.deletedMealPlans, isEmpty);
        expect(updateTaskCalled, isFalse);
        expect(deleteTaskCalled, isFalse);
      },
    );
  });
}
