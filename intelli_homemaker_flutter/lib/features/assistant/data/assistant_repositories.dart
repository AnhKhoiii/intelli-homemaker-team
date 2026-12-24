import 'assistant_chat_repository.dart';
import 'assistant_consent_repository.dart';
import 'assistant_conversation_repository.dart';
import 'assistant_fridge_repository.dart';
import 'assistant_meal_plan_repository.dart';
import 'assistant_settings_repository.dart';

export 'assistant_chat_repository.dart';
export 'assistant_consent_repository.dart';
export 'assistant_conversation_repository.dart';
export 'assistant_fridge_repository.dart';
export 'assistant_meal_plan_repository.dart';
export 'assistant_settings_repository.dart';

/// Gói nối sáu nhóm dữ liệu của trợ lý. Dừng ở `AppShell`, không màn nào
/// nhận cả gói.
class AssistantRepositories {
  const AssistantRepositories({
    required this.consents,
    required this.chat,
    required this.conversations,
    required this.fridge,
    required this.mealPlans,
    required this.settings,
    required this.activeFamilyId,
  });

  final AssistantConsentRepository consents;
  final AssistantChatRepository chat;
  final AssistantConversationRepository conversations;
  final AssistantFridgeRepository fridge;
  final AssistantMealPlanRepository mealPlans;
  final AssistantSettingsRepository settings;

  /// Id gia đình đang chọn trong app, `null` khi chưa chọn. Đây là trạng thái
  /// của app, không phải dữ liệu của trợ lý.
  final String? Function() activeFamilyId;
}
