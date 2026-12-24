import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/fridge/presentation/widgets/food_icon.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/profile.dart';
import 'package:intelli_homemaker_flutter/features/settings/presentation/widgets/profile_card.dart';
import 'package:intelli_homemaker_flutter/shared/utils/app_image_cache.dart';
import 'package:intelli_homemaker_flutter/shared/widgets/user_avatar.dart';

void main() {
  group('AppImageCache tests', () {
    tearDown(() {
      AppImageCache.clear();
    });

    test('setting and notifying myAvatar updates notifier', () {
      final sampleBytes = Uint8List.fromList([1, 2, 3, 4]);
      expect(AppImageCache.myAvatarNotifier.value, isNull);

      AppImageCache.setMyAvatar(sampleBytes);
      expect(AppImageCache.myAvatarNotifier.value, equals(sampleBytes));

      AppImageCache.setMyAvatar(null);
      expect(AppImageCache.myAvatarNotifier.value, isNull);
    });
  });

  group('UserAvatar Widget tests', () {
    tearDown(() {
      AppImageCache.clear();
    });

    testWidgets('renders fallback text when no avatar image', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: UserAvatar(
              fallbackText: 'ND',
              radius: 20,
            ),
          ),
        ),
      );
      expect(find.text('ND'), findsOneWidget);
      expect(find.byType(CircleAvatar), findsOneWidget);
    });

    testWidgets('renders memory image when avatarBytes provided', (
      tester,
    ) async {
      // 1x1 transparent PNG bytes
      final samplePng = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        0x00,
        0x00,
        0x00,
        0x0D,
        0x49,
        0x48,
        0x44,
        0x52,
        0x00,
        0x00,
        0x00,
        0x01,
        0x00,
        0x00,
        0x00,
        0x01,
        0x08,
        0x06,
        0x00,
        0x00,
        0x00,
        0x1F,
        0x15,
        0xC4,
        0x89,
        0x00,
        0x00,
        0x00,
        0x0A,
        0x49,
        0x44,
        0x41,
        0x54,
        0x78,
        0x9C,
        0x63,
        0x00,
        0x01,
        0x00,
        0x00,
        0x05,
        0x00,
        0x01,
        0x0D,
        0x0A,
        0x2D,
        0xB4,
        0x00,
        0x00,
        0x00,
        0x00,
        0x49,
        0x45,
        0x4E,
        0x44,
        0xAE,
        0x42,
        0x60,
        0x82,
      ]);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UserAvatar(
              avatarBytes: samplePng,
              fallbackText: 'ND',
              radius: 20,
            ),
          ),
        ),
      );

      final circleAvatar = tester.widget<CircleAvatar>(
        find.byType(CircleAvatar),
      );
      expect(circleAvatar.backgroundImage, isA<MemoryImage>());
      expect(find.text('ND'), findsNothing);
    });

    testWidgets('reacts to myAvatarNotifier when isCurrentUser is true', (
      tester,
    ) async {
      final samplePng = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        0x00,
        0x00,
        0x00,
        0x0D,
        0x49,
        0x48,
        0x44,
        0x52,
        0x00,
        0x00,
        0x00,
        0x01,
        0x00,
        0x00,
        0x00,
        0x01,
        0x08,
        0x06,
        0x00,
        0x00,
        0x00,
        0x1F,
        0x15,
        0xC4,
        0x89,
        0x00,
        0x00,
        0x00,
        0x0A,
        0x49,
        0x44,
        0x41,
        0x54,
        0x78,
        0x9C,
        0x63,
        0x00,
        0x01,
        0x00,
        0x00,
        0x05,
        0x00,
        0x01,
        0x0D,
        0x0A,
        0x2D,
        0xB4,
        0x00,
        0x00,
        0x00,
        0x00,
        0x49,
        0x45,
        0x4E,
        0x44,
        0xAE,
        0x42,
        0x60,
        0x82,
      ]);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: UserAvatar(
              isCurrentUser: true,
              fallbackText: 'ME',
              radius: 20,
            ),
          ),
        ),
      );
      expect(find.text('ME'), findsOneWidget);

      // Now notify a new avatar
      AppImageCache.setMyAvatar(samplePng);
      await tester.pumpAndSettle();

      final circleAvatar = tester.widget<CircleAvatar>(
        find.byType(CircleAvatar),
      );
      expect(circleAvatar.backgroundImage, isA<MemoryImage>());
      expect(find.text('ME'), findsNothing);
    });

    testWidgets(
      'ProfileCard renders UserAvatar and reacts to myAvatarNotifier',
      (
        tester,
      ) async {
        final samplePng = Uint8List.fromList([
          0x89,
          0x50,
          0x4E,
          0x47,
          0x0D,
          0x0A,
          0x1A,
          0x0A,
          0x00,
          0x00,
          0x00,
          0x0D,
          0x49,
          0x48,
          0x44,
          0x52,
          0x00,
          0x00,
          0x00,
          0x01,
          0x00,
          0x00,
          0x00,
          0x01,
          0x08,
          0x06,
          0x00,
          0x00,
          0x00,
          0x1F,
          0x15,
          0xC4,
          0x89,
          0x00,
          0x00,
          0x00,
          0x0A,
          0x49,
          0x44,
          0x41,
          0x54,
          0x78,
          0x9C,
          0x63,
          0x00,
          0x01,
          0x00,
          0x00,
          0x05,
          0x00,
          0x01,
          0x0D,
          0x0A,
          0x2D,
          0xB4,
          0x00,
          0x00,
          0x00,
          0x00,
          0x49,
          0x45,
          0x4E,
          0x44,
          0xAE,
          0x42,
          0x60,
          0x82,
        ]);

        const profile = Profile(
          name: 'Nguyễn Anh Khôi',
          avatarText: 'NK',
          familyRole: 'Thành viên',
          systemRole: 'Thành viên',
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ProfileCard(profile: profile),
            ),
          ),
        );
        expect(find.text('NK'), findsOneWidget);

        AppImageCache.setMyAvatar(samplePng);
        await tester.pumpAndSettle();

        final circleAvatar = tester.widget<CircleAvatar>(
          find.byType(CircleAvatar),
        );
        expect(circleAvatar.backgroundImage, isA<MemoryImage>());
        expect(find.text('NK'), findsNothing);
      },
    );

    testWidgets(
      'ProfileCard renders UserAvatar and reacts to myAvatarNotifier',
      (
        tester,
      ) async {
        final samplePng = Uint8List.fromList([
          0x89,
          0x50,
          0x4E,
          0x47,
          0x0D,
          0x0A,
          0x1A,
          0x0A,
          0x00,
          0x00,
          0x00,
          0x0D,
          0x49,
          0x48,
          0x44,
          0x52,
          0x00,
          0x00,
          0x00,
          0x01,
          0x00,
          0x00,
          0x00,
          0x01,
          0x08,
          0x06,
          0x00,
          0x00,
          0x00,
          0x1F,
          0x15,
          0xC4,
          0x89,
          0x00,
          0x00,
          0x00,
          0x0A,
          0x49,
          0x44,
          0x41,
          0x54,
          0x78,
          0x9C,
          0x63,
          0x00,
          0x01,
          0x00,
          0x00,
          0x05,
          0x00,
          0x01,
          0x0D,
          0x0A,
          0x2D,
          0xB4,
          0x00,
          0x00,
          0x00,
          0x00,
          0x49,
          0x45,
          0x4E,
          0x44,
          0xAE,
          0x42,
          0x60,
          0x82,
        ]);

        const profile = Profile(
          name: 'Nguyễn Anh Khôi',
          avatarText: 'NK',
          familyRole: 'Thành viên',
          systemRole: 'Thành viên',
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ProfileCard(profile: profile),
            ),
          ),
        );
        expect(find.text('NK'), findsOneWidget);

        AppImageCache.setMyAvatar(samplePng);
        await tester.pumpAndSettle();

        final circleAvatar = tester.widget<CircleAvatar>(
          find.byType(CircleAvatar),
        );
        expect(circleAvatar.backgroundImage, isA<MemoryImage>());
        expect(find.text('NK'), findsNothing);
      },
    );
  });

  group('FoodIcon Widget tests', () {
    testWidgets('renders fallback icon when no food image', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FoodIcon(
              iconKey: 'tomato',
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.spa_rounded), findsOneWidget);
    });

    testWidgets('renders Image.memory when imageBytes provided', (
      tester,
    ) async {
      final samplePng = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        0x00,
        0x00,
        0x00,
        0x0D,
        0x49,
        0x48,
        0x44,
        0x52,
        0x00,
        0x00,
        0x00,
        0x01,
        0x00,
        0x00,
        0x00,
        0x01,
        0x08,
        0x06,
        0x00,
        0x00,
        0x00,
        0x1F,
        0x15,
        0xC4,
        0x89,
        0x00,
        0x00,
        0x00,
        0x0A,
        0x49,
        0x44,
        0x41,
        0x54,
        0x78,
        0x9C,
        0x63,
        0x00,
        0x01,
        0x00,
        0x00,
        0x05,
        0x00,
        0x01,
        0x0D,
        0x0A,
        0x2D,
        0xB4,
        0x00,
        0x00,
        0x00,
        0x00,
        0x49,
        0x45,
        0x4E,
        0x44,
        0xAE,
        0x42,
        0x60,
        0x82,
      ]);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FoodIcon(
              iconKey: 'tomato',
              imageBytes: samplePng,
            ),
          ),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
    });
  });
}
