import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_controllers.dart';
import 'package:intelli_homemaker_flutter/features/family/data/mock_family_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/data/mock_meal_plan_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_assignee.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_item.dart';

/// TaskRepository đọc danh sách người thực hiện trực tiếp từ [MockFamilyRepository]
/// của gia đình đang chọn, giống hành vi thực tế của [ServerpodTaskRepository].
class _FamilyBackedTaskRepository extends MockTaskRepository {
  _FamilyBackedTaskRepository({
    required this.familyRepository,
    required this.activeFamilyIdProvider,
  });

  final MockFamilyRepository familyRepository;
  final String? Function() activeFamilyIdProvider;

  @override
  Future<List<TaskAssignee>> getAssignees() async {
    final familyId = activeFamilyIdProvider();
    if (familyId == null) return const [];
    final members = await familyRepository.listMembers(familyId);
    return [
      for (final m in members)
        TaskAssignee(
          id: m.appUserId.toString(),
          name: m.displayName,
          avatarText: m.displayName.substring(0, 1).toUpperCase(),
        ),
    ];
  }
}

void main() {
  test(
    'adding or removing a family member refreshes TasksController.assignees',
    () async {
      final familyRepo = MockFamilyRepository();
      String? activeFamilyId;
      final taskRepo = _FamilyBackedTaskRepository(
        familyRepository: familyRepo,
        activeFamilyIdProvider: () => activeFamilyId,
      );

      final controllers = AppControllers(
        fridgeRepository: MockFridgeRepository(),
        mealPlanRepository: MockMealPlanRepository(),
        taskRepository: taskRepo,
        settingsRepository: MockSettingsRepository(),
        familyRepository: familyRepo,
        onActiveFamilyChanged: (id) => activeFamilyId = id,
      );
      addTearDown(controllers.dispose);

      // Chờ các lượt tải ban đầu hoàn tất.
      await Future<void>.delayed(const Duration(milliseconds: 300));

      final spaceId = controllers.family.selectedSpaceId!;
      final initialCount = controllers.tasks.assignees.length;
      expect(initialCount, controllers.family.members.length);

      // Thêm thành viên mới vào gia đình hiện tại.
      final added = await controllers.family.addMemberByEmail(
        spaceId,
        'thanhvienmoi@example.com',
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));

      expect(
        controllers.tasks.assignees.any(
          (a) => a.id == added.appUserId.toString(),
        ),
        isTrue,
        reason: 'Danh sách người thực hiện phải có thành viên vừa thêm',
      );

      // Xóa thành viên vừa thêm khỏi gia đình hiện tại.
      await controllers.family.removeMember(spaceId, added.appUserId);
      await Future<void>.delayed(const Duration(milliseconds: 300));

      expect(
        controllers.tasks.assignees.any(
          (a) => a.id == added.appUserId.toString(),
        ),
        isFalse,
        reason: 'Danh sách người thực hiện không còn thành viên vừa xóa',
      );
    },
  );

  test(
    'switching to family scope refreshes assignees when members changed remotely',
    () async {
      final familyRepo = MockFamilyRepository();
      String? activeFamilyId;
      final taskRepo = _FamilyBackedTaskRepository(
        familyRepository: familyRepo,
        activeFamilyIdProvider: () => activeFamilyId,
      );

      final controllers = AppControllers(
        fridgeRepository: MockFridgeRepository(),
        mealPlanRepository: MockMealPlanRepository(),
        taskRepository: taskRepo,
        settingsRepository: MockSettingsRepository(),
        familyRepository: familyRepo,
        onActiveFamilyChanged: (id) => activeFamilyId = id,
      );
      addTearDown(controllers.dispose);

      await Future<void>.delayed(const Duration(milliseconds: 300));

      final spaceId = controllers.family.selectedSpaceId!;
      // Giả lập thành viên được thêm từ thiết bị khác (chỉ đổi phía repository).
      final added = await familyRepo.addMemberByEmail(
        spaceId,
        'remote@example.com',
      );

      await controllers.tasks.setScope(TaskScope.family);

      expect(
        controllers.tasks.assignees.any(
          (a) => a.id == added.appUserId.toString(),
        ),
        isTrue,
      );
    },
  );
}
