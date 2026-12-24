import 'package:flutter/foundation.dart';

import '../../application/action_proposal_controller.dart';
import '../../application/assistant_recipe_actions.dart';
import '../../application/assistant_task_actions.dart';
import '../../data/assistant_meal_plan_repository.dart';
import '../../domain/chat_message.dart';
import 'action_proposal_handler.dart';
import 'meal_plan_proposals.dart';
import 'recipe_proposals.dart';
import 'task_proposals.dart';

/// Danh sách các lớp xử lý đề xuất, mỗi loại đúng một lớp.
class ActionProposalRegistry {
  /// Trùng loại thì ném `ArgumentError`.
  ActionProposalRegistry(List<ActionProposalHandler> handlers) {
    for (final handler in handlers) {
      if (_byKind.containsKey(handler.kind)) {
        throw ArgumentError(
          'Loại đề xuất ${handler.kind.name} bị đăng ký hai lần.',
        );
      }
      _byKind[handler.kind] = handler;
    }
  }

  /// Đủ 10 loại hiện có.
  factory ActionProposalRegistry.standard({
    required ActionProposalController actions,
    required AssistantMealPlanRepository mealPlans,
    required AssistantTaskActions tasks,
    required AssistantRecipeActions recipes,
    required VoidCallback onMealPlanChanged,
  }) => ActionProposalRegistry([
    AddToMealPlanProposal(actions, onMealPlanChanged),
    UpdateMealPlanProposal(actions, mealPlans, onMealPlanChanged),
    DeleteMealPlanProposal(actions, mealPlans, onMealPlanChanged),
    CreateShoppingTaskProposal(actions, tasks),
    CreateFamilyTaskProposal(actions, tasks),
    UpdateTaskProposal(actions, tasks),
    DeleteTaskProposal(actions, tasks),
    CreateRecipeProposal(actions, recipes),
    UpdateRecipeProposal(actions, recipes),
    DeleteRecipeProposal(actions, recipes),
  ]);

  final Map<AssistantActionKind, ActionProposalHandler> _byKind = {};

  /// `null` khi loại chưa đăng ký, và thẻ không hiện.
  ActionProposalHandler? handlerFor(AssistantActionKind kind) => _byKind[kind];

  Iterable<AssistantActionKind> get kinds => _byKind.keys;
}
