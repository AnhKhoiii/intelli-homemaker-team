import 'package:intelli_homemaker_flutter/features/stats/data/mock_stats_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/family/application/family_spaces_controller.dart';
import 'package:intelli_homemaker_flutter/features/family/data/mock_family_repository.dart';
import 'package:intelli_homemaker_flutter/features/family/domain/family_group_member.dart';
import 'package:intelli_homemaker_flutter/features/family/domain/family_space.dart';
import 'package:intelli_homemaker_flutter/features/family/presentation/family_members_screen.dart';
import 'package:intelli_homemaker_flutter/features/family/presentation/family_screen.dart';
import 'package:intelli_homemaker_flutter/features/fridge/application/fridge_controller.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/mock_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/application/meal_plan_controller.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/data/mock_meal_plan_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/application/tasks_controller.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';
import 'package:intelli_homemaker_flutter/features/family/presentation/widgets/family_space_form_sheet.dart';
import 'package:intelli_homemaker_flutter/features/family/presentation/widgets/family_space_picker_sheet.dart';
import 'package:intelli_homemaker_flutter/features/settings/application/settings_controller.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';

class FailingFamilyRepository extends MockFamilyRepository {
  bool shouldFailCreate = false;
  bool shouldFailMembers = false;
  bool shouldFailAddMember = false;

  @override
  Future<FamilySpace> createSpace(String name) async {
    if (shouldFailCreate) {
      throw Exception('Không thể tạo nhóm gia đình');
    }
    return super.createSpace(name);
  }

  @override
  Future<List<FamilyGroupMember>> listMembers(String spaceId) async {
    if (shouldFailMembers) {
      throw Exception('Lỗi nạp thành viên');
    }
    return super.listMembers(spaceId);
  }

  @override
  Future<FamilyGroupMember> addMemberByEmail(
    String spaceId,
    String email,
  ) async {
    if (shouldFailAddMember) {
      throw Exception('Người dùng không tồn tại hoặc đã trong nhóm');
    }
    return super.addMemberByEmail(spaceId, email);
  }
}

