import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/assistant_recipe_gateway.dart';
import 'package:intelli_homemaker_flutter/app/assistant_task_gateway.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/recipe_proposal_submit.dart';
import 'package:intelli_homemaker_flutter/features/recipes/application/recipes_controller.dart';
import 'package:intelli_homemaker_flutter/features/recipes/data/mock_meal_recipe_repository.dart';
import 'package:intelli_homemaker_flutter/features/recipes/domain/recipe.dart';
import 'package:intelli_homemaker_flutter/features/recipes/domain/recipe_draft.dart';
import 'package:intelli_homemaker_flutter/features/tasks/application/tasks_controller.dart';
import 'package:intelli_homemaker_flutter/features/tasks/data/mock_task_repository.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_draft.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_item.dart';

/// Luật ghi công việc và công thức từ chat, tách khỏi `AppShell` (spec 0008,
/// AC-7).
const _recipe = Recipe(
  id: 'recipe-1',
  name: 'Canh chua',
  mealType: 'Bữa tối',
  prepTimeMinutes: 30,
  servings: 4,
  authorName: 'Minh Châu',
  ingredients: ['Cá lóc'],
  instructions: ['Nấu'],
);

const _familyTask = TaskItem(
  id: 'f1',
  title: 'Dọn bếp',
  scope: TaskScope.family,
  isDone: false,
  description: 'Mô tả cũ',
);

const _personalTask = TaskItem(
  id: 'p1',
  title: 'Mua sữa',
  scope: TaskScope.personal,
  isDone: false,
);

