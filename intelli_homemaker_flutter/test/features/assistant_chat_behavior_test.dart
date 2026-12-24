import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/assistant_repositories.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_failure.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/family_task_sheet.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/recipe_proposal_sheet.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/shopping_task_sheet.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_type.dart';

import '../support/assistant_chat_harness.dart';

/// Đặc tả hành vi xác nhận đề xuất qua màn chat (spec 0008, AC-5, AC-9).
/// Viết trên code cũ, về sau chỉ đổi cách dựng, không đổi điều kiện kiểm.
DateTime _tomorrow() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + 1);
}

class _ScriptedRepository extends MockAssistantRepository {
  _ScriptedRepository(this._actions) : super(consented: true);

  final List<AssistantActionView> Function() _actions;

  /// Khác `null` thì ba hàm lịch ăn ném lỗi này.
  Object? mealPlanError;

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) async => AssistantAnswer(
    text: 'Bạn xác nhận nhé.',
    conversationId: conversationId ?? 'conv-1',
    actions: _actions(),
  );

  @override
  Future<MealPlanAddResult> addRecipeToMealPlan({
    required String familyGroupId,
    String? recipeId,
    required String recipeName,
    required DateTime date,
    required MealType mealType,
  }) async {
    final failure = mealPlanError;
    if (failure != null) throw failure;
    return super.addRecipeToMealPlan(
      familyGroupId: familyGroupId,
      recipeId: recipeId,
      recipeName: recipeName,
      date: date,
      mealType: mealType,
    );
  }
}

AssistantActionView _updateTask({bool? isCompleted = true}) =>
    AssistantActionView(
      kind: AssistantActionKind.updateTask,
      meal: const MealSuggestionView(name: 'Rửa bát'),
      targetId: 'task-9',
      targetLabel: 'Rửa bát',
      isCompleted: isCompleted,
    );

AssistantActionView _addMeal({String? recipeId = 'r1', bool unsaved = false}) =>
    AssistantActionView(
      kind: AssistantActionKind.addToMealPlan,
      meal: MealSuggestionView(recipeId: recipeId, name: 'Canh chua'),
      date: _tomorrow(),
      mealType: MealType.dinner,
      isUnsavedMeal: unsaved,
    );

Future<AssistantChatHarness> _open(
  WidgetTester tester,
  List<AssistantActionView> Function() actions, {
  _ScriptedRepository? repository,
}) async {
  final harness = AssistantChatHarness(
    repository: repository ?? _ScriptedRepository(actions),
  );
  await harness.pump(tester);
  await harness.ask(tester);
  return harness;
}

