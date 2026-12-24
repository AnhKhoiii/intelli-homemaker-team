import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/assistant_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/serverpod_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_failure.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/quota_status.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/assistant_chat_screen.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/meal_suggestion_card.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/recipe_proposal_sheet.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/recipe_draft.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/recipe_ingredient.dart';

protocol.MealSuggestion _protocolMeal(
  String name, {
  protocol.UuidValue? recipeId,
}) => protocol.MealSuggestion(
  recipeId: recipeId,
  name: name,
  reason: '',
  useSoon: const [],
  have: const [],
  missing: const [],
  missingItems: const [],
);

class _RecipeMockRepository extends MockAssistantRepository {
  _RecipeMockRepository({
    this.actionsBuilder,
    this.suggestionsBuilder,
    this.quotaStatus,
  }) : super(consented: true);

  final List<AssistantActionView> Function()? actionsBuilder;
  final List<MealSuggestionView> Function()? suggestionsBuilder;
  final QuotaStatus? quotaStatus;
  final List<String> askedQuestions = [];

  @override
  Future<QuotaStatus> getQuota() async => quotaStatus ?? super.getQuota();

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) async {
    askedQuestions.add(question);
    return AssistantAnswer(
      text: 'Mình đã chuẩn bị đề xuất cho bạn.',
      conversationId: conversationId ?? 'conv-recipe',
      quota: quotaStatus,
      suggestions: suggestionsBuilder?.call() ?? const [],
      actions: actionsBuilder?.call() ?? const [],
    );
  }
}

