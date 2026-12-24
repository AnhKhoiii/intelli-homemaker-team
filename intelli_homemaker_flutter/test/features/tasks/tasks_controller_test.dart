import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/tasks/application/tasks_controller.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_assignee.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_draft.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_item.dart';

class FailingTaskRepository implements TaskRepository {
  bool shouldFailLoad = false;
  bool shouldFailMutation = false;
  final MockTaskRepository delegate = MockTaskRepository();

  @override
  Future<List<TaskItem>> getTasks(TaskScope scope) async {
    if (shouldFailLoad) {
      throw Exception('Load tasks failed');
    }
    return delegate.getTasks(scope);
  }

  @override
  Future<List<TaskAssignee>> getAssignees() async {
    if (shouldFailLoad) {
      throw Exception('Load assignees failed');
    }
    return delegate.getAssignees();
  }

  @override
  Future<TaskItem> addTask(TaskDraft draft) async {
    if (shouldFailMutation) {
      throw Exception('Add task failed');
    }
    return delegate.addTask(draft);
  }

  @override
  Future<TaskItem> updateTask(
    TaskItem task, {
    bool updateDescription = false,
  }) async {
    if (shouldFailMutation) {
      throw Exception('Update task failed');
    }
    return delegate.updateTask(task, updateDescription: updateDescription);
  }

  @override
  Future<void> deleteTask(String taskId) async {
    if (shouldFailMutation) {
      throw Exception('Delete task failed');
    }
    return delegate.deleteTask(taskId);
  }

  @override
  Future<TaskItem> setTaskDone(String taskId, bool isDone) async {
    if (shouldFailMutation) {
      throw Exception('Toggle task failed');
    }
    return delegate.setTaskDone(taskId, isDone);
  }
}

