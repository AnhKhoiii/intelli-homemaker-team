import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'package:intelli_homemaker_flutter/app/app_shell.dart';
import 'package:intelli_homemaker_flutter/client.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/serverpod/serverpod_assistant_chat_repository.dart';
import 'package:intelli_homemaker_flutter/features/family/data/serverpod_family_repository.dart';
import 'package:intelli_homemaker_flutter/features/fridge/data/serverpod_fridge_repository.dart';
import 'package:intelli_homemaker_flutter/main.dart';

class _RetryableAuthClient extends ChangeNotifier implements AuthClient {
  bool _ready = false;
  bool _authenticated = false;

  @override
  bool get isAuthenticated => _authenticated;

  @override
  bool get isClientReady => _ready;

  @override
  Listenable get authInfoListenable => this;

  @override
  Future<void> login({required String email, required String password}) async {
    _authenticated = true;
    notifyListeners();
  }

  @override
  Future<bool> signOutDevice() async {
    _authenticated = false;
    notifyListeners();
    return true;
  }

  @override
  Future<void> retryInitialization() async {
    setClientForTesting(Client('http://localhost:8080/'));
    _ready = true;
    _authenticated = true;
  }
}

void main() {
  testWidgets(
    'retry after failed client init wires Serverpod repositories instead of mocks and caches them',
    (tester) async {
      final previousAuth = defaultAuthClient;
      addTearDown(() {
        defaultAuthClient = previousAuth;
        setClientReadyForTesting(false);
      });

      setClientReadyForTesting(false);
      final fakeAuth = _RetryableAuthClient();
      defaultAuthClient = fakeAuth;

      await tester.pumpWidget(const MyApp());
      await tester.pump();

      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.byType(AppShell), findsNothing);

      await tester.tap(find.text('Thử lại'));
      await tester.pump();

      final shellFinder = find.byType(AppShell);
      expect(shellFinder, findsOneWidget);

      final firstShell = tester.widget<AppShell>(shellFinder);
      expect(firstShell.familyRepository, isA<ServerpodFamilyRepository>());
      expect(firstShell.fridgeRepository, isA<ServerpodFridgeRepository>());
      expect(
        firstShell.assistant?.chat,
        isA<ServerpodAssistantChatRepository>(),
      );

      // Rebuilding MyApp must reuse the same repository instances.
      await tester.pumpWidget(const MyApp());
      await tester.pump();

      final secondShell = tester.widget<AppShell>(shellFinder);
      expect(
        identical(secondShell.familyRepository, firstShell.familyRepository),
        isTrue,
      );
      expect(
        identical(secondShell.fridgeRepository, firstShell.fridgeRepository),
        isTrue,
      );
    },
  );
}
