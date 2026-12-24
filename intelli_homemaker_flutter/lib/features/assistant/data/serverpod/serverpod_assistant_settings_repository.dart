import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../assistant_settings_repository.dart';
import 'assistant_call_guard.dart';

/// Cài đặt trợ lý của từng người dùng, qua `AssistantEndpoint`.
class ServerpodAssistantSettingsRepository
    implements AssistantSettingsRepository {
  const ServerpodAssistantSettingsRepository({required this.client});

  final protocol.Client client;

  @override
  Future<bool> getAllowUnsavedMealPlan() => guardAssistantCall(() async {
    final result = await client.assistant.getSettings();
    return result.allowUnsavedMealPlan;
  });

  @override
  Future<bool> updateAllowUnsavedMealPlan(bool allow) =>
      guardAssistantCall(() async {
        final result = await client.assistant.updateSettings(allow);
        return result.allowUnsavedMealPlan;
      });
}
