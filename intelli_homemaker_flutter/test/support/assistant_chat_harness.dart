import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/assistant_recipe_actions.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/assistant_task_actions.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/recipe_proposal_submit.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/assistant_chat_screen.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/meal_suggestion_card.dart';
import 'package:intelli_homemaker_flutter/features/recipes/domain/recipe_draft.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_assignee.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_draft.dart';
import 'assistant_controllers.dart';

/// Ghi lại các lần ghi công việc từ chat.
class FakeAssistantTaskActions implements AssistantTaskActions {
  final List<TaskDraft> created = [];
  final List<
    ({
      String taskId,
      String? title,
      String? description,
      DateTime? dueDate,
      bool? isCompleted,
    })
  >
  updated = [];
  final List<String> deleted = [];
  List<TaskAssignee> assignees = const [];

  /// Đặt khác `null` để lần ghi kế tiếp ném lỗi này.
  Object? error;

  @override
  Future<void> create(TaskDraft draft) async {
    _throwIfNeeded();
    created.add(draft);
  }

  @override
  Future<void> update({
    required String taskId,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  }) async {
    _throwIfNeeded();
    updated.add((
      taskId: taskId,
      title: title,
      description: description,
      dueDate: dueDate,
      isCompleted: isCompleted,
    ));
  }

  @override
  Future<void> delete(String taskId) async {
    _throwIfNeeded();
    deleted.add(taskId);
  }

  @override
  Future<List<TaskAssignee>> loadAssignees() async => assignees;

  void _throwIfNeeded() {
    final failure = error;
    if (failure != null) throw failure;
  }
}

/// Ghi lại các lần ghi công thức từ chat.
class FakeAssistantRecipeActions implements AssistantRecipeActions {
  final List<RecipeDraft> created = [];
  final List<({String recipeId, RecipeProposalSubmit changes})> updated = [];
  final List<String> deleted = [];

  Object? error;

  @override
  Future<void> create(RecipeDraft draft) async {
    _throwIfNeeded();
    created.add(draft);
  }

  @override
  Future<void> update(String recipeId, RecipeProposalSubmit changes) async {
    _throwIfNeeded();
    updated.add((recipeId: recipeId, changes: changes));
  }

  @override
  Future<void> delete(String recipeId) async {
    _throwIfNeeded();
    deleted.add(recipeId);
  }

  void _throwIfNeeded() {
    final failure = error;
    if (failure != null) throw failure;
  }
}

/// Cài `AssistantTaskActions` bằng các hàm tùy chọn. Hàm nào không truyền mà
/// bị gọi thì ném `StateError`, như một ghi dữ liệu thất bại.
class CallbackTaskActions implements AssistantTaskActions {
  CallbackTaskActions({
    this.onCreate,
    this.onUpdate,
    this.onDelete,
    this.onLoadAssignees,
  });

  final Future<void> Function(TaskDraft draft)? onCreate;
  final Future<void> Function({
    required String taskId,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  })?
  onUpdate;
  final Future<void> Function(String taskId)? onDelete;
  final Future<List<TaskAssignee>> Function()? onLoadAssignees;

  @override
  Future<void> create(TaskDraft draft) =>
      (onCreate ?? (_) => throw StateError('create chưa nối'))(draft);

  @override
  Future<void> update({
    required String taskId,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    final handler = onUpdate;
    if (handler == null) throw StateError('update chưa nối');
    return handler(
      taskId: taskId,
      title: title,
      description: description,
      dueDate: dueDate,
      isCompleted: isCompleted,
    );
  }

  @override
  Future<void> delete(String taskId) =>
      (onDelete ?? (_) => throw StateError('delete chưa nối'))(taskId);

  @override
  Future<List<TaskAssignee>> loadAssignees() async =>
      await onLoadAssignees?.call() ?? const [];
}

/// Cài `AssistantRecipeActions` bằng các hàm tùy chọn.
class CallbackRecipeActions implements AssistantRecipeActions {
  CallbackRecipeActions({this.onCreate, this.onUpdate, this.onDelete});

  final Future<void> Function(RecipeDraft draft)? onCreate;
  final Future<void> Function({
    required String recipeId,
    required RecipeProposalSubmit draft,
  })?
  onUpdate;
  final Future<void> Function(String recipeId)? onDelete;

  @override
  Future<void> create(RecipeDraft draft) =>
      (onCreate ?? (_) => throw StateError('create chưa nối'))(draft);