void main() {
  group('AC-7: AssistantTaskGateway', () {
    late MockTaskRepository repository;
    late TasksController tasks;
    late bool active;
    late int changed;
    late AssistantTaskGateway gateway;

    setUp(() {
      repository = MockTaskRepository(
        initialTasks: [_familyTask, _personalTask],
      );
      tasks = TasksController(repository: repository);
      active = true;
      changed = 0;
      gateway = AssistantTaskGateway(
        tasks: tasks,
        repository: repository,
        isActive: () => active,
        onChanged: () => changed++,
      );
    });

    tearDown(() => tasks.dispose());

    Future<TaskItem> read(String id) async => [
      ...await repository.getTasks(TaskScope.family),
      ...await repository.getTasks(TaskScope.personal),
    ].firstWhere((t) => t.id == id);

    test('tìm việc gia đình khi danh sách đang có chưa nạp', () async {
      await gateway.update(taskId: 'f1', isCompleted: true);
      final updated = await read('f1');
      expect(updated.isDone, isTrue);
      expect(updated.title, 'Dọn bếp');
      expect(updated.description, 'Mô tả cũ');
      expect(changed, 1);
    });

    test('tìm tiếp ở việc cá nhân', () async {
      await gateway.update(taskId: 'p1', title: 'Mua sữa tươi');
      expect((await read('p1')).title, 'Mua sữa tươi');
    });

    test('không thấy thì ném StateError và không báo đổi', () async {
      await expectLater(
        gateway.update(taskId: 'khong-co', title: 'x'),
        throwsA(isA<StateError>()),
      );
      expect(changed, 0);
    });

    test('có mô tả mới thì thay mô tả', () async {
      await gateway.update(taskId: 'f1', description: 'Mô tả mới');
      expect((await read('f1')).description, 'Mô tả mới');
    });

    test('tạo và xóa đều tải lại rồi báo đổi', () async {
      await gateway.create(
        const TaskDraft(title: 'Việc mới', scope: TaskScope.family),
      );
      expect(changed, 1);
      await gateway.delete('f1');
      expect(changed, 2);
      expect(
        (await repository.getTasks(TaskScope.family)).map((t) => t.id),
        isNot(contains('f1')),
      );
    });

    test('AppShell đã đóng thì không tải lại và không báo đổi', () async {
      active = false;
      await gateway.update(taskId: 'f1', isCompleted: true);
      expect((await read('f1')).isDone, isTrue);
      expect(changed, 0);
    });

    test('kiểm isActive trước mỗi lần tải, không chỉ một lần', () async {
      // `isActive` đổi sang false ngay sau lần kiểm đầu: việc tải xong rồi
      // thì onChanged không được gọi nữa.
      var checks = 0;
      final once = AssistantTaskGateway(
        tasks: tasks,
        repository: repository,
        isActive: () => ++checks == 1,
        onChanged: () => changed++,
      );
      await once.update(taskId: 'f1', isCompleted: true);
      expect(checks, 2);
      expect(changed, 0);
    });

    test(
      'loadAssignees dùng danh sách đang có, trống thì hỏi repository',
      () async {
        expect(tasks.assignees, isEmpty);
        expect(await gateway.loadAssignees(), isNotEmpty);
        await tasks.load();
        expect(await gateway.loadAssignees(), tasks.assignees);
      },
    );
  });

  group('AC-7: AssistantRecipeGateway', () {
    late MockMealRecipeRepository repository;
    late RecipesController recipes;
    late bool active;
    late int changed;
    late AssistantRecipeGateway gateway;

    setUp(() {
      repository = MockMealRecipeRepository(
        initialRecipes: const [_recipe],
        simulateLatency: false,
      );
      recipes = RecipesController(mealRecipeRepository: repository);
      active = true;
      changed = 0;
      gateway = AssistantRecipeGateway(
        recipes: recipes,
        repository: repository,
        isActive: () => active,
        onChanged: () => changed++,
      );
    });

    tearDown(() => recipes.dispose());

    RecipeProposalSubmit submit({
      String? mealType,
      int? prep,
      List<String> steps = const [],
    }) => RecipeProposalSubmit(
      name: 'Canh chua cá lóc',
      shareWithFamily: false,
      isPublic: false,
      mealType: mealType,
      prepTimeMinutes: prep,
      ingredients: const [],
      steps: steps,
    );

    test('bước và nguyên liệu trống thì giữ bản cũ', () async {
      await gateway.update('recipe-1', submit());
      final updated = (await repository.getRecipe('recipe-1'))!;
      expect(updated.name, 'Canh chua cá lóc');
      expect(updated.ingredients, ['Cá lóc']);
      expect(updated.instructions, ['Nấu']);
      expect(updated.mealType, 'Bữa tối');
      expect(updated.prepTimeMinutes, 30);
      expect(changed, 1);
    });

    test(
      'nhãn bữa tiếng Anh đổi sang tiếng Việt, có bước thì thay bước',
      () async {
        await gateway.update(
          'recipe-1',
          submit(mealType: 'lunch', prep: 15, steps: ['Một bước']),
        );
        final updated = (await repository.getRecipe('recipe-1'))!;
        expect(updated.mealType, 'Bữa trưa');
        expect(updated.prepTimeMinutes, 15);
        expect(updated.instructions, ['Một bước']);
      },
    );

    test('không thấy công thức thì ném StateError', () async {
      await expectLater(
        gateway.update('khong-co', submit()),
        throwsA(isA<StateError>()),
      );
      expect(changed, 0);
    });

    test('tạo và xóa đều báo đổi, đóng màn rồi thì không', () async {
      await gateway.create(
        const RecipeDraft(
          name: 'Trứng chiên',
          description: '',
          mealType: 'Bữa sáng',
          prepTimeMinutes: 5,
          servings: 1,
          ingredients: ['Trứng'],
          instructions: ['Chiên'],
        ),
      );
      expect(changed, 1);
      await gateway.delete('recipe-1');
      expect(changed, 2);
      expect(await repository.getRecipe('recipe-1'), isNull);

      active = false;
      await gateway.create(
        const RecipeDraft(
          name: 'Phở',
          description: '',
          mealType: 'Bữa sáng',
          prepTimeMinutes: 5,
          servings: 1,
          ingredients: ['Bánh phở'],
          instructions: ['Nấu'],
        ),
      );
      expect(changed, 2);
    });
  });
}