Future<void> _openChatAndAsk(
  WidgetTester tester,
  _RecipeMockRepository repository, {
  Future<void> Function(RecipeDraft draft)? onCreateRecipe,
  Future<void> Function({
    required String recipeId,
    required RecipeProposalSubmit draft,
  })?
  onUpdateRecipe,
  Future<void> Function(String recipeId)? onDeleteRecipe,
}) async {
  tester.view.physicalSize = const Size(900, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: AssistantChatScreen(
        repository: repository,
        onGoToFamily: () {},
        familyName: 'Gia đình A',
        onCreateRecipe: onCreateRecipe,
        onUpdateRecipe: onUpdateRecipe,
        onDeleteRecipe: onDeleteRecipe,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'Gợi ý giúp mình');
  await tester.pump();
  await tester.tap(find.byTooltip('Gửi'));
  await tester.pumpAndSettle();
}

void main() {
  group('ServerpodAssistantRepository recipe action mapper', () {
    test(
      'maps createRecipe, updateRecipe, deleteRecipe and recipeDraft fields',
      () {
        final targetUuid = protocol.UuidValue.fromString(
          '018e0000-0000-7000-8000-000000000030',
        );
        final foodUuid = protocol.UuidValue.fromString(
          '018e0000-0000-7000-8000-000000000031',
        );
        final unitUuid = protocol.UuidValue.fromString(
          '018e0000-0000-7000-8000-000000000032',
        );

        final draftProposal = protocol.RecipeDraftProposal(
          name: 'Trứng chiên hành',
          description: 'Món nhanh gọn buổi sáng',
          mealType: 'breakfast',
          prepTimeMinutes: 10,
          servings: 2,
          ingredients: [
            protocol.FoodItemInstance(
              foodItem: protocol.FoodItem(id: foodUuid, name: 'Trứng gà'),
              quantity: 3,
              measuringUnit: protocol.MeasuringUnit(
                id: unitUuid,
                name: 'quả',
                baseUnitId: unitUuid,
                scaleFactor: 1,
              ),
            ),
          ],
          unmatchedIngredients: ['Hành lá'],
          steps: ['Đánh trứng', 'Chiên vàng'],
        );

        final createAction = ServerpodAssistantRepository.mapActionView(
          protocol.AssistantAction(
            type: protocol.AssistantActionType.createRecipe,
            meal: _protocolMeal('Trứng chiên hành'),
            date: '',
            recipeDraft: draftProposal,
          ),
        );
        expect(createAction, isNotNull);
        expect(createAction!.kind, AssistantActionKind.createRecipe);
        expect(createAction.recipeDraft, isNotNull);
        expect(createAction.recipeDraft!.name, 'Trứng chiên hành');
        expect(
          createAction.recipeDraft!.description,
          'Món nhanh gọn buổi sáng',
        );
        expect(createAction.recipeDraft!.mealType, 'breakfast');
        expect(createAction.recipeDraft!.prepTimeMinutes, 10);
        expect(createAction.recipeDraft!.servings, 2);
        expect(createAction.recipeDraft!.ingredients, hasLength(1));
        expect(
          createAction.recipeDraft!.ingredients.single.foodItemId,
          foodUuid.uuid,
        );
        expect(createAction.recipeDraft!.ingredients.single.unitName, 'quả');
        expect(createAction.recipeDraft!.unmatchedIngredients, ['Hành lá']);
        expect(createAction.recipeDraft!.steps, ['Đánh trứng', 'Chiên vàng']);

        final updateAction = ServerpodAssistantRepository.mapActionView(
          protocol.AssistantAction(
            type: protocol.AssistantActionType.updateRecipe,
            meal: _protocolMeal('Trứng chiên hành', recipeId: targetUuid),
            date: '',
            targetId: targetUuid,
            targetLabel: 'Trứng chiên cũ',
            recipeDraft: draftProposal,
          ),
        );
        expect(updateAction, isNotNull);
        expect(updateAction!.kind, AssistantActionKind.updateRecipe);
        expect(updateAction.targetId, targetUuid.uuid);
        expect(updateAction.targetLabel, 'Trứng chiên cũ');
        expect(updateAction.recipeDraft!.name, 'Trứng chiên hành');

        final deleteAction = ServerpodAssistantRepository.mapActionView(
          protocol.AssistantAction(
            type: protocol.AssistantActionType.deleteRecipe,
            meal: _protocolMeal('Trứng chiên cũ', recipeId: targetUuid),
            date: '',
            targetId: targetUuid,
            targetLabel: 'Trứng chiên cũ',
          ),
        );
        expect(deleteAction, isNotNull);
        expect(deleteAction!.kind, AssistantActionKind.deleteRecipe);
        expect(deleteAction.targetId, targetUuid.uuid);
        expect(deleteAction.targetLabel, 'Trứng chiên cũ');

        // Thiếu targetId hoặc recipeDraft -> trả về null để không hiện thẻ hỏng.
        expect(
          ServerpodAssistantRepository.mapActionView(
            protocol.AssistantAction(
              type: protocol.AssistantActionType.updateRecipe,
              meal: _protocolMeal('Thiếu draft'),
              date: '',
              targetId: targetUuid,
            ),
          ),
          isNull,
        );
        expect(
          ServerpodAssistantRepository.mapActionView(
            protocol.AssistantAction(
              type: protocol.AssistantActionType.deleteRecipe,
              meal: _protocolMeal('Thiếu targetId'),
              date: '',
            ),
          ),
          isNull,
        );
      },
    );
  });

  group('MealSuggestionCard Lưu công thức button', () {
    testWidgets(
      'shows Lưu công thức when recipeId == null and calls onSaveRecipe; hides it when recipeId != null',
      (tester) async {
        final savedSuggestions = <MealSuggestionView>[];
        final openedIds = <String>[];

        const unsaved = MealSuggestionView(
          name: 'Trứng chiên hành',
          reason: 'Nhanh gọn',
          have: ['Trứng gà'],
        );
        const saved = MealSuggestionView(
          recipeId: 'recipe-123',
          name: 'Canh chua cá',
          reason: 'Thanh mát',
          have: ['Cá'],
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Column(
                children: [
                  MealSuggestionCard(
                    suggestion: unsaved,
                    onOpenRecipe: openedIds.add,
                    onSaveRecipe: savedSuggestions.add,
                  ),
                  MealSuggestionCard(
                    suggestion: saved,
                    onOpenRecipe: openedIds.add,
                    onSaveRecipe: savedSuggestions.add,
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Lưu công thức'), findsOneWidget);
        expect(find.text('Xem công thức'), findsOneWidget);

        await tester.tap(find.text('Lưu công thức'));
        await tester.pump();
        expect(savedSuggestions, [unsaved]);

        await tester.tap(find.text('Xem công thức'));
        await tester.pump();
        expect(openedIds, ['recipe-123']);
      },
    );

    testWidgets(
      'tapping Lưu công thức in AssistantChatScreen sends draft prompt and respects quota lock',
      (tester) async {
        final repo = _RecipeMockRepository(
          suggestionsBuilder: () => const [
            MealSuggestionView(name: 'Đậu hũ sốt cà', have: ['Đậu hũ']),
          ],
        )..familyId = 'family-a';

        await _openChatAndAsk(tester, repo);
        expect(find.text('Lưu công thức'), findsOneWidget);

        await tester.tap(find.text('Lưu công thức'));
        await tester.pumpAndSettle();

        expect(repo.askedQuestions, [
          'Gợi ý giúp mình',
          'Tạo bản nháp công thức chi tiết để lưu món Đậu hũ sốt cà',
        ]);

        // Khi hết lượt hỏi, bấm Lưu công thức không gửi thêm request.
        final exhaustedRepo = _RecipeMockRepository(
          quotaStatus: const QuotaStatus(dailyLimit: 20, remaining: 0),
          suggestionsBuilder: () => const [
            MealSuggestionView(name: 'Canh cải', have: ['Cải']),
          ],
        )..familyId = 'family-a';

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: AssistantChatScreen(
              repository: exhaustedRepo,
              onGoToFamily: () {},
              familyName: 'Gia đình A',
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(exhaustedRepo.askedQuestions, isEmpty);
      },
    );
  });

  group('Recipe CRUD proposals & RecipeProposalSheet', () {
    testWidgets(
      'createRecipe opens RecipeProposalSheet with ingredients, unmatched warning, steps, scope choice and saves',
      (tester) async {
        final repo = _RecipeMockRepository(
          actionsBuilder: () => [
            AssistantActionView(
              kind: AssistantActionKind.createRecipe,
              meal: const MealSuggestionView(name: 'Trứng chiên hành'),
              recipeDraft: const AssistantRecipeDraft(
                name: 'Trứng chiên hành',
                description: 'Thơm ngon cho bữa sáng',
                mealType: 'breakfast',
                prepTimeMinutes: 10,
                servings: 2,
                ingredients: [
                  RecipeIngredient(
                    foodItemId: 'food-egg',
                    name: 'Trứng gà',
                    quantity: 3,
                    measuringUnitId: 'unit-qua',
                    unitName: 'quả',
                  ),
                ],
                unmatchedIngredients: ['Hành lá', 'Tiêu xay'],
                steps: ['Đập trứng vào tô', 'Chiên vàng hai mặt'],
              ),
            ),
          ],
        )..familyId = 'family-a';

        final createdDrafts = <RecipeDraft>[];
        await _openChatAndAsk(
          tester,
          repo,
          onCreateRecipe: (draft) async => createdDrafts.add(draft),
        );

        final reviewBtn = find.widgetWithText(
          FilledButton,
          'Xem & lưu công thức',
        );
        expect(reviewBtn, findsOneWidget);
        expect(tester.getSize(reviewBtn).height, greaterThanOrEqualTo(48));

        await tester.tap(reviewBtn);
        await tester.pumpAndSettle();

        expect(find.byType(RecipeProposalSheet), findsOneWidget);
        expect(find.text('Trứng chiên hành'), findsOneWidget);
        expect(find.text('Thơm ngon cho bữa sáng'), findsOneWidget);
        expect(find.textContaining('3 quả Trứng gà'), findsOneWidget);
        expect(find.textContaining('Hành lá, Tiêu xay'), findsOneWidget);
        expect(find.textContaining('Đập trứng vào tô'), findsOneWidget);
        expect(find.textContaining('Chiên vàng hai mặt'), findsOneWidget);
        expect(find.text('Của tôi'), findsOneWidget);
        expect(find.text('Gia đình'), findsOneWidget);
        expect(find.text('Chia sẻ công khai'), findsOneWidget);

        // Chỉnh tên món, chọn phạm vi Gia đình và bật Chia sẻ công khai.
        final nameField = find.widgetWithText(
          TextFormField,
          'Trứng chiên hành',
        );
        await tester.enterText(nameField, 'Trứng chiên hành đặc biệt');
        await tester.tap(find.text('Gia đình'));
        await tester.pump();
        await tester.tap(find.text('Chia sẻ công khai'));
        await tester.pump();

        final saveBtn = find.widgetWithText(FilledButton, 'Lưu công thức');
        expect(tester.getSize(saveBtn).height, greaterThanOrEqualTo(48));
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        expect(createdDrafts, hasLength(1));
        expect(createdDrafts.single.name, 'Trứng chiên hành đặc biệt');
        expect(createdDrafts.single.description, 'Thơm ngon cho bữa sáng');
        expect(createdDrafts.single.shareWithFamily, isTrue);
        expect(createdDrafts.single.isPublic, isTrue);
        expect(createdDrafts.single.structuredIngredients, hasLength(1));
        expect(
          createdDrafts.single.structuredIngredients.single.foodItemId,
          'food-egg',
        );
        expect(createdDrafts.single.instructions, [
          'Đập trứng vào tô',
          'Chiên vàng hai mặt',
        ]);
        expect(find.text('Đã xong'), findsOneWidget);
      },
    );

    testWidgets(
      'updateRecipe opens RecipeProposalSheet in edit mode and calls update handler',
      (tester) async {
        final repo = _RecipeMockRepository(
          actionsBuilder: () => [
            AssistantActionView(
              kind: AssistantActionKind.updateRecipe,
              meal: const MealSuggestionView(
                recipeId: 'recipe-99',
                name: 'Canh chua cá',
              ),
              targetId: 'recipe-99',
              targetLabel: 'Canh chua cá',
              recipeDraft: const AssistantRecipeDraft(
                name: 'Canh chua cá bông lau',
                description: 'Thêm bạc hà và giá đỗ',
                mealType: 'lunch',
                prepTimeMinutes: 25,
                servings: 4,
                ingredients: [
                  RecipeIngredient(
                    foodItemId: 'food-fish',
                    name: 'Cá bông lau',
                    quantity: 500,
                    measuringUnitId: 'unit-g',
                    unitName: 'g',
                  ),
                ],
                steps: ['Nấu nước dùng me', 'Thả cá vào đun sôi'],
              ),
            ),
          ],
        )..familyId = 'family-a';

        final updates = <({String recipeId, RecipeProposalSubmit draft})>[];
        await _openChatAndAsk(
          tester,
          repo,
          onUpdateRecipe: ({required recipeId, required draft}) async {
            updates.add((recipeId: recipeId, draft: draft));
          },
        );

        final editBtn = find.widgetWithText(FilledButton, 'Xem & lưu sửa');
        expect(editBtn, findsOneWidget);
        await tester.tap(editBtn);
        await tester.pumpAndSettle();

        expect(find.byType(RecipeProposalSheet), findsOneWidget);
        expect(find.text('Sửa công thức'), findsOneWidget);
        expect(find.text('Canh chua cá bông lau'), findsOneWidget);
        // Chế độ sửa không hiện bộ chọn phạm vi tạo mới.
        expect(find.text('Của tôi'), findsNothing);

        final saveChangesBtn = find.widgetWithText(
          FilledButton,
          'Lưu thay đổi',
        );
        expect(tester.getSize(saveChangesBtn).height, greaterThanOrEqualTo(48));
        await tester.tap(saveChangesBtn);
        await tester.pumpAndSettle();

        expect(updates, hasLength(1));
        expect(updates.single.recipeId, 'recipe-99');
        expect(updates.single.draft.name, 'Canh chua cá bông lau');
        expect(updates.single.draft.description, 'Thêm bạc hà và giá đỗ');
        expect(updates.single.draft.steps, [
          'Nấu nước dùng me',
          'Thả cá vào đun sôi',
        ]);
        expect(find.text('Đã xong'), findsOneWidget);
      },
    );

    testWidgets(
      'deleteRecipe shows red Xóa công thức button, opens AlertDialog; Hủy does not delete, Xóa deletes',
      (tester) async {
        final repo = _RecipeMockRepository(
          actionsBuilder: () => [
            AssistantActionView(
              kind: AssistantActionKind.deleteRecipe,
              meal: const MealSuggestionView(
                recipeId: 'recipe-del-1',
                name: 'Món thử nghiệm',
              ),
              targetId: 'recipe-del-1',
              targetLabel: 'Món thử nghiệm',
            ),
          ],
        )..familyId = 'family-a';

        final deletedIds = <String>[];
        await _openChatAndAsk(
          tester,
          repo,
          onDeleteRecipe: (id) async => deletedIds.add(id),
        );

        final deleteBtn = find.widgetWithText(FilledButton, 'Xóa công thức');
        expect(deleteBtn, findsOneWidget);
        final buttonStyle = tester.widget<FilledButton>(deleteBtn).style;
        expect(
          buttonStyle?.backgroundColor?.resolve({}),
          AppColors.danger,
        );
        expect(tester.getSize(deleteBtn).height, greaterThanOrEqualTo(48));

        // Bấm nút đỏ mở AlertDialog -> bấm Hủy không xóa.
        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);

        await tester.tap(find.text('Hủy'));
        await tester.pumpAndSettle();
        expect(deletedIds, isEmpty);

        // Bấm lại -> bấm Xóa mới gọi handler xóa.
        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Xóa'));
        await tester.pumpAndSettle();

        expect(deletedIds, ['recipe-del-1']);
        expect(find.text('Đã xong'), findsOneWidget);
      },
    );

    testWidgets(
      'RecipeProposalSheet validates non-empty recipe name before saving',
      (tester) async {
        var saveCalls = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: RecipeProposalSheet(
                draft: const AssistantRecipeDraft(name: 'Món mẫu'),
                onSave: (_) async => saveCalls++,
              ),
            ),
          ),
        );

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Món mẫu'),
          '   ',
        );
        final saveBtn = find.widgetWithText(FilledButton, 'Lưu công thức');
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        expect(find.text('Vui lòng nhập tên món'), findsOneWidget);
        expect(saveCalls, 0);
      },
    );
  });

  group('isFamilyCurrent guard for recipe CRUD', () {
    test(
      'refuses executing createRecipe, updateRecipe, deleteRecipe when activeFamilyId changed',
      () async {
        final repo = _RecipeMockRepository()..familyId = 'family-a';
        final controller = AssistantController(repository: repo);

        // Đổi gia đình đang chọn trong app.
        repo.familyId = 'family-b';

        final createRecipe = AssistantActionView(
          kind: AssistantActionKind.createRecipe,
          meal: const MealSuggestionView(name: 'Trứng chiên'),
          recipeDraft: const AssistantRecipeDraft(name: 'Trứng chiên'),
        );
        final updateRecipe = AssistantActionView(
          kind: AssistantActionKind.updateRecipe,
          meal: const MealSuggestionView(recipeId: 'r1', name: 'Phở'),
          targetId: 'r1',
          targetLabel: 'Phở',
          recipeDraft: const AssistantRecipeDraft(name: 'Phở bò'),
        );
        final deleteRecipe = AssistantActionView(
          kind: AssistantActionKind.deleteRecipe,
          meal: const MealSuggestionView(recipeId: 'r1', name: 'Phở'),
          targetId: 'r1',
          targetLabel: 'Phở',
        );

        var createCalled = false;
        final resCreate = await controller.confirmCreateRecipeAction(
          createRecipe,
          () async => createCalled = true,
        );

        var updateCalled = false;
        final resUpdate = await controller.confirmUpdateRecipeAction(
          updateRecipe,
          (_) async => updateCalled = true,
        );

        var deleteCalled = false;
        final resDelete = await controller.confirmDeleteRecipeAction(
          deleteRecipe,
          (_) async => deleteCalled = true,
        );

        expect(resCreate.done, isFalse);
        expect(resCreate.message, AssistantFailure.familyChangedMessage);
        expect(resUpdate.done, isFalse);
        expect(resUpdate.message, AssistantFailure.familyChangedMessage);
        expect(resDelete.done, isFalse);
        expect(resDelete.message, AssistantFailure.familyChangedMessage);

        expect(createCalled, isFalse);
        expect(updateCalled, isFalse);
        expect(deleteCalled, isFalse);
      },
    );
  });
}
