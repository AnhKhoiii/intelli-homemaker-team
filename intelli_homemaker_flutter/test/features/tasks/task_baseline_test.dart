import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'package:intelli_homemaker_flutter/features/tasks/application/tasks_controller.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/serverpod_task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_item.dart';
import 'package:intelli_homemaker_flutter/features/tasks/presentation/widgets/task_form.dart';

// Nhóm test "trước khi sửa" của spec 0006: ghi lại hành vi hiện tại của form
// và của việc sửa mô tả qua TasksController, phải qua trước và sau refactor.

final _familyId = UuidValue.fromString('018e0000-0000-7000-8000-000000000001');
final _taskId = UuidValue.fromString('018e0000-0000-7000-8000-000000000002');

class _FakeFamilyGroupEndpoint extends Fake implements EndpointFamilyGroup {
  @override
  Future<List<FamilyGroupAppUser>> listMembers(UuidValue familyGroupId) async =>
      [
        FamilyGroupAppUser(
          familyGroupId: _familyId,
          appUserId: 7,
          displayName: 'Minh Châu',
        ),
      ];
}

class _FakeFamilyTaskEndpoint extends Fake implements EndpointFamilyTask {
  FamilyTask existing = FamilyTask(
    id: _taskId,
    familyGroupId: _familyId,
    name: 'Đi chợ',
    description: 'Mô tả cũ',
    items: const [],
    assignedToId: 7,
    createById: 7,
  );

  @override
  Future<FamilyTask> getById(UuidValue id) async => existing;

  @override
  Future<FamilyTask> update(FamilyTask task) async {
    existing = task;
    return task;
  }
}

class _FakeClient extends Fake implements Client {
  _FakeClient(this.familyTask);

  @override
  final EndpointFamilyGroup familyGroup = _FakeFamilyGroupEndpoint();

  @override
  final EndpointFamilyTask familyTask;
}

Future<void> _submitForm(
  WidgetTester tester, {
  required String title,
  String qty = '',
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: TaskForm(
          currentScope: TaskScope.personal,
          availableAssignees: const [],
          onClose: () {},
          onSave: (_) async {},
        ),
      ),
    ),
  );
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), title);
  await tester.enterText(fields.at(1), qty);
  await tester.tap(find.text('Thêm công việc').last);
  await tester.pump();
}

void main() {
  group('TaskForm input messages', () {
    testWidgets('empty title', (tester) async {
      await _submitForm(tester, title: '   ');
      expect(find.text('Vui lòng nhập tên công việc'), findsOneWidget);
    });

    for (final qty in ['abc', '0', '-2']) {
      testWidgets('invalid quantity "$qty"', (tester) async {
        await _submitForm(tester, title: 'Mua sữa', qty: qty);
        expect(find.text('Số lượng phải là số dương'), findsOneWidget);
      });
    }
  });

  group('TasksController.updateTask with updateDescription', () {
    final task = TaskItem(
      id: _taskId.uuid,
      title: 'Đi chợ',
      scope: TaskScope.family,
      isDone: false,
      description: '[DONE] Mô tả mới',
    );

    test('Serverpod and Mock overwrite the description the same way', () async {
      final endpoint = _FakeFamilyTaskEndpoint();
      final serverpod = TasksController(
        repository: ServerpodTaskRepository(
          client: _FakeClient(endpoint),
          activeFamilyGroupIdProvider: () => _familyId,
        ),
      );
      final mockRepo = MockTaskRepository(initialTasks: [task]);
      final mock = TasksController(repository: mockRepo);

      final fromServerpod = await serverpod.updateTask(
        task,
        updateDescription: true,
      );
      final fromMock = await mock.updateTask(task, updateDescription: true);

      expect(fromServerpod.description, 'Mô tả mới');
      expect(fromMock.description, fromServerpod.description);
    });

    test('without the flag the stored description is kept', () async {
      final endpoint = _FakeFamilyTaskEndpoint();
      final controller = TasksController(
        repository: ServerpodTaskRepository(
          client: _FakeClient(endpoint),
          activeFamilyGroupIdProvider: () => _familyId,
        ),
      );

      final result = await controller.updateTask(task);

      expect(result.description, 'Mô tả cũ');
    });
  });
}