void main() {
  testWidgets('family selector clearly offers changing the selected family', (
    tester,
  ) async {
    final family = FamilySpacesController(repository: MockFamilyRepository());
    final fridge = FridgeController(repository: MockFridgeRepository());
    final meals = MealPlanController(repository: MockMealPlanRepository());
    final tasks = TasksController(repository: MockTaskRepository());
    final settings = SettingsController(repository: MockSettingsRepository());
    addTearDown(family.dispose);
    addTearDown(fridge.dispose);
    addTearDown(meals.dispose);
    addTearDown(tasks.dispose);
    addTearDown(settings.dispose);
    await tester.runAsync(family.load);
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: FamilyScreen(
          familySpacesController: family,
          fridgeController: fridge,
          mealPlanController: meals,
          tasksController: tasks,
          settingsController: settings,
          statsRepository: MockStatsRepository(),
        ),
      ),
    );
    expect(find.text('Đổi gia đình'), findsOneWidget);
  });
  group('MockFamilyRepository', () {
    late MockFamilyRepository repository;

    setUp(() {
      repository = MockFamilyRepository();
    });

    test('listSpaces returns initial sample spaces', () async {
      final spaces = await repository.listSpaces();
      expect(spaces.length, greaterThanOrEqualTo(2));
      expect(spaces.first.name, isNotEmpty);
    });

    test('createSpace adds new space', () async {
      final created = await repository.createSpace('Gia đình mới');
      expect(created.name, 'Gia đình mới');
      expect(created.isLeader, isTrue);

      final spaces = await repository.listSpaces();
      expect(spaces.any((s) => s.id == created.id), isTrue);
    });

    test('createSpace rejects empty or whitespace name', () async {
      await expectLater(
        repository.createSpace(''),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        repository.createSpace('   '),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('renameSpace updates space name', () async {
      final spaces = await repository.listSpaces();
      final target = spaces.first;

      final updated = await repository.renameSpace(
        target.id,
        'Tổ ấm yêu thương',
      );
      expect(updated.name, 'Tổ ấm yêu thương');

      final reloaded = await repository.getSpace(target.id);
      expect(reloaded.name, 'Tổ ấm yêu thương');
    });

    test('deleteSpace removes space and its members', () async {
      final spaces = await repository.listSpaces();
      final targetId = spaces.first.id;

      await repository.deleteSpace(targetId);

      final remaining = await repository.listSpaces();
      expect(remaining.any((s) => s.id == targetId), isFalse);

      final members = await repository.listMembers(targetId);
      expect(members, isEmpty);
    });

    test('members operations: list, add by email, remove', () async {
      final spaces = await repository.listSpaces();
      final spaceId = spaces.first.id;

      final initialMembers = await repository.listMembers(spaceId);
      final initialCount = initialMembers.length;

      final added = await repository.addMemberByEmail(
        spaceId,
        'newmember@example.com',
      );
      expect(added.groupId, spaceId);

      final afterAdd = await repository.listMembers(spaceId);
      expect(afterAdd.length, initialCount + 1);

      await repository.removeMember(spaceId, added.appUserId);
      final afterRemove = await repository.listMembers(spaceId);
      expect(afterRemove.length, initialCount);
    });
  });

  group('FamilySpacesController', () {
    late MockFamilyRepository repository;
    late FamilySpacesController controller;

    setUp(() {
      repository = MockFamilyRepository();
      controller = FamilySpacesController(repository: repository);
    });

    tearDown(() {
      controller.dispose();
    });

    test('load populates spaces and selects first space by default', () async {
      await controller.load();

      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
      expect(controller.spaces.isNotEmpty, isTrue);
      expect(controller.selectedSpace, isNotNull);
      expect(controller.selectedSpace?.id, controller.spaces.first.id);
    });

    test('select switches active space and refreshes members', () async {
      await controller.load();
      final secondSpace = controller.spaces[1];

      controller.select(secondSpace.id);
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(controller.selectedSpace?.id, secondSpace.id);
    });

    test(
      'createSpace creates, adds to spaces, and auto-selects new space',
      () async {
        await controller.load();

        final created = await controller.createSpace('Tổ ấm Bình Yên');

        expect(created.name, 'Tổ ấm Bình Yên');
        expect(controller.selectedSpace?.id, created.id);
        expect(controller.spaces.any((s) => s.id == created.id), isTrue);
      },
    );

    test('deleteSpace deletes and selects another existing space', () async {
      await controller.load();
      final initialLength = controller.spaces.length;
      final toDeleteId = controller.selectedSpace!.id;

      await controller.deleteSpace(toDeleteId);

      expect(controller.spaces.length, initialLength - 1);
      expect(controller.spaces.any((s) => s.id == toDeleteId), isFalse);
      expect(controller.selectedSpace?.id, isNot(toDeleteId));
    });

    test('addMemberByEmail adds to members list', () async {
      await controller.load();
      final initialMemberCount = controller.members.length;

      final newMember = await controller.addMemberByEmail(
        controller.selectedSpace!.id,
        'con@example.com',
      );

      expect(newMember, isNotNull);
      expect(controller.members.length, initialMemberCount + 1);
    });

    test('removeMember removes from members list', () async {
      await controller.load();
      final added = await controller.addMemberByEmail(
        controller.selectedSpace!.id,
        'con@example.com',
      );
      expect(added, isNotNull);

      await controller.removeMember(
        controller.selectedSpace!.id,
        added.appUserId,
      );

      expect(
        controller.members.any((m) => m.appUserId == added.appUserId),
        isFalse,
      );
    });

    test('handles failure gracefully', () async {
      final failingRepo = FailingFamilyRepository()..shouldFailCreate = true;
      final failingCtrl = FamilySpacesController(repository: failingRepo);
      await failingCtrl.load();

      await expectLater(
        failingCtrl.createSpace('Nhóm lỗi'),
        throwsA(isA<Exception>()),
      );

      failingCtrl.dispose();
    });
  });

  group('Family UI Widgets', () {
    late MockFamilyRepository repository;
    late FamilySpacesController controller;
    late SettingsController settingsController;

    setUp(() async {
      repository = MockFamilyRepository();
      controller = FamilySpacesController(repository: repository);
      await controller.load();

      settingsController = SettingsController(
        repository: MockSettingsRepository(),
      );
      await settingsController.load();
    });

    tearDown(() {
      controller.dispose();
      settingsController.dispose();
    });

    testWidgets('FamilySpacePickerSheet renders space list and selects item', (
      tester,
    ) async {
      String? selectedId;
      bool createClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: FamilySpacePickerSheet(
              spaces: controller.spaces,
              selectedSpace: controller.selectedSpace,
              onSelect: (id) => selectedId = id,
              onCreate: () => createClicked = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chọn gia đình'), findsOneWidget);
      expect(find.text('Gia đình Minh Châu'), findsOneWidget);

      await tester.tap(find.text('Nhà ông bà'));
      expect(selectedId, isNotNull);

      await tester.tap(find.text('Thêm gia đình'));
      expect(createClicked, isTrue);
    });

    testWidgets('FamilySpaceFormSheet validates input and calls onCreate', (
      tester,
    ) async {
      String? createdName;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: FamilySpaceFormSheet(
              onCreate: (name) => createdName = name,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tạo gia đình mới'), findsOneWidget);

      // Enter empty name and submit
      await tester.enterText(find.byType(TextFormField), '   ');
      await tester.tap(find.text('Tạo gia đình'));
      await tester.pumpAndSettle();
      expect(find.text('Nhập tên gia đình.'), findsOneWidget);
      expect(createdName, isNull);

      // Enter valid name
      await tester.enterText(find.byType(TextFormField), 'Tổ Ấm Nhỏ');
      await tester.tap(find.text('Tạo gia đình'));
      await tester.pumpAndSettle();
      expect(createdName, 'Tổ Ấm Nhỏ');
    });

    test(
      'deleting active space resets selectedSpaceId to remaining or null',
      () async {
        final repo = MockFamilyRepository();
        final ctrl = FamilySpacesController(repository: repo);
        await ctrl.load();
        final allSpaces = List<FamilySpace>.from(ctrl.spaces);
        for (final s in allSpaces) {
          await ctrl.deleteSpace(s.id);
        }
        expect(ctrl.spaces, isEmpty);
        expect(ctrl.selectedSpaceId, isNull);
      },
    );

    testWidgets(
      'FamilyMembersScreen displays members without contract banner and opens add member dialog',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: FamilyMembersScreen(
                settingsController: settingsController,
                familySpacesController: controller,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Thành viên: Gia đình Minh Châu'), findsOneWidget);
        expect(find.textContaining('Serverpod API'), findsNothing);

        // Tap add member button
        await tester.tap(find.byIcon(Icons.person_add_alt_1_outlined));
        await tester.pumpAndSettle();

        expect(find.text('Thêm thành viên vào nhóm'), findsOneWidget);
        expect(
          find.textContaining('Nhập email của người dùng để thêm'),
          findsOneWidget,
        );

        // Enter email and add
        await tester.enterText(
          find.byType(TextFormField),
          'brother@example.com',
        );
        await tester.tap(find.text('Thêm'));
        await tester.pumpAndSettle();

        expect(controller.members.length, 2);
      },
    );
  });
}
