import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../assistant_repositories.dart';
import 'serverpod_assistant_chat_repository.dart';
import 'serverpod_assistant_consent_repository.dart';
import 'serverpod_assistant_conversation_repository.dart';
import 'serverpod_assistant_fridge_repository.dart';
import 'serverpod_assistant_meal_plan_repository.dart';
import 'serverpod_assistant_settings_repository.dart';

/// Dựng đủ sáu nhóm dữ liệu trợ lý từ một Serverpod [client].
AssistantRepositories serverpodAssistantRepositories({
  required protocol.Client client,
  required protocol.UuidValue? Function() activeFamilyGroupIdProvider,
}) => AssistantRepositories(
  consents: ServerpodAssistantConsentRepository(client: client),
  chat: ServerpodAssistantChatRepository(
    client: client,
    activeFamilyGroupIdProvider: activeFamilyGroupIdProvider,
  ),
  conversations: ServerpodAssistantConversationRepository(
    client: client,
    activeFamilyGroupIdProvider: activeFamilyGroupIdProvider,
  ),
  fridge: ServerpodAssistantFridgeRepository(client: client),
  mealPlans: ServerpodAssistantMealPlanRepository(client: client),
  settings: ServerpodAssistantSettingsRepository(client: client),
  activeFamilyId: () => activeFamilyGroupIdProvider()?.uuid,
);
