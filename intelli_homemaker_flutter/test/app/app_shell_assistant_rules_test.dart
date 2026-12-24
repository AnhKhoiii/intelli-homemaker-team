import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_shell.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_failure.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/family/data/mock_family_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/home/data/mock_home_repository.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/data/mock_meal_plan_repository.dart';
import 'package:intelli_homemaker_flutter/features/recipes/data/mock_meal_recipe_repository.dart';
import 'package:intelli_homemaker_flutter/features/recipes/domain/recipe.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_item.dart';

/// Luật tìm và sửa công việc, công thức khi xác nhận từ chat (spec 0008,
/// AC-7). Chạy qua `AppShell` thật với repository giả, viết trên code cũ.
class _Assistant extends MockAssistantRepository {
  _Assistant(this.actions) : super(consented: true);

  final List<AssistantActionView> actions;

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) async => AssistantAnswer(
    text: 'Bạn xác nhận nhé.',
    conversationId: conversationId ?? 'conv-1',
    actions: actions,
  );
}

const _oldRecipe = Recipe(
  id: 'recipe-1',
  name: 'Canh chua',
  mealType: 'Bữa tối',
  prepTimeMinutes: 30,
  servings: 4,
  authorName: 'Minh Châu',
  ingredients: ['Cá lóc', 'Cà chua'],
  instructions: ['Sơ chế', 'Nấu'],
);

final _familyTask = TaskItem(
  id: 'f1',
  title: 'Dọn bếp',
  scope: TaskScope.family,
  isDone: false,
  description: 'Mô tả cũ',
  dueDate: DateTime(2030, 1, 5),
);

final _personalTask = TaskItem(
  id: 'p1',
  title: 'Mua sữa',
  scope: TaskScope.personal,
  isDone: false,
  description: 'Mô tả cá nhân',
);

AssistantActionView _task({
  required String targetId,
  String? title,
  String? description,
  bool? isCompleted,
}) => AssistantActionView(
  kind: AssistantActionKind.updateTask,
  meal: const MealSuggestionView(name: 'x'),
  targetId: targetId,
  targetLabel: 'x',
  title: title,
  description: description,
  isCompleted: isCompleted,
);

Future<void> _openChatAndConfirm(
  WidgetTester tester, {
  required List<AssistantActionView> actions,
  required MockTaskRepository tasks,
  required MockMealRecipeRepository recipes,
  required String confirmLabel,
}) async {
  tester.view.physicalSize = const Size(900, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final fridge = MockFridgeRepository();
  final mealPlan = MockMealPlanRepository();
  final settings = MockSettingsRepository();
  final launcher = ValueNotifier<VoidCallback?>(null);
  addTearDown(launcher.dispose);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: AppShell(
        fridgeRepository: fridge,
        mealPlanRepository: mealPlan,
        taskRepository: tasks,
        settingsRepository: settings,
        familyRepository: MockFamilyRepository(),
        mealRecipeRepository: recipes,
        homeRepository: MockHomeRepository(
          taskRepository: tasks,
          fridgeRepository: fridge,
          mealPlanRepository: mealPlan,
          settingsRepository: settings,
        ),
        assistant: _Assistant(actions).asRepositories,
        assistantAction: launcher,
        initialIndex: 1,
      ),
    ),
  );
  await tester.pumpAndSettle();

  launcher.value!();
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'Giúp mình nhé');
  await tester.pump();
  await tester.tap(find.byTooltip('Gửi'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(confirmLabel));
  await tester.pumpAndSettle();
}

Future<TaskItem> _task1(TaskRepository repo, String id) async {
  final all = [
    ...await repo.getTasks(TaskScope.family),
    ...await repo.getTasks(TaskScope.personal),
  ];
  return all.firstWhere((t) => t.id == id);
}

