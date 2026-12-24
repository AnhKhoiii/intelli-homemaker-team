import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/family_task_mapper.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/serverpod_task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_draft.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_item.dart';

final _familyId = UuidValue.fromString('018e0000-0000-7000-8000-000000000001');
final _taskId = UuidValue.fromString('018e0000-0000-7000-8000-000000000002');

class _FakeFamilyGroupEndpoint extends Fake implements EndpointFamilyGroup {
  _FakeFamilyGroupEndpoint(this.members);

  final List<FamilyGroupAppUser> members;

  @override
  Future<List<FamilyGroupAppUser>> listMembers(UuidValue familyGroupId) async =>
      members;
}

class _FakeFamilyTaskEndpoint extends Fake implements EndpointFamilyTask {
  FamilyTask? created;
  FamilyTask? updated;
  FamilyTask? existing;

  @override
  Future<FamilyTask> create(FamilyTask task) async {
    created = task;
    return task.copyWith(id: _taskId);
  }

  @override
  Future<FamilyTask> getById(UuidValue id) async => existing!;

  @override
  Future<FamilyTask> update(FamilyTask task) async {
    updated = task;
    return task;
  }
}

class _FakeClient extends Fake implements Client {
  _FakeClient(this.familyGroup, this.familyTask);

  @override
  final EndpointFamilyGroup familyGroup;

  @override
  final EndpointFamilyTask familyTask;
}

DateTime? _mapDueDate(DateTime? fromServer) {
  return taskItemFromProtocol(
    FamilyTask(
      id: _taskId,
      familyGroupId: _familyId,
      name: 'Đi chợ',
      items: const [],
      assignedToId: 1,
      createById: 1,
      dueDate: fromServer,
    ),
  ).dueDate;
}

void main() {
  quantityRoundTripTests();
  // Cùng quy ước với hạn dùng trong tủ: chọn theo giờ máy, server trả UTC.
  test('keeps the due date the user picked', () {
    final picked = DateTime(2026, 12, 5);

    final dueDate = _mapDueDate(picked.toUtc());

    expect(dueDate!.isUtc, isFalse);
    expect(dueDate, picked);
  });

  test('keeps a missing due date empty', () {
    expect(_mapDueDate(null), isNull);
  });

  group('TaskRepository boundary sanitization and parity', () {
    final member = FamilyGroupAppUser(
      familyGroupId: _familyId,
      appUserId: 7,
      displayName: 'Minh Châu',
    );

    test(
      'ServerpodTaskRepository.addTask strips control tags, re-applies personal tag, caps at 1000 chars, and maps items',
      () async {
        final taskEndpoint = _FakeFamilyTaskEndpoint();
        final repo = ServerpodTaskRepository(
          client: _FakeClient(
            _FakeFamilyGroupEndpoint([member]),
            taskEndpoint,
          ),
          activeFamilyGroupIdProvider: () => _familyId,
        );

        await repo.addTask(
          TaskDraft(
            title: 'Mua đồ',
            scope: TaskScope.family,
            description: '[PERSONAL] [done] Cần mua: ${'a' * 1100}',
            items: const [
              TaskDraftItem(
                foodItemId: '018e0000-0000-7000-8000-000000000010',
                name: 'Dứa',
                quantity: 0.5,
                measuringUnitId: '018e0000-0000-7000-8000-000000000011',
                unitName: 'quả',
              ),
            ],
          ),
        );

        final sentFamily = taskEndpoint.created!;
        expect(sentFamily.description!.length, lessThanOrEqualTo(1000));
        expect(sentFamily.description, startsWith('Cần mua:'));
        expect(
          sentFamily.description!.toLowerCase(),
          isNot(anyOf(contains('[personal]'), contains('[done]'))),
        );
        expect(sentFamily.items, hasLength(1));
        expect(sentFamily.items.single.foodItem?.name, 'Dứa');
        expect(sentFamily.items.single.quantity, 0.5);
        expect(sentFamily.items.single.measuringUnit?.name, 'quả');

        await repo.addTask(
          TaskDraft(
            title: 'Việc riêng',
            scope: TaskScope.personal,
            description: '[done] ${'b' * 1000}',
          ),
        );

        final sentPersonal = taskEndpoint.created!;
        expect(sentPersonal.description!.length, lessThanOrEqualTo(1000));
        expect(sentPersonal.description, startsWith('[PERSONAL] '));
        expect(
          sentPersonal.description!.toLowerCase(),
          isNot(contains('[done]')),
        );
      },
    );

    test(
      'ServerpodTaskRepository.updateTask throws StateError when family has no members',
      () async {
        final repo = ServerpodTaskRepository(
          client: _FakeClient(
            _FakeFamilyGroupEndpoint(const []),
            _FakeFamilyTaskEndpoint(),
          ),
          activeFamilyGroupIdProvider: () => _familyId,
        );

        await expectLater(
          repo.updateTask(
            TaskItem(
              id: _taskId.uuid,
              title: 'Cập nhật',
              scope: TaskScope.family,
              isDone: false,
            ),
          ),
          throwsStateError,
        );
      },
    );

    test(
      'MockTaskRepository.addTask sanitizes/caps description and updateTask preserves existing description',
      () async {
        final repo = MockTaskRepository(initialTasks: []);
        final created = await repo.addTask(
          TaskDraft(
            title: 'Đi chợ',
            scope: TaskScope.family,
            description: '[PERSONAL] [done] ${'x' * 1100}',
          ),
        );

        expect(created.description!.length, lessThanOrEqualTo(1000));
        expect(
          created.description!.toLowerCase(),
          isNot(anyOf(contains('[personal]'), contains('[done]'))),
        );

        final updated = await repo.updateTask(
          created.copyWith(title: 'Đi chợ mới', description: 'Ghi đè'),
        );
        expect(updated.title, 'Đi chợ mới');
        expect(updated.description, created.description);
      },
    );
  });
}

void quantityRoundTripTests() {
  test('sends quantity and unit to the server and reads them back', () async {
    final tasks = _FakeFamilyTaskEndpoint();
    final repository = ServerpodTaskRepository(
      client: _FakeClient(
        _FakeFamilyGroupEndpoint([
          FamilyGroupAppUser(familyGroupId: _familyId, appUserId: 7),
        ]),
        tasks,
      ),
      activeFamilyGroupIdProvider: () => _familyId,
    );

    final created = await repository.addTask(
      const TaskDraft(
        title: 'Mua gạo',
        scope: TaskScope.family,
        quantity: 2.5,
        unit: 'kg',
      ),
    );

    expect(tasks.created!.quantity, 2.5);
    expect(tasks.created!.unitName, 'kg');
    expect(created.quantity, 2.5);
    expect(created.unit, 'kg');
  });
}
