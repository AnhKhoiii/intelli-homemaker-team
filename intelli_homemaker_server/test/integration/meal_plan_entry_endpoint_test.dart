import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given MealPlanEntryEndpoint', (sessionBuilder, endpoints) {
    Future<FoodItem> seedFood(String name) {
      final session = sessionBuilder.build();
      return FoodItem.db.insertRow(session, FoodItem(name: name));
    }

    test('when unauthenticated then calls are rejected', () async {
      await expectLater(
        endpoints.mealPlanEntry.listByFamily(
          sessionBuilder,
          UuidValue.fromString('00000000-0000-4000-8000-000000000000'),
        ),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test(
      'when caller is not a member of the group then access is forbidden',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final bob = await signedInAs(sessionBuilder);

        final group = await endpoints.familyGroup.create(
          alice.session,
          'Nhà Alice Bữa Ăn',
        );

        await expectLater(
          endpoints.mealPlanEntry.listByFamily(bob.session, group.id!),
          throwsA(isA<ForbiddenException>()),
        );
      },
    );

    test('when creating with prebuilt recipe then succeeds', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Yêu Nấu Ăn',
      );
      final egg = await seedFood('Trứng');

      final recipe = await endpoints.mealRecipe.create(
        alice.session,
        MealRecipe(
          ingredients: [
            FoodItemInstance(
              foodItem: egg,
              quantity: 2,
            ),
          ],
          step: [MealRecipeStep(description: 'Chiên vàng')],
        ),
      );

      final entry = await endpoints.mealPlanEntry.create(
        alice.session,
        MealPlanEntry(
          familyGroupId: group.id!,
          description: 'Bữa sáng thứ 2',
          scheduledAt: DateTime.now().add(const Duration(days: 1)),
          meals: [recipe],
        ),
      );

      expect(entry.id, isNotNull);
      expect(entry.description, 'Bữa sáng thứ 2');
      expect(entry.meals, hasLength(1));
      expect(entry.meals!.first.step.first.description, 'Chiên vàng');
    });

    test('when creating with ad-hoc recipe (no id) then succeeds', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Ăn Tự Do',
      );

      final entry = await endpoints.mealPlanEntry.create(
        alice.session,
        MealPlanEntry(
          familyGroupId: group.id!,
          description: 'Món ăn nhanh',
          meals: [
            MealRecipe(
              ingredients: [],
              step: [MealRecipeStep(description: 'Ăn trực tiếp')],
            ),
          ],
        ),
      );

      expect(entry.id, isNotNull);
      expect(entry.meals, hasLength(1));
      expect(entry.meals!.first.step.first.description, 'Ăn trực tiếp');
    });

    test(
      'when recipe id does not exist in DB then throws ValidationException',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Gia đình Lỗi Công Thức',
        );

        final fakeId = UuidValue.fromString(
          '00000000-0000-4000-8000-000000000000',
        );

        await expectLater(
          endpoints.mealPlanEntry.create(
            alice.session,
            MealPlanEntry(
              familyGroupId: group.id!,
              description: 'Công thức ma',
              meals: [
                MealRecipe(
                  id: fakeId,
                  ingredients: [],
                  step: [],
                ),
              ],
            ),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test(
      'when description exceeds max length then throws ValidationException',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Gia đình Mô Tả Dài',
        );

        await expectLater(
          endpoints.mealPlanEntry.create(
            alice.session,
            MealPlanEntry(
              familyGroupId: group.id!,
              description: 'a' * 1001,
            ),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test(
      'when listing family meal plans then returns ordered by scheduledAt',
      () async {
        final alice = await signedInAs(sessionBuilder);
        final group = await endpoints.familyGroup.create(
          alice.session,
          'Gia đình Lên Lịch',
        );

        final now = DateTime.now();
        await endpoints.mealPlanEntry.create(
          alice.session,
          MealPlanEntry(
            familyGroupId: group.id!,
            description: 'Bữa trưa',
            scheduledAt: now.add(const Duration(hours: 4)),
          ),
        );
        await endpoints.mealPlanEntry.create(
          alice.session,
          MealPlanEntry(
            familyGroupId: group.id!,
            description: 'Bữa sáng',
            scheduledAt: now.add(const Duration(hours: 1)),
          ),
        );

        final list = await endpoints.mealPlanEntry.listByFamily(
          alice.session,
          group.id!,
        );

        expect(list, hasLength(2));
        expect(list[0].description, 'Bữa sáng');
        expect(list[1].description, 'Bữa trưa');
      },
    );

    test('when getById then returns meal plan detail', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Chi Tiết',
      );

      final created = await endpoints.mealPlanEntry.create(
        alice.session,
        MealPlanEntry(
          familyGroupId: group.id!,
          description: 'Bữa tối gia đình',
        ),
      );

      final found = await endpoints.mealPlanEntry.getById(
        alice.session,
        created.id!,
      );

      expect(found.id, created.id);
      expect(found.description, 'Bữa tối gia đình');
    });

    test('when updating meal plan then updates are persisted', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Cập Nhật',
      );

      final created = await endpoints.mealPlanEntry.create(
        alice.session,
        MealPlanEntry(
          familyGroupId: group.id!,
          description: 'Bữa ăn ban đầu',
        ),
      );

      final updated = await endpoints.mealPlanEntry.update(
        alice.session,
        created.copyWith(description: 'Bữa ăn đã sửa đổi'),
      );

      expect(updated.description, 'Bữa ăn đã sửa đổi');

      final refetched = await endpoints.mealPlanEntry.getById(
        alice.session,
        created.id!,
      );
      expect(refetched.description, 'Bữa ăn đã sửa đổi');
    });

    test('when deleting meal plan then removed from DB', () async {
      final alice = await signedInAs(sessionBuilder);
      final group = await endpoints.familyGroup.create(
        alice.session,
        'Gia đình Xóa Kế Hoạch',
      );

      final created = await endpoints.mealPlanEntry.create(
        alice.session,
        MealPlanEntry(
          familyGroupId: group.id!,
          description: 'Kế hoạch sẽ xóa',
        ),
      );

      final deleted = await endpoints.mealPlanEntry.delete(
        alice.session,
        created.id!,
      );
      expect(deleted, isTrue);

      await expectLater(
        endpoints.mealPlanEntry.getById(alice.session, created.id!),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
