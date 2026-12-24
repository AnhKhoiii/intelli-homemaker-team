import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/consent_status.dart';
import 'package:intelli_homemaker_flutter/features/assistant/presentation/widgets/consent_card.dart';

Future<void> _pump(WidgetTester tester, AssistantRecipient recipient) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ConsentCard(
            recipient: recipient,
            onAccept: () {},
            onLater: () {},
          ),
        ),
      ),
    );

void main() {
  testWidgets('AC-1: Gemini card names Google Gemini', (tester) async {
    await _pump(tester, AssistantRecipient.gemini);

    expect(find.text('Dữ liệu gửi cho Google Gemini'), findsOneWidget);
    expect(find.textContaining('gói miễn phí của Gemini'), findsOneWidget);
  });

  testWidgets('AC-1: OpenAI card names OpenAI and its retention', (
    tester,
  ) async {
    await _pump(
      tester,
      const AssistantRecipient(
        id: 'openai',
        kind: AssistantRecipientKind.openai,
      ),
    );

    expect(find.text('Dữ liệu gửi cho OpenAI'), findsOneWidget);
    expect(find.textContaining('lưu tới 30 ngày'), findsOneWidget);
    expect(find.textContaining('Gemini'), findsNothing);
  });

  testWidgets('AC-1: custom card shows the host and the warning', (
    tester,
  ) async {
    await _pump(
      tester,
      const AssistantRecipient(
        id: 'custom:proxy.example.com',
        kind: AssistantRecipientKind.custom,
        host: 'proxy.example.com',
      ),
    );

    expect(
      find.text('Dữ liệu gửi cho máy chủ AI proxy.example.com'),
      findsOneWidget,
    );
    expect(find.textContaining('không biết máy chủ này'), findsOneWidget);
    expect(find.textContaining('Gemini'), findsNothing);
  });
}
