import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/action_proposal_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/actions/action_proposal_registry.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/action_proposal_card.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_type.dart';

import '../support/assistant_chat_harness.dart';

/// Đặc tả nội dung thẻ đề xuất của cả 10 loại (spec 0008, AC-5). Viết trên
/// code cũ, chỉ đổi cách dựng thẻ khi refactor, không đổi điều kiện kiểm.
final _now = DateTime(2026, 12, 15, 9);
final _tomorrow = DateTime(2026, 12, 16);

const _dish = MealSuggestionView(name: 'Canh chua');

Future<List<AssistantActionView>> _pump(
  WidgetTester tester,
  AssistantActionView action,
) async {
  final confirmed = <AssistantActionView>[];
  final handler = _registry.handlerFor(action.kind)!;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: SingleChildScrollView(
          child: ActionProposalCard(
            action: action,
            handler: handler,
            now: _now,
            onConfirm: confirmed.add,
          ),
        ),
      ),
    ),
  );
  return confirmed;
}

final _registry = ActionProposalRegistry.standard(
  actions: ActionProposalController(
    mealPlans: MockAssistantRepository(),
    familyGroupId: 'family-a',
    isFamilyCurrent: () => true,
  ),
  mealPlans: MockAssistantRepository(),
  tasks: FakeAssistantTaskActions(),
  recipes: FakeAssistantRecipeActions(),
  onMealPlanChanged: () {},
);

Finder _icon(IconData icon) => find.byIcon(icon);