void main() {
  group('Sửa công việc từ chat', () {
    late MockTaskRepository tasks;
    late MockMealRecipeRepository recipes;

    setUp(() {
      tasks = MockTaskRepository(
        initialTasks: [_familyTask, _personalTask],
      );
      recipes = MockMealRecipeRepository(
        initialRecipes: const [_oldRecipe],
        simulateLatency: false,
      );
    });

    testWidgets('việc gia đình: đánh dấu xong, giữ tên và mô tả cũ', (
      tester,
    ) async {
      await _openChatAndConfirm(
        tester,
        actions: [_task(targetId: 'f1', isCompleted: true)],
        tasks: tasks,
        recipes: recipes,
        confirmLabel: 'Xác nhận',
      );
      final updated = await _task1(tasks, 'f1');
      expect(updated.isDone, isTrue);
      expect(updated.title, 'Dọn bếp');
      expect(updated.description, 'Mô tả cũ');
      expect(updated.dueDate, DateTime(2030, 1, 5));
      expect(find.text('Đã xong'), findsOneWidget);
    });

    testWidgets('chỉ có ở việc cá nhân vẫn tìm thấy và sửa được', (
      tester,
    ) async {
      await _openChatAndConfirm(
        tester,
        actions: [_task(targetId: 'p1', title: 'Mua sữa tươi')],
        tasks: tasks,
        recipes: recipes,
        confirmLabel: 'Xác nhận',
      );
      final updated = await _task1(tasks, 'p1');
      expect(updated.title, 'Mua sữa tươi');
      expect(updated.isDone, isFalse);
      expect(updated.description, 'Mô tả cá nhân');
    });

    testWidgets('có mô tả mới thì thay mô tả, ngày mới thì thay hạn', (
      tester,
    ) async {
      final action = AssistantActionView(
        kind: AssistantActionKind.updateTask,
        meal: const MealSuggestionView(name: 'x'),
        targetId: 'f1',
        targetLabel: 'x',
        description: 'Mô tả mới',
        date: DateTime(2030, 2, 1),
      );
      await _openChatAndConfirm(
        tester,
        actions: [action],
        tasks: tasks,
        recipes: recipes,
        confirmLabel: 'Xác nhận',
      );
      final updated = await _task1(tasks, 'f1');
      expect(updated.description, 'Mô tả mới');
      expect(updated.dueDate, DateTime(2030, 2, 1));
      expect(updated.title, 'Dọn bếp');
    });

    testWidgets('không có công việc: thẻ báo lỗi mặc định', (tester) async {
      await _openChatAndConfirm(
        tester,
        actions: [_task(targetId: 'khong-co', isCompleted: true)],
        tasks: tasks,
        recipes: recipes,
        confirmLabel: 'Xác nhận',
      );
      expect(find.text(AssistantFailure.taskUpdateFailedMessage), findsWidgets);
      expect(find.text('Thử lại'), findsOneWidget);
      expect((await _task1(tasks, 'f1')).isDone, isFalse);
    });

    testWidgets('xóa công việc gia đình', (tester) async {
      await _openChatAndConfirm(
        tester,
        actions: [
          AssistantActionView(
            kind: AssistantActionKind.deleteTask,
            meal: const MealSuggestionView(name: 'x'),
            targetId: 'f1',
            targetLabel: 'Dọn bếp',
          ),
        ],
        tasks: tasks,
        recipes: recipes,
        confirmLabel: 'Xóa công việc',
      );
      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
      expect(await tasks.getTasks(TaskScope.family), isEmpty);
      expect(await tasks.getTasks(TaskScope.personal), hasLength(1));
    });
  });

  group('Sửa công thức từ chat', () {
    late MockTaskRepository tasks;
    late MockMealRecipeRepository recipes;

    setUp(() {
      tasks = MockTaskRepository(initialTasks: [_familyTask]);
      recipes = MockMealRecipeRepository(
        initialRecipes: const [_oldRecipe],
        simulateLatency: false,
      );
    });

    AssistantActionView updateRecipe(
      String id,
      AssistantRecipeDraft draft,
    ) => AssistantActionView(
      kind: AssistantActionKind.updateRecipe,
      meal: MealSuggestionView(recipeId: id, name: 'Canh chua'),
      targetId: id,
      targetLabel: 'Canh chua',
      recipeDraft: draft,
    );

    testWidgets('nguyên liệu và bước trống thì giữ bản cũ', (tester) async {
      await _openChatAndConfirm(
        tester,
        actions: [
          updateRecipe(
            'recipe-1',
            const AssistantRecipeDraft(name: 'Canh chua cá lóc'),
          ),
        ],
        tasks: tasks,
        recipes: recipes,
        confirmLabel: 'Xem & lưu sửa',
      );
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();

      final updated = await recipes.getRecipe('recipe-1');
      expect(updated!.name, 'Canh chua cá lóc');
      expect(updated.ingredients, ['Cá lóc', 'Cà chua']);
      expect(updated.instructions, ['Sơ chế', 'Nấu']);
      expect(updated.mealType, 'Bữa tối');
      expect(updated.prepTimeMinutes, 30);
      expect(updated.servings, 4);
    });

    testWidgets('có bữa tiếng Anh thì đổi sang nhãn tiếng Việt', (
      tester,
    ) async {
      await _openChatAndConfirm(
        tester,
        actions: [
          updateRecipe(
            'recipe-1',
            const AssistantRecipeDraft(
              name: 'Canh chua',
              mealType: 'lunch',
              prepTimeMinutes: 20,
              servings: 2,
              steps: ['Chỉ một bước'],
            ),
          ),
        ],
        tasks: tasks,
        recipes: recipes,
        confirmLabel: 'Xem & lưu sửa',
      );
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();

      final updated = await recipes.getRecipe('recipe-1');
      expect(updated!.mealType, 'Bữa trưa');
      expect(updated.prepTimeMinutes, 20);
      expect(updated.servings, 2);
      expect(updated.instructions, ['Chỉ một bước']);
      expect(updated.ingredients, ['Cá lóc', 'Cà chua']);
    });

    testWidgets('không có công thức: sheet báo lỗi, không ghi gì', (
      tester,
    ) async {
      await _openChatAndConfirm(
        tester,
        actions: [
          updateRecipe(
            'khong-co',
            const AssistantRecipeDraft(name: 'Canh chua'),
          ),
        ],
        tasks: tasks,
        recipes: recipes,
        confirmLabel: 'Xem & lưu sửa',
      );
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();

      expect((await recipes.getRecipe('recipe-1'))!.name, 'Canh chua');
      expect(find.text('Đã xong'), findsNothing);
    });

    testWidgets('xóa công thức', (tester) async {
      await _openChatAndConfirm(
        tester,
        actions: [
          AssistantActionView(
            kind: AssistantActionKind.deleteRecipe,
            meal: const MealSuggestionView(name: 'Canh chua'),
            targetId: 'recipe-1',
            targetLabel: 'Canh chua',
          ),
        ],
        tasks: tasks,
        recipes: recipes,
        confirmLabel: 'Xóa công thức',
      );
      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
      expect(await recipes.getRecipe('recipe-1'), isNull);
    });
  });
}
