import 'package:intelli_homemaker_flutter/features/assistant/application/action_proposal_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/assistant_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/fridge_proposal_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/assistant_repositories.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'serverpod_assistant_facade.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/fridge_proposal.dart';

/// Lấy gói sáu nhóm từ một Mock, bản Serverpod bọc trong test, hoặc chính gói.
AssistantRepositories bundleOf(Object repository) => switch (repository) {
  MockAssistantRepository r => r.asRepositories,
  ServerpodAssistantFacade r => r.asRepositories,
  AssistantRepositories r => r,
  _ => throw ArgumentError('Không đổi được ${repository.runtimeType}'),
};

/// Dựng `AssistantController` từ một Mock hoặc bản Serverpod trong test.
AssistantController assistantControllerFor(Object repository) {
  final bundle = bundleOf(repository);
  return AssistantController(
    consents: bundle.consents,
    chat: bundle.chat,
    conversations: bundle.conversations,
    activeFamilyId: bundle.activeFamilyId,
  );
}

/// Dựng `FridgeProposalController`. Không truyền [hasNewerProposal] thì coi
/// như không có thẻ nào mới hơn.
FridgeProposalController fridgeControllerFor(
  Object repository, {
  AssistantController? chat,
  void Function(String familyGroupId)? onFridgeChanged,
}) => FridgeProposalController(
  fridge: bundleOf(repository).fridge,
  hasNewerProposal: chat?.hasNewerProposal ?? (FridgeProposal _) => false,
  onFridgeChanged: onFridgeChanged,
);

/// Dựng `ActionProposalController` cho gia đình của [chat].
ActionProposalController actionControllerFor(
  Object repository,
  AssistantController chat,
) => ActionProposalController(
  mealPlans: bundleOf(repository).mealPlans,
  familyGroupId: chat.familyGroupId,
  isFamilyCurrent: () => chat.isFamilyCurrent,
);