void main() {
  group('TasksController and TaskRepository', () {
    late MockTaskRepository repository;
    late TasksController controller;

    setUp(() {
      repository = MockTaskRepository();
      controller = TasksController(repository: repository);
    });

    tearDown(() {
      controller.dispose();
    });

    test(
      'initial state and successful load for default personal scope',
      () async {
        expect(controller.isLoading, isFalse);
        expect(controller.selectedScope, TaskScope.personal);

        final future = controller.load();
        expect(controller.isLoading, isTrue);
        await future;

        expect(controller.isLoading, isFalse);
        expect(controller.errorMessage, isNull);
        expect(controller.tasks.isNotEmpty, isTrue);
        expect(
          controller.tasks.every((t) => t.scope == TaskScope.personal),
          isTrue,
        );
        expect(
          controller.toBuyTasks.length + controller.doneTasks.length,
          controller.tasks.length,
        );
        expect(controller.assignees.isNotEmpty, isTrue);
      },
    );

    test('switching scope to family loads family tasks', () async {
      await controller.load();
      await controller.setScope(TaskScope.family);

      expect(controller.selectedScope, TaskScope.family);
      expect(
        controller.tasks.every((t) => t.scope == TaskScope.family),
        isTrue,
      );
    });

    test('add task validates draft: empty title is rejected', () async {
      await controller.load();
      final initialCount = controller.tasks.length;

      expect(
        () => controller.addTask(
          const TaskDraft(
            title: '   ',
            scope: TaskScope.personal,
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(controller.tasks.length, initialCount);
    });

    test(
      'add task validates draft: non-positive quantity is rejected',
      () async {
        await controller.load();

        expect(
          () => controller.addTask(
            const TaskDraft(
              title: 'Mua sữa',
              scope: TaskScope.personal,
              quantity: 0,
            ),
          ),
          throwsA(isA<ArgumentError>()),
        );

        expect(
          () => controller.addTask(
            const TaskDraft(
              title: 'Mua sữa',
              scope: TaskScope.personal,
              quantity: -2,
            ),
          ),
          throwsA(isA<ArgumentError>()),
        );
      },
    );

    test(
      'add task trims title and strips assignee for personal scope',
      () async {
        await controller.load();
        final assignee = controller.assignees.first;

        final added = await controller.addTask(
          TaskDraft(
            title: '  Mua trứng gà  ',
            scope: TaskScope.personal,
            quantity: 10,
            unit: 'quả',
            assignee: assignee,
          ),
        );

        expect(added.title, 'Mua trứng gà');
        expect(added.assignee, isNull);
        expect(added.quantity, 10.0);
        expect(added.unit, 'quả');
        expect(controller.toBuyTasks.any((t) => t.id == added.id), isTrue);
      },
    );

    test('family task preserves assignee', () async {
      await controller.load();
      await controller.setScope(TaskScope.family);
      final assignee = controller.assignees.first;

      final added = await controller.addTask(
        TaskDraft(
          title: 'Dọn dẹp bếp',
          scope: TaskScope.family,
          assignee: assignee,
        ),
      );

      expect(added.scope, TaskScope.family);
      expect(added.assignee?.id, assignee.id);
      expect(controller.tasks.any((t) => t.id == added.id), isTrue);
    });

    test(
      'toggle task switches isDone and updates TO BUY / DONE groups',
      () async {
        await controller.load();
        final openTask = controller.toBuyTasks.first;

        await controller.toggleTask(openTask.id);
        final updated = controller.tasks.firstWhere((t) => t.id == openTask.id);
        expect(updated.isDone, isTrue);
        expect(controller.doneTasks.any((t) => t.id == openTask.id), isTrue);

        await controller.toggleTask(openTask.id);
        final reverted = controller.tasks.firstWhere(
          (t) => t.id == openTask.id,
        );
        expect(reverted.isDone, isFalse);
        expect(controller.toBuyTasks.any((t) => t.id == openTask.id), isTrue);
      },
    );

    test('update task saves modified title and due date', () async {
      await controller.load();
      final target = controller.toBuyTasks.first;
      final newDueDate = DateTime(2026, 10, 20);

      final updated = target.copyWith(
        title: 'Tiêu đề đã sửa',
        dueDate: newDueDate,
      );

      await controller.updateTask(updated);
      final saved = controller.tasks.firstWhere((t) => t.id == target.id);
      expect(saved.title, 'Tiêu đề đã sửa');
      expect(saved.dueDate, newDueDate);
    });

    test('delete task removes item from controller tasks', () async {
      await controller.load();
      final target = controller.tasks.first;

      await controller.deleteTask(target.id);
      expect(controller.tasks.any((t) => t.id == target.id), isFalse);
    });

    test('failing repository load sets error and allows retry', () async {
      final failingRepo = FailingTaskRepository()..shouldFailLoad = true;
      final errorController = TasksController(repository: failingRepo);

      await errorController.load();
      expect(errorController.errorMessage, isNotNull);
      expect(errorController.tasks, isEmpty);

      failingRepo.shouldFailLoad = false;
      await errorController.retry();
      expect(errorController.errorMessage, isNull);
      expect(errorController.tasks.isNotEmpty, isTrue);

      errorController.dispose();
    });

    test(
      'failing repository mutation preserves state and records mutation error',
      () async {
        final failingRepo = FailingTaskRepository();
        final errorController = TasksController(repository: failingRepo);
        await errorController.load();

        final initialTasks = List.of(errorController.tasks);
        final target = initialTasks.first;

        failingRepo.shouldFailMutation = true;
        await expectLater(
          errorController.toggleTask(target.id),
          throwsException,
        );
        expect(errorController.tasks.length, initialTasks.length);
        expect(
          errorController.tasks.firstWhere((t) => t.id == target.id).isDone,
          target.isDone,
        );

        failingRepo.shouldFailMutation = true;
        await expectLater(
          errorController.deleteTask(target.id),
          throwsException,
        );
        expect(errorController.tasks.any((t) => t.id == target.id), isTrue);

        errorController.dispose();
      },
    );
  });
}