  @override
  Future<void> update(String recipeId, RecipeProposalSubmit changes) {
    final handler = onUpdate;
    if (handler == null) throw StateError('update chưa nối');
    return handler(recipeId: recipeId, draft: changes);
  }

  @override
  Future<void> delete(String recipeId) =>
      (onDelete ?? (_) => throw StateError('delete chưa nối'))(recipeId);
}

/// Dựng `AssistantChatScreen` từ một Mock hoặc bản Serverpod trong test. Đây là nơi
/// duy nhất gọi constructor của màn chat, nên đổi constructor chỉ sửa ở đây.
/// Hàm nào không truyền thì dùng bản mặc định an toàn.
Widget buildAssistantChat({
  required Object repository,
  VoidCallback? onGoToFamily,
  String? familyName,
  VoidCallback? onMealPlanChanged,
  VoidCallback? onOpenFridge,
  void Function(String familyGroupId)? onFridgeChanged,
  Future<void> Function(BuildContext context, String recipeId)? onOpenRecipe,
  AssistantTaskActions? tasks,
  AssistantRecipeActions? recipes,
  Future<void> Function(TaskDraft draft)? onCreateTask,
  Future<void> Function({
    required String taskId,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  })?
  onUpdateTask,
  Future<void> Function(String taskId)? onDeleteTask,
  Future<List<TaskAssignee>> Function()? onLoadAssignees,
  Future<void> Function(RecipeDraft draft)? onCreateRecipe,
  Future<void> Function({
    required String recipeId,
    required RecipeProposalSubmit draft,
  })?
  onUpdateRecipe,
  Future<void> Function(String recipeId)? onDeleteRecipe,
}) {
  final bundle = bundleOf(repository);
  return AssistantChatScreen(
    consents: bundle.consents,
    chat: bundle.chat,
    conversations: bundle.conversations,
    fridge: bundle.fridge,
    mealPlans: bundle.mealPlans,
    activeFamilyId: bundle.activeFamilyId,
    tasks:
        tasks ??
        CallbackTaskActions(
          onCreate: onCreateTask,
          onUpdate: onUpdateTask,
          onDelete: onDeleteTask,
          onLoadAssignees: onLoadAssignees,
        ),
    recipes:
        recipes ??
        CallbackRecipeActions(
          onCreate: onCreateRecipe,
          onUpdate: onUpdateRecipe,
          onDelete: onDeleteRecipe,
        ),
    onOpenRecipe:
        onOpenRecipe ??
        (context, _) async {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(
            const SnackBar(content: Text(recipeUnavailableMessage)),
          );
        },
    onOpenFridge: onOpenFridge ?? () {},
    onGoToFamily: onGoToFamily ?? () {},
    onFridgeChanged: onFridgeChanged ?? (_) {},
    onMealPlanChanged: onMealPlanChanged ?? () {},
    familyName: familyName,
  );
}

/// Dựng một `BuildContext` có `Scaffold` để gọi `handler.confirm` trực tiếp.
Future<BuildContext> pumpChatContext(WidgetTester tester) async {
  late BuildContext context;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  return context;
}

/// Mọi thứ test cần để điều khiển một màn chat.
class AssistantChatHarness {
  AssistantChatHarness({
    MockAssistantRepository? repository,
    FakeAssistantTaskActions? tasks,
    FakeAssistantRecipeActions? recipes,
  }) : repository = repository ?? MockAssistantRepository(consented: true),
       tasks = tasks ?? FakeAssistantTaskActions(),
       recipes = recipes ?? FakeAssistantRecipeActions();

  final MockAssistantRepository repository;
  final FakeAssistantTaskActions tasks;
  final FakeAssistantRecipeActions recipes;

  int mealPlanChanged = 0;
  final List<String> fridgeChanged = [];

  /// Dựng màn chat. Đây là nơi duy nhất gọi constructor của
  /// `AssistantChatScreen`, nên đổi constructor chỉ sửa ở đây.
  Future<void> pump(
    WidgetTester tester, {
    String familyName = 'Gia đình A',
  }) async {
    tester.view.physicalSize = const Size(900, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: buildAssistantChat(
          repository: repository,
          familyName: familyName,
          onMealPlanChanged: () => mealPlanChanged++,
          onFridgeChanged: fridgeChanged.add,
          tasks: tasks,
          recipes: recipes,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Gõ [text] rồi bấm gửi.
  Future<void> ask(WidgetTester tester, [String text = 'Giúp mình nhé']) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();
  }
}
