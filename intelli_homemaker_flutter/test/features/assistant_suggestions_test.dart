import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/open_suggested_recipe.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/assistant_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/assistant_chat_screen.dart';
import 'package:intelli_homemaker_flutter/features/settings/application/recipes_controller.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/meal_recipe_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/recipe.dart';

class _Repository extends MockAssistantRepository {
  _Repository() : super(consented: true);

  String? lastConversationId;

  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) async {
    lastConversationId = conversationId;
    return AssistantAnswer(
      text: 'Bạn thử hai món này.',
      allergyApplied: true,
      conversationId: conversationId ?? 'conv-s1',
      suggestions: const [
        MealSuggestionView(
          recipeId: 'r1',
          name: 'Canh chua',
          useSoon: ['Cá'],
          have: ['Cá'],
        ),
        MealSuggestionView(name: 'Trứng chiên', missing: ['Trứng']),
      ],
    );
  }
}

/// Công thức đã bị xóa hoặc không còn quyền xem.
class _GoneRecipes implements MealRecipeRepository {
  final List<String> asked = [];

  @override
  Future<Recipe?> getRecipe(String id) async {
    asked.add(id);
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'keeps cards on the reply and passes conversationId on follow-up',
    () async {
      final repository = _Repository();
      final controller = AssistantController(repository: repository);

      await controller.send('nấu gì');
      await controller.send('còn món khác không');

      expect(controller.messages[1].suggestions, hasLength(2));
      expect(controller.messages[1].allergyApplied, isTrue);
      expect(repository.lastConversationId, 'conv-s1');
    },
  );

  testWidgets('shows cards, the allergy note and opens a recipe', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: AssistantChatScreen(
          repository: _Repository(),
          onGoToFamily: () {},
          onOpenRecipe: (_, id) async => opened.add(id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Hôm nay nấu gì?');
    await tester.pump();
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();

    expect(find.text('Canh chua'), findsOneWidget);
    expect(find.textContaining('Dùng sớm: '), findsOneWidget);
    expect(find.textContaining('Không thiếu gì'), findsOneWidget);
    expect(find.textContaining('Còn thiếu: Trứng'), findsOneWidget);
    expect(find.text('Chưa có công thức trong app'), findsOneWidget);
    expect(find.textContaining('Đã tránh nguyên liệu'), findsOneWidget);

    await tester.tap(find.text('Xem công thức'));
    await tester.pump();
    expect(opened, ['r1']);
  });

  testWidgets('says so when the recipe can no longer be read', (tester) async {
    final recipes = _GoneRecipes();
    final controller = RecipesController(
      repository: MockSettingsRepository(),
      mealRecipeRepository: recipes,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => openSuggestedRecipe(context, controller, 'r1'),
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();

    expect(recipes.asked, ['r1']);
    expect(find.text('Công thức này không còn xem được.'), findsOneWidget);
  });
}
