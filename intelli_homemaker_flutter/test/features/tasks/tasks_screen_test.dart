import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/tasks/application/tasks_controller.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_assignee.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_draft.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_item.dart';
import 'package:intelli_homemaker_flutter/features/tasks/presentation/tasks_screen.dart';

class FailingTaskRepository implements TaskRepository {
  bool shouldFail = false;
  final MockTaskRepository delegate = MockTaskRepository();

  @override
  Future<List<TaskItem>> getTasks(TaskScope scope) async {
    if (shouldFail) throw Exception('Network error');
    return delegate.getTasks(scope);
  }

  @override
  Future<List<TaskAssignee>> getAssignees() async {
    return delegate.getAssignees();
  }

  @override
  Future<TaskItem> addTask(TaskDraft draft) async {
    if (shouldFail) throw Exception('Add failed');
    return delegate.addTask(draft);
  }

  @override
  Future<TaskItem> updateTask(
    TaskItem task, {
    bool updateDescription = false,
  }) async {
    if (shouldFail) throw Exception('Update failed');
    return delegate.updateTask(task, updateDescription: updateDescription);
  }

  @override
  Future<void> deleteTask(String taskId) async {
    if (shouldFail) throw Exception('Delete failed');
    return delegate.deleteTask(taskId);
  }

  @override
  Future<TaskItem> setTaskDone(String taskId, bool isDone) async {
    if (shouldFail) throw Exception('Toggle failed');
    return delegate.setTaskDone(taskId, isDone);
  }
}

Widget createTasksScreen(TasksController controller) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(
      body: TasksScreen(controller: controller),
    ),
  );
}

void main() {
  group('TasksScreen Widget Tests', () {
    late MockTaskRepository repository;
    late TasksController controller;

    setUp(() {
      repository = MockTaskRepository();
      controller = TasksController(repository: repository);
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets(
      'renders personal tasks by default with Cần làm and Đã hoàn thành sections',
      (tester) async {
        await controller.load();
        await tester.pumpWidget(createTasksScreen(controller));
        await tester.pumpAndSettle();

        expect(find.text('Cá nhân'), findsOneWidget);
        expect(find.text('Gia đình'), findsOneWidget);
        expect(find.textContaining('Cần làm'), findsOneWidget);
        expect(find.textContaining('Đã hoàn thành'), findsOneWidget);
        expect(find.text('Mua sữa tươi không đường'), findsOneWidget);
        expect(find.text('Mua cà phê hạt'), findsOneWidget);
      },
    );

    testWidgets('switches to Gia đình and updates task list', (
      tester,
    ) async {
      await controller.load();
      await tester.pumpWidget(createTasksScreen(controller));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Gia đình'));
      await tester.pumpAndSettle();

      expect(controller.selectedScope, TaskScope.family);
      expect(find.text('Mua hạt nêm và nước mắm'), findsOneWidget);
      expect(find.text('Mua sữa tươi không đường'), findsNothing);
    });

    testWidgets('toggles task completion status', (tester) async {
      await controller.load();
      await tester.pumpWidget(createTasksScreen(controller));
      await tester.pumpAndSettle();

      final toggleButton = find.byTooltip(
        'Đánh dấu hoàn tất Mua bánh mì nguyên cám',
      );
      expect(toggleButton, findsOneWidget);

      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      expect(
        controller.doneTasks.any((t) => t.title == 'Mua bánh mì nguyên cám'),
        isTrue,
      );
    });

    testWidgets('adds new task via modal bottom sheet form', (tester) async {
      await controller.load();
      await tester.pumpWidget(createTasksScreen(controller));
      await tester.pumpAndSettle();

      final addFab = find.byType(FloatingActionButton);
      expect(addFab, findsOneWidget);
      await tester.tap(addFab);
      await tester.pumpAndSettle();

      expect(find.text('Thêm công việc'), findsWidgets);

      // Enter name
      await tester.enterText(find.byType(TextFormField).first, 'Mua táo đỏ');
      await tester.pumpAndSettle();

      // Submit form
      await tester.tap(find.widgetWithText(ElevatedButton, 'Thêm công việc'));
      await tester.pumpAndSettle();

      // Form closed and item in list
      expect(
        find.widgetWithText(ElevatedButton, 'Thêm công việc'),
        findsNothing,
      );
      expect(find.text('Mua táo đỏ'), findsOneWidget);
    });

    testWidgets(
      'deleting task shows confirmation dialog and removes on confirm',
      (tester) async {
        await controller.load();
        await tester.pumpWidget(createTasksScreen(controller));
        await tester.pumpAndSettle();

        // Open popup menu on first task
        final moreButton = find.byIcon(Icons.more_vert).first;
        await tester.tap(moreButton);
        await tester.pumpAndSettle();

        // Tap Xóa in menu
        await tester.tap(find.text('Xóa'));
        await tester.pumpAndSettle();

        // Confirmation dialog shown
        expect(find.text('Xác nhận xóa?'), findsOneWidget);

        // Confirm delete
        await tester.tap(find.widgetWithText(ElevatedButton, 'Xóa'));
        await tester.pumpAndSettle();

        expect(find.text('Mua sữa tươi không đường'), findsNothing);
      },
    );

    testWidgets('shows error state with retry button when load fails', (
      tester,
    ) async {
      final failingRepo = FailingTaskRepository()..shouldFail = true;
      final errorController = TasksController(repository: failingRepo);
      await errorController.load();

      await tester.pumpWidget(createTasksScreen(errorController));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Không thể tải danh sách công việc'),
        findsOneWidget,
      );
      expect(find.text('Thử lại'), findsOneWidget);

      failingRepo.shouldFail = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(find.text('Cá nhân'), findsOneWidget);
      expect(find.text('Mua sữa tươi không đường'), findsOneWidget);

      errorController.dispose();
    });

    testWidgets('shows shopping description under task title on task card', (
      tester,
    ) async {
      final repoWithShopping = MockTaskRepository(
        initialTasks: const [
          TaskItem(
            id: 'shop_1',
            title: 'Đi chợ: Canh chua cá',
            description: 'Cần mua: Dứa (0,5 quả), Rau ngổ',
            scope: TaskScope.family,
            isDone: false,
          ),
        ],
      );
      final shoppingController = TasksController(repository: repoWithShopping);
      addTearDown(shoppingController.dispose);
      await shoppingController.setScope(TaskScope.family);

      await tester.pumpWidget(createTasksScreen(shoppingController));
      await tester.pumpAndSettle();

      final descFinder = find.text('Cần mua: Dứa (0,5 quả), Rau ngổ');
      expect(descFinder, findsOneWidget);
      final descWidget = tester.widget<Text>(descFinder);
      expect(descWidget.maxLines, 3);
      expect(descWidget.overflow, TextOverflow.ellipsis);
    });
  });
}
