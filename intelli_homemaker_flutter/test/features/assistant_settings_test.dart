import 'package:intelli_homemaker_flutter/client.dart' show OfflineAuthClient;
import 'package:intelli_homemaker_flutter/features/auth/data/auth_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/account_repository.dart';
import 'package:intelli_homemaker_flutter/shared/data/image_repository.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/app/app_theme.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/application/settings_controller.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/presentation/settings_screen.dart';
import '../support/assistant_chat_harness.dart';

class _TrackingAssistantRepository extends MockAssistantRepository {
  _TrackingAssistantRepository({super.consented = false});

  final List<bool> updateCalls = [];
  bool throwOnUpdate = false;
  Completer<bool>? loadCompleter;
  Completer<bool>? updateCompleter;

  @override
  Future<bool> getAllowUnsavedMealPlan() {
    if (loadCompleter != null) return loadCompleter!.future;
    return super.getAllowUnsavedMealPlan();
  }

  @override
  Future<bool> updateAllowUnsavedMealPlan(bool allow) async {
    updateCalls.add(allow);
    if (updateCompleter != null) return updateCompleter!.future;
    if (throwOnUpdate) throw Exception('network error');
    return super.updateAllowUnsavedMealPlan(allow);
  }
}

Widget _wrapSettings({
  required SettingsController settingsController,
  required _TrackingAssistantRepository assistantRepository,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: SettingsScreen(
      accountRepository: MockAccountRepository(),
      imageRepository: const OfflineImageRepository(),
      authRepository: const OfflineAuthRepository(),
      authClient: const OfflineAuthClient(),
      settingsController: settingsController,
      assistantSettings: assistantRepository,
    ),
  );
}

void main() {
  group('SettingsScreen AI settings', () {
    late SettingsController settingsController;
    late _TrackingAssistantRepository assistantRepository;

    setUp(() {
      settingsController = SettingsController(
        repository: MockSettingsRepository(),
      );
      assistantRepository = _TrackingAssistantRepository();
    });

    tearDown(() {
      settingsController.dispose();
    });

    testWidgets(
      'displays Trợ lý AI group and switch defaulting to false',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await settingsController.load();
        await tester.pumpWidget(
          _wrapSettings(
            settingsController: settingsController,
            assistantRepository: assistantRepository,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Trợ lý AI'), findsOneWidget);
        final titleFinder = find.text(
          'Cho phép AI thêm món chưa lưu vào lịch ăn',
        );
        expect(titleFinder, findsOneWidget);

        final tile = tester.widget<SwitchListTile>(
          find.ancestor(
            of: titleFinder,
            matching: find.byType(SwitchListTile),
          ),
        );
        expect(tile.value, isFalse);
      },
    );

    testWidgets(
      'tapping switch calls updateAllowUnsavedMealPlan(true) and keeps true',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await settingsController.load();
        await tester.pumpWidget(
          _wrapSettings(
            settingsController: settingsController,
            assistantRepository: assistantRepository,
          ),
        );
        await tester.pumpAndSettle();

        final titleFinder = find.text(
          'Cho phép AI thêm món chưa lưu vào lịch ăn',
        );
        final switchFinder = find.ancestor(
          of: titleFinder,
          matching: find.byType(SwitchListTile),
        );

        await tester.ensureVisible(switchFinder);
        await tester.tap(switchFinder);
        await tester.pumpAndSettle();

        expect(assistantRepository.updateCalls, [true]);
        final tile = tester.widget<SwitchListTile>(switchFinder);
        expect(tile.value, isTrue);
        expect(await assistantRepository.getAllowUnsavedMealPlan(), isTrue);
      },
    );

    testWidgets(
      'reverts switch to false and shows SnackBar when update throws',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        assistantRepository.throwOnUpdate = true;
        await settingsController.load();
        await tester.pumpWidget(
          _wrapSettings(
            settingsController: settingsController,
            assistantRepository: assistantRepository,
          ),
        );
        await tester.pumpAndSettle();

        final titleFinder = find.text(
          'Cho phép AI thêm món chưa lưu vào lịch ăn',
        );
        final switchFinder = find.ancestor(
          of: titleFinder,
          matching: find.byType(SwitchListTile),
        );

        await tester.ensureVisible(switchFinder);
        await tester.tap(switchFinder);
        await tester.pumpAndSettle();

        expect(assistantRepository.updateCalls, [true]);
        final tile = tester.widget<SwitchListTile>(switchFinder);
        expect(tile.value, isFalse);
        expect(find.byType(SnackBar), findsOneWidget);
      },
    );

    testWidgets(
      'disables switch while loading initial state and while saving',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final loadCompleter = Completer<bool>();
        final updateCompleter = Completer<bool>();
        assistantRepository
          ..loadCompleter = loadCompleter
          ..updateCompleter = updateCompleter;

        await settingsController.load();
        await tester.pumpWidget(
          _wrapSettings(
            settingsController: settingsController,
            assistantRepository: assistantRepository,
          ),
        );
        await tester.pump();

        final titleFinder = find.text(
          'Cho phép AI thêm món chưa lưu vào lịch ăn',
        );
        final switchFinder = find.ancestor(
          of: titleFinder,
          matching: find.byType(SwitchListTile),
        );

        // Locked while loading.
        expect(tester.widget<SwitchListTile>(switchFinder).onChanged, isNull);

        loadCompleter.complete(true);
        await tester.pumpAndSettle();

        expect(tester.widget<SwitchListTile>(switchFinder).value, isTrue);
        expect(
          tester.widget<SwitchListTile>(switchFinder).onChanged,
          isNotNull,
        );

        // Tap to toggle off; locked while saving.
        await tester.ensureVisible(switchFinder);
        await tester.tap(switchFinder);
        await tester.pump();

        expect(tester.widget<SwitchListTile>(switchFinder).onChanged, isNull);
        expect(assistantRepository.updateCalls, [false]);

        updateCompleter.complete(false);
        await tester.pumpAndSettle();

        expect(tester.widget<SwitchListTile>(switchFinder).value, isFalse);
        expect(
          tester.widget<SwitchListTile>(switchFinder).onChanged,
          isNotNull,
        );
      },
    );
  });

  testWidgets(
    'AssistantChatScreen consent card mentions meal plans, tasks and stats (v4)',
    (tester) async {
      final repository = _TrackingAssistantRepository(consented: false);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: buildAssistantChat(
            repository: repository,
            onGoToFamily: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('tủ lạnh'), findsWidgets);
      expect(find.textContaining('công thức nấu ăn'), findsOneWidget);
      expect(find.textContaining('lịch bữa ăn'), findsOneWidget);
      expect(find.textContaining('công việc gia đình'), findsOneWidget);
      expect(find.textContaining('thống kê tiêu thụ tháng'), findsOneWidget);
      expect(find.textContaining('lịch sử trò chuyện'), findsWidgets);
      expect(find.textContaining('Không gửi email'), findsOneWidget);
    },
  );
}