void main() {
  group('AC-5: câu báo kết quả', () {
    testWidgets('updateTask xong: ghi một lần và báo hoàn thành', (
      tester,
    ) async {
      final harness = await _open(tester, () => [_updateTask()]);
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();

      expect(harness.tasks.updated, hasLength(1));
      expect(harness.tasks.updated.single.taskId, 'task-9');
      expect(harness.tasks.updated.single.isCompleted, isTrue);
      expect(find.text('Đã đánh dấu hoàn thành.'), findsWidgets);
      expect(find.text('Đã xong'), findsOneWidget);
    });

    testWidgets('updateTask không đánh dấu xong thì báo cập nhật', (
      tester,
    ) async {
      await _open(tester, () => [_updateTask(isCompleted: null)]);
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      expect(find.text('Đã cập nhật công việc.'), findsWidgets);
    });

    testWidgets('updateTask lỗi lạ: câu mặc định, rồi Thử lại chạy được', (
      tester,
    ) async {
      final harness = await _open(tester, () => [_updateTask()]);
      harness.tasks.error = StateError('hỏng');
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();

      expect(find.text(AssistantFailure.taskUpdateFailedMessage), findsWidgets);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(harness.tasks.updated, isEmpty);

      harness.tasks.error = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(harness.tasks.updated, hasLength(1));
      expect(find.text('Đã xong'), findsOneWidget);
    });

    testWidgets('lỗi AssistantFailure dùng câu của nó', (tester) async {
      final harness = await _open(tester, () => [_updateTask()]);
      harness.tasks.error = const AssistantFailure(
        AssistantFailureKind.notMember,
        'Câu riêng của lỗi.',
      );
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      expect(find.text('Câu riêng của lỗi.'), findsWidgets);
    });

    testWidgets('deleteTask: hộp thoại đỏ rồi mới ghi', (tester) async {
      final harness = await _open(
        tester,
        () => [
          AssistantActionView(
            kind: AssistantActionKind.deleteTask,
            meal: const MealSuggestionView(name: 'Rửa bát'),
            targetId: 'task-9',
            targetLabel: 'Rửa bát',
          ),
        ],
      );
      await tester.tap(find.text('Xóa công việc'));
      await tester.pumpAndSettle();
      expect(harness.tasks.deleted, isEmpty);
      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
      expect(harness.tasks.deleted, ['task-9']);
      expect(find.text('Đã xóa công việc.'), findsWidgets);
    });

    testWidgets('deleteRecipe: hộp thoại đỏ rồi mới ghi', (tester) async {
      final harness = await _open(
        tester,
        () => [
          AssistantActionView(
            kind: AssistantActionKind.deleteRecipe,
            meal: const MealSuggestionView(name: 'Phở'),
            targetId: 'r1',
            targetLabel: 'Phở',
          ),
        ],
      );
      await tester.tap(find.text('Xóa công thức'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
      expect(harness.recipes.deleted, ['r1']);
      expect(find.text('Đã xóa công thức.'), findsWidgets);
    });
  });

  group('AC-5: lịch ăn', () {
    testWidgets('addToMealPlan xong: gọi onMealPlanChanged một lần', (
      tester,
    ) async {
      final harness = await _open(tester, () => [_addMeal()]);
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      expect(find.text('Đã thêm vào lịch ăn.'), findsWidgets);
      expect(harness.mealPlanChanged, 1);
    });

    testWidgets('món đã có trong lịch: vẫn là xong và vẫn tải lại', (
      tester,
    ) async {
      final repository = _ScriptedRepository(() => [_addMeal()]);
      final harness = AssistantChatHarness(repository: repository);
      await harness.pump(tester);
      await harness.ask(tester);
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      expect(harness.mealPlanChanged, 1);

      // Hỏi lại để có thẻ thứ hai cùng món, cùng bữa.
      await harness.ask(tester, 'Thêm lần nữa');
      await tester.tap(find.text('Xác nhận').last);
      await tester.pumpAndSettle();
      expect(find.text('Món này đã có trong lịch ăn.'), findsWidgets);
      expect(harness.mealPlanChanged, 2);
    });

    testWidgets('mọi lỗi ghi đều hiện câu lịch ăn mặc định', (tester) async {
      final repository = _ScriptedRepository(() => [_addMeal()])
        ..mealPlanError = const AssistantFailure(
          AssistantFailureKind.notMember,
          'Câu khác hẳn.',
        );
      final harness = await _open(
        tester,
        () => [_addMeal()],
        repository: repository,
      );
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      expect(find.text(AssistantFailure.mealPlanFailedMessage), findsWidgets);
      expect(find.text('Câu khác hẳn.'), findsNothing);
      expect(harness.mealPlanChanged, 0);
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('món không có công thức: báo chưa có công thức', (
      tester,
    ) async {
      await _open(tester, () => [_addMeal(recipeId: null)]);
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      expect(
        find.text('Món này chưa có công thức để thêm vào lịch ăn.'),
        findsWidgets,
      );
    });

    testWidgets('không công thức thắng đổi gia đình', (tester) async {
      final repository = _ScriptedRepository(() => [_addMeal(recipeId: null)]);
      await _open(tester, () => [], repository: repository);
      repository.familyId = 'gia-dinh-khac';
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      expect(
        find.text('Món này chưa có công thức để thêm vào lịch ăn.'),
        findsWidgets,
      );
      expect(find.text(AssistantFailure.familyChangedMessage), findsNothing);
    });

    testWidgets('món tự do không công thức vẫn ghi được', (tester) async {
      final harness = await _open(
        tester,
        () => [_addMeal(recipeId: null, unsaved: true)],
      );
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      expect(find.text('Đã thêm vào lịch ăn.'), findsWidgets);
      expect(harness.mealPlanChanged, 1);
    });
  });

  group('AC-5 và AC-9: đổi gia đình khi chat đang mở', () {
    testWidgets('thao tác ghi ngay bị từ chối bằng câu đổi gia đình', (
      tester,
    ) async {
      final repository = _ScriptedRepository(() => [_updateTask()]);
      final harness = await _open(tester, () => [], repository: repository);
      repository.familyId = 'gia-dinh-khac';
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      expect(find.text(AssistantFailure.familyChangedMessage), findsWidgets);
      expect(harness.tasks.updated, isEmpty);
    });

    testWidgets('đổi gia đình lúc sheet việc nhà đang mở rồi bấm lưu', (
      tester,
    ) async {
      final repository = _ScriptedRepository(
        () => [
          AssistantActionView(
            kind: AssistantActionKind.createFamilyTask,
            meal: const MealSuggestionView(name: 'Dọn tủ lạnh'),
            title: 'Dọn tủ lạnh',
          ),
        ],
      );
      final harness = await _open(tester, () => [], repository: repository);

      await tester.tap(find.text('Tạo công việc'));
      await tester.pumpAndSettle();
      expect(find.byType(FamilyTaskSheet), findsOneWidget);

      repository.familyId = 'gia-dinh-khac';
      await tester.tap(find.text('Lưu công việc'));
      await tester.pumpAndSettle();

      expect(harness.tasks.created, isEmpty);
      expect(find.byType(FamilyTaskSheet), findsOneWidget);
      expect(
        find.text('Không thể lưu công việc. Bạn thử lại nhé.'),
        findsOneWidget,
      );

      // Đóng sheet mà không lưu: thẻ giữ nguyên trạng thái.
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(find.byType(FamilyTaskSheet), findsNothing);
      expect(find.text('Đã xong'), findsNothing);
      expect(find.text('Tạo công việc'), findsOneWidget);
    });

    testWidgets('đổi gia đình trước khi mở sheet đi chợ: báo lỗi, không mở', (
      tester,
    ) async {
      final repository = _ScriptedRepository(
        () => [
          AssistantActionView(
            kind: AssistantActionKind.createShoppingTask,
            meal: const MealSuggestionView(
              name: 'Canh chua',
              missing: ['me'],
            ),
          ),
        ],
      );
      await _open(tester, () => [], repository: repository);
      repository.familyId = 'gia-dinh-khac';
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();
      expect(find.byType(ShoppingTaskSheet), findsNothing);
      expect(find.text(AssistantFailure.familyChangedMessage), findsWidgets);
    });

    testWidgets('đổi gia đình lúc sheet công thức đang mở rồi bấm lưu', (
      tester,
    ) async {
      final repository = _ScriptedRepository(
        () => [
          AssistantActionView(
            kind: AssistantActionKind.createRecipe,
            meal: const MealSuggestionView(name: 'Trứng chiên'),
            recipeDraft: const AssistantRecipeDraft(
              name: 'Trứng chiên',
              steps: ['Chiên'],
            ),
          ),
        ],
      );
      final harness = await _open(tester, () => [], repository: repository);

      await tester.tap(find.text('Xem & lưu công thức'));
      await tester.pumpAndSettle();
      expect(find.byType(RecipeProposalSheet), findsOneWidget);

      repository.familyId = 'gia-dinh-khac';
      await tester.tap(find.widgetWithText(FilledButton, 'Lưu công thức'));
      await tester.pumpAndSettle();

      expect(harness.recipes.created, isEmpty);
      expect(find.byType(RecipeProposalSheet), findsOneWidget);
    });
  });
}