void main() {
  group('Nội dung thẻ đề xuất', () {
    testWidgets('addToMealPlan: bữa tối ngày mai, nút Xác nhận', (
      tester,
    ) async {
      final confirmed = await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.addToMealPlan,
          meal: _dish,
          date: _tomorrow,
          mealType: MealType.dinner,
        ),
      );
      expect(
        find.text('Thêm "Canh chua" vào bữa tối ngày mai'),
        findsOneWidget,
      );
      expect(_icon(Icons.event_available_outlined), findsOneWidget);
      expect(find.text('Xác nhận'), findsOneWidget);
      expect(_icon(Icons.check), findsOneWidget);
      expect(find.text('Món tự do'), findsNothing);
      expect(find.text('Bữa phụ'), findsNothing);

      await tester.tap(find.text('Xác nhận'));
      await tester.pump();
      expect(confirmed, hasLength(1));
    });

    testWidgets('addToMealPlan: món tự do và bữa phụ có nhãn', (tester) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.addToMealPlan,
          meal: const MealSuggestionView(name: 'Sữa chua'),
          date: _now,
          mealType: MealType.snack,
          isUnsavedMeal: true,
        ),
      );
      expect(
        find.text('Thêm "Sữa chua" vào bữa phụ hôm nay'),
        findsOneWidget,
      );
      expect(find.text('Món tự do'), findsOneWidget);
      expect(find.text('Bữa phụ'), findsOneWidget);
    });

    testWidgets('updateMealPlan cả bữa: có nhãn đích và dòng Sang', (
      tester,
    ) async {
      final confirmed = await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.updateMealPlan,
          meal: const MealSuggestionView(name: 'Phở bò'),
          date: _tomorrow,
          mealType: MealType.dinner,
          targetId: 'entry-1',
          targetLabel: '15/12 - bữa trưa: Bún chả',
          isUnsavedMeal: true,
        ),
      );
      expect(
        find.text('Chuyển cả bữa: 15/12 - bữa trưa: Bún chả'),
        findsOneWidget,
      );
      expect(_icon(Icons.edit_calendar_outlined), findsOneWidget);
      expect(find.text('Sang: Bữa tối, ngày mai'), findsOneWidget);
      expect(find.text('Món tự do'), findsOneWidget);
      expect(find.text('Xác nhận sửa'), findsOneWidget);
      expect(_icon(Icons.edit_outlined), findsOneWidget);

      await tester.tap(find.text('Xác nhận sửa'));
      await tester.pump();
      expect(confirmed, hasLength(1));
    });

    testWidgets('updateMealPlan cả bữa: không có nhãn đích thì tiêu đề chung', (
      tester,
    ) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.updateMealPlan,
          meal: const MealSuggestionView(name: 'Phở bò'),
          date: _tomorrow,
          targetId: 'entry-1',
        ),
      );
      expect(find.text('Chuyển cả bữa'), findsOneWidget);
      expect(find.text('Sang: cùng bữa, ngày mai'), findsOneWidget);
    });

    testWidgets('AC-16 đổi món: Giữ nguyên rồi dòng Sang, ngày nào chưa đổi '
        'thì ghi cùng ngày', (tester) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.updateMealPlan,
          meal: const MealSuggestionView(name: 'Phở bò'),
          mealType: MealType.lunch,
          targetId: 'entry-1',
          targetDish: const MealDish(name: 'Canh chua'),
          newDish: const MealDish(name: 'Phở bò'),
          keptDishes: const ['Cá kho'],
        ),
      );
      expect(find.text('Đổi "Canh chua" thành "Phở bò"'), findsOneWidget);
      expect(find.text('Giữ nguyên: Cá kho'), findsOneWidget);
      expect(find.text('Sang: Bữa trưa, cùng ngày'), findsOneWidget);
    });

    testWidgets('AC-16 chuyển một món: dòng Sang và Giữ nguyên gộp một dòng', (
      tester,
    ) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.updateMealPlan,
          meal: const MealSuggestionView(name: 'Canh chua'),
          date: _tomorrow,
          mealType: MealType.dinner,
          targetId: 'entry-1',
          targetDish: const MealDish(name: 'Canh chua'),
          keptDishes: const ['Cá kho'],
        ),
      );
      expect(find.text('Chuyển "Canh chua"'), findsOneWidget);
      expect(
        find.text('Sang: Bữa tối, ngày mai. Giữ nguyên: Cá kho'),
        findsOneWidget,
      );
    });

    testWidgets('AC-16 thêm vào bữa trống: tiêu đề và dòng Sang', (
      tester,
    ) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.updateMealPlan,
          meal: const MealSuggestionView(name: 'Phở bò'),
          date: _tomorrow,
          mealType: MealType.dinner,
          targetId: 'entry-1',
          targetLabel: '15/12 - bữa trưa',
          newDish: const MealDish(name: 'Phở bò'),
        ),
      );
      expect(find.text('Thêm "Phở bò" vào 15/12 - bữa trưa'), findsOneWidget);
      expect(find.text('Sang: Bữa tối, ngày mai'), findsOneWidget);
    });

    testWidgets('AC-16 bỏ một món: tiêu đề và dòng Giữ nguyên', (
      tester,
    ) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.deleteMealPlan,
          meal: const MealSuggestionView(name: 'Canh chua'),
          targetId: 'entry-1',
          targetLabel: '15/12 - bữa trưa: Canh chua, Cá kho',
          targetDish: const MealDish(name: 'Canh chua'),
          keptDishes: const ['Cá kho'],
        ),
      );
      expect(
        find.text('Bỏ "Canh chua" khỏi 15/12 - bữa trưa: Canh chua, Cá kho'),
        findsOneWidget,
      );
      expect(find.text('Giữ nguyên: Cá kho'), findsOneWidget);
      expect(find.text('Bỏ món'), findsOneWidget);
    });

    testWidgets('deleteMealPlan: thẻ đỏ, hỏi lại trước khi xác nhận', (
      tester,
    ) async {
      final confirmed = await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.deleteMealPlan,
          meal: _dish,
          targetId: 'entry-1',
          targetLabel: '15/12 - bữa trưa: Bún chả',
        ),
      );
      expect(
        find.text('Xóa lịch ăn: 15/12 - bữa trưa: Bún chả'),
        findsOneWidget,
      );
      expect(_icon(Icons.event_busy_outlined), findsOneWidget);
      expect(find.text('Xóa lịch ăn'), findsOneWidget);
      expect(_icon(Icons.delete_outline), findsOneWidget);

      await tester.tap(find.text('Xóa lịch ăn'));
      await tester.pumpAndSettle();
      expect(find.text('Xóa lịch ăn?'), findsOneWidget);
      expect(
        find.text(
          'Bạn có chắc muốn xóa "15/12 - bữa trưa: Bún chả"? '
          'Hành động này không thể hoàn tác.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(confirmed, isEmpty);

      await tester.tap(find.text('Xóa lịch ăn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
      expect(confirmed, hasLength(1));
    });

    testWidgets('createShoppingTask: liệt kê đồ cần mua', (tester) async {
      final confirmed = await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.createShoppingTask,
          meal: const MealSuggestionView(
            name: 'Canh chua',
            missing: ['me', 'cà chua'],
          ),
          date: _tomorrow,
        ),
      );
      expect(
        find.text('Tạo việc đi chợ cho "Canh chua", hạn ngày mai'),
        findsOneWidget,
      );
      expect(_icon(Icons.shopping_cart_outlined), findsOneWidget);
      expect(find.text('Cần mua: me, cà chua'), findsOneWidget);
      expect(
        find.text('Bạn chọn người làm và hạn khi xác nhận.'),
        findsOneWidget,
      );
      expect(find.text('Xác nhận'), findsOneWidget);

      await tester.tap(find.text('Xác nhận'));
      await tester.pump();
      expect(confirmed, hasLength(1));
    });

    testWidgets('createShoppingTask: không hạn thì bỏ phần hạn', (
      tester,
    ) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.createShoppingTask,
          meal: _dish,
        ),
      );
      expect(find.text('Tạo việc đi chợ cho "Canh chua"'), findsOneWidget);
    });

    testWidgets('createFamilyTask: bỏ thẻ điều khiển, có mô tả', (
      tester,
    ) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.createFamilyTask,
          meal: _dish,
          title: 'Dọn bếp [PERSONAL]',
          description: 'Lau bếp và rửa chén',
          date: _tomorrow,
        ),
      );
      expect(find.textContaining('[PERSONAL]'), findsNothing);
      expect(
        find.text('Tạo công việc: "Dọn bếp", hạn ngày mai'),
        findsOneWidget,
      );
      expect(_icon(Icons.add_task_outlined), findsNWidgets(2));
      expect(find.text('Lau bếp và rửa chén'), findsOneWidget);
      expect(
        find.text('Bạn chọn người làm và chỉnh thông tin khi tạo.'),
        findsOneWidget,
      );
      expect(find.text('Tạo công việc'), findsOneWidget);
    });

    testWidgets('createFamilyTask: thiếu tên thì dùng tên món', (
      tester,
    ) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.createFamilyTask,
          meal: _dish,
        ),
      );
      expect(find.text('Tạo công việc: "Canh chua"'), findsOneWidget);
    });

    testWidgets('updateTask: hoàn thành, tên mới, mô tả và hạn mới', (
      tester,
    ) async {
      final confirmed = await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.updateTask,
          meal: _dish,
          targetId: 'task-1',
          targetLabel: 'Mua rau',
          title: 'Mua rau muống',
          description: 'Mua ở chợ gần nhà',
          isCompleted: true,
          date: _tomorrow,
        ),
      );
      expect(find.text('Cập nhật công việc: "Mua rau"'), findsOneWidget);
      expect(_icon(Icons.edit_note_outlined), findsOneWidget);
      expect(find.text('Đánh dấu hoàn thành'), findsOneWidget);
      expect(find.text('Tên mới: Mua rau muống'), findsOneWidget);
      expect(find.text('Mô tả: Mua ở chợ gần nhà'), findsOneWidget);
      expect(find.text('Hạn mới: ngày mai'), findsOneWidget);
      expect(find.text('Xác nhận'), findsOneWidget);

      await tester.tap(find.text('Xác nhận'));
      await tester.pump();
      expect(confirmed, hasLength(1));
    });

    testWidgets('updateTask: mở lại, không đổi tên thì không có dòng Tên mới', (
      tester,
    ) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.updateTask,
          meal: _dish,
          targetId: 'task-1',
          targetLabel: 'Mua rau',
          title: 'Mua rau',
          isCompleted: false,
        ),
      );
      expect(find.text('Mở lại công việc'), findsOneWidget);
      expect(find.textContaining('Tên mới'), findsNothing);
      expect(find.textContaining('Hạn mới'), findsNothing);
    });

    testWidgets('deleteTask: thẻ đỏ, tên đích lấy từ tiêu đề đã bỏ thẻ', (
      tester,
    ) async {
      final confirmed = await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.deleteTask,
          meal: _dish,
          targetId: 'task-1',
          title: 'Mua rau [DONE]',
        ),
      );
      expect(find.text('Xóa công việc: "Mua rau"'), findsOneWidget);
      expect(find.text('Xóa công việc'), findsOneWidget);

      await tester.tap(find.text('Xóa công việc'));
      await tester.pumpAndSettle();
      expect(find.text('Xóa công việc?'), findsOneWidget);
      expect(
        find.text(
          'Bạn có chắc muốn xóa "Mua rau"? Hành động này không thể hoàn tác.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
      expect(confirmed, hasLength(1));
    });

    testWidgets('createRecipe: đếm nguyên liệu và bước', (tester) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.createRecipe,
          meal: _dish,
          recipeDraft: const AssistantRecipeDraft(
            name: 'Canh chua cá',
            unmatchedIngredients: ['me', 'dọc mùng'],
            steps: ['Nấu', 'Nêm'],
          ),
        ),
      );
      expect(find.text('Lưu công thức mới: "Canh chua cá"'), findsOneWidget);
      expect(_icon(Icons.bookmark_add_outlined), findsNWidgets(2));
      expect(find.text('2 nguyên liệu • 2 bước'), findsOneWidget);
      expect(
        find.text('2 nguyên liệu chưa có trong danh mục'),
        findsOneWidget,
      );
      expect(find.text('Xem & lưu công thức'), findsOneWidget);
    });

    testWidgets('createRecipe: không có bản nháp thì dùng tên món', (
      tester,
    ) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.createRecipe,
          meal: _dish,
        ),
      );
      expect(find.text('Lưu công thức mới: "Canh chua"'), findsOneWidget);
      expect(find.textContaining('nguyên liệu'), findsNothing);
    });

    testWidgets('updateRecipe: nút Xem & lưu sửa', (tester) async {
      await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.updateRecipe,
          meal: _dish,
          targetId: 'recipe-1',
          targetLabel: 'Canh chua cũ',
          recipeDraft: const AssistantRecipeDraft(
            name: 'Canh chua mới',
            steps: ['Nấu'],
          ),
        ),
      );
      expect(find.text('Cập nhật công thức: "Canh chua cũ"'), findsOneWidget);
      expect(_icon(Icons.menu_book_outlined), findsOneWidget);
      expect(find.text('0 nguyên liệu • 1 bước'), findsOneWidget);
      expect(find.text('Xem & lưu sửa'), findsOneWidget);
      expect(_icon(Icons.edit_outlined), findsOneWidget);
    });

    testWidgets('deleteRecipe: thẻ đỏ, hỏi lại trước khi xác nhận', (
      tester,
    ) async {
      final confirmed = await _pump(
        tester,
        AssistantActionView(
          kind: AssistantActionKind.deleteRecipe,
          meal: _dish,
          targetId: 'recipe-1',
          targetLabel: 'Canh chua cũ',
        ),
      );
      expect(find.text('Xóa công thức: "Canh chua cũ"'), findsOneWidget);
      expect(find.text('Xóa công thức'), findsOneWidget);

      await tester.tap(find.text('Xóa công thức'));
      await tester.pumpAndSettle();
      expect(find.text('Xóa công thức?'), findsOneWidget);
      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
      expect(confirmed, hasLength(1));
    });

    testWidgets('trạng thái working, done, failed', (tester) async {
      final action = AssistantActionView(
        kind: AssistantActionKind.updateTask,
        meal: _dish,
        targetId: 'task-1',
        targetLabel: 'Mua rau',
      );

      action
        ..status = ActionStatus.working
        ..note = 'không hiện';
      await _pump(tester, action);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('không hiện'), findsNothing);
      expect(find.text('Xác nhận'), findsNothing);

      action
        ..status = ActionStatus.done
        ..note = 'Đã cập nhật công việc.';
      await _pump(tester, action);
      expect(find.text('Đã xong'), findsOneWidget);
      expect(find.text('Đã cập nhật công việc.'), findsOneWidget);

      action
        ..status = ActionStatus.failed
        ..note = 'Chưa cập nhật được công việc. Bạn thử lại nhé.';
      final confirmed = await _pump(tester, action);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(_icon(Icons.refresh), findsOneWidget);
      expect(
        find.text('Chưa cập nhật được công việc. Bạn thử lại nhé.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      expect(confirmed, hasLength(1));
    });
  });
}
