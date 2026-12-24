import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../domain/consent_status.dart';
import '../assistant_consent_repository.dart';
import 'assistant_call_guard.dart';

/// Sự đồng ý chia sẻ dữ liệu với AI, qua `AssistantEndpoint`.
class ServerpodAssistantConsentRepository
    implements AssistantConsentRepository {
  const ServerpodAssistantConsentRepository({required this.client});

  final protocol.Client client;

  @override
  Future<ConsentStatus> getConsentStatus() => guardAssistantCall(() async {
    final view = await client.assistant.getConsentStatus();
    return consentStatusFromView(view);
  });

  @override
  Future<void> giveConsent(String recipientId) =>
      guardAssistantCall(() => client.assistant.giveConsent(recipientId));

  @override
  Future<void> revokeConsent() =>
      guardAssistantCall(() => client.assistant.revokeConsent());
}

/// Đổi kiểu của máy chủ sang kiểu domain.
ConsentStatus consentStatusFromView(protocol.AssistantConsentView view) =>
    ConsentStatus(
      granted: view.granted,
      recipient: AssistantRecipient(
        id: view.recipient.id,
        kind: switch (view.recipient.kind) {
          protocol.AiRecipientKind.gemini => AssistantRecipientKind.gemini,
          protocol.AiRecipientKind.openai => AssistantRecipientKind.openai,
          protocol.AiRecipientKind.custom => AssistantRecipientKind.custom,
        },
        host: view.recipient.host,
      ),
    );
