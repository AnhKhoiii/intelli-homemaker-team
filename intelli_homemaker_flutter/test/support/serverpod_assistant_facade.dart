import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;
import 'package:intelli_homemaker_flutter/features/assistant/data/assistant_repositories.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/serverpod/serverpod_assistant_repositories.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/consent_status.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/fridge_proposal.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/quota_status.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_type.dart';

/// Chỉ dùng trong test: một đối tượng đủ sáu nhóm, chuyển lời gọi sang các lớp
/// Serverpod thật. Để các test cũ vẫn dựng một repository duy nhất.
class ServerpodAssistantFacade
    implements
        AssistantConsentRepository,
        AssistantChatRepository,
        AssistantConversationRepository,
        AssistantFridgeRepository,
        AssistantMealPlanRepository,
        AssistantSettingsRepository {
  ServerpodAssistantFacade({
    required protocol.Client client,
    protocol.UuidValue? Function()? activeFamilyGroupIdProvider,
  }) : _provider = activeFamilyGroupIdProvider ?? (() => null),
       _r = serverpodAssistantRepositories(
         client: client,
         activeFamilyGroupIdProvider:
             activeFamilyGroupIdProvider ?? (() => null),
       );

  final protocol.UuidValue? Function() _provider;
  final AssistantRepositories _r;

  bool get hasActiveFamily => _provider() != null;
  String? get activeFamilyId => _provider()?.uuid;

  AssistantRepositories get asRepositories => _r;

  @override
  Future<ConsentStatus> getConsentStatus() => _r.consents.getConsentStatus();
  @override
  Future<void> giveConsent(String recipientId) =>
      _r.consents.giveConsent(recipientId);
  @override
  Future<void> revokeConsent() => _r.consents.revokeConsent();
  @override
  Future<QuotaStatus> getQuota() => _r.chat.getQuota();
  @override
  Future<AssistantAnswer> ask({
    String? conversationId,
    required String question,
    List<String> recentRecipeIds = const [],
  }) => _r.chat.ask(
    conversationId: conversationId,
    question: question,
    recentRecipeIds: recentRecipeIds,
  );
  @override
  Future<List<ConversationSummary>> listConversations() =>
      _r.conversations.listConversations();
  @override
  Future<ConversationDetail> loadConversation(String id) =>
      _r.conversations.loadConversation(id);
  @override
  Future<void> deleteConversation(String id) =>
      _r.conversations.deleteConversation(id);
  @override
  Future<List<FridgeFood>> searchFoods(String query) =>
      _r.fridge.searchFoods(query);
  @override
  Future<FridgeApplyResult> applyFridgeChanges(FridgeProposal proposal) =>
      _r.fridge.applyFridgeChanges(proposal);
  @override
  Future<MealPlanAddResult> addRecipeToMealPlan({
    required String familyGroupId,
    String? recipeId,
    required String recipeName,
    required DateTime date,
    required MealType mealType,
  }) => _r.mealPlans.addRecipeToMealPlan(
    familyGroupId: familyGroupId,
    recipeId: recipeId,
    recipeName: recipeName,
    date: date,
    mealType: mealType,
  );
  @override
  Future<bool> changeMeal({
    required String familyGroupId,
    required String entryId,
    MealDish? dish,
    MealDish? newDish,
    DateTime? date,
    MealType? mealType,
  }) => _r.mealPlans.changeMeal(
    familyGroupId: familyGroupId,
    entryId: entryId,
    dish: dish,
    newDish: newDish,
    date: date,
    mealType: mealType,
  );

  @override
  Future<void> removeDish({
    required String familyGroupId,
    required String entryId,
    required MealDish dish,
  }) => _r.mealPlans.removeDish(
    familyGroupId: familyGroupId,
    entryId: entryId,
    dish: dish,
  );
  @override
  Future<void> deleteMealPlanEntry({
    required String familyGroupId,
    required String entryId,
  }) => _r.mealPlans.deleteMealPlanEntry(
    familyGroupId: familyGroupId,
    entryId: entryId,
  );
  @override
  Future<bool> getAllowUnsavedMealPlan() =>
      _r.settings.getAllowUnsavedMealPlan();
  @override
  Future<bool> updateAllowUnsavedMealPlan(bool allow) =>
      _r.settings.updateAllowUnsavedMealPlan(allow);
}
