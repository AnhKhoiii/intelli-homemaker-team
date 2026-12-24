// Ghi lịch ăn từ trợ lý trong một transaction (AC-10 tới AC-15 của spec 0009).
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

// 12:00 giờ Việt Nam = 05:00 UTC.
DateTime _noon(int day) => DateTime.utc(2026, 12, day, 5);

MealDishRef _free(String name) => MealDishRef(name: name);

Matcher _throwsChange(MealPlanChangeErrorCode code) => throwsA(
  isA<MealPlanChangeException>().having((e) => e.code, 'code', code),
);

void main() {
  withServerpod('Given MealPlanEntryEndpoint changes', (
    sessionBuilder,
    endpoints,
  ) {
    late SignedInUser alice;
    late UuidValue familyId;

    setUp(() async {
      alice = await signedInAs(sessionBuilder);
      familyId = (await endpoints.familyGroup.create(
        alice.session,
        'Nhà Lịch Ăn',
      )).id!;
    });

    MealRecipe free(String name) =>
        MealRecipe(name: name, ingredients: [], step: []);

    Future<MealPlanEntry> entry(
      List<String> dishes, {
      int day = 20,
      String slot = 'dinner',
      UuidValue? family,
    }) => MealPlanEntry.db.insertRow(
      sessionBuilder.build(),
      MealPlanEntry(
        familyGroupId: family ?? familyId,
        description: slot,
        scheduledAt: _noon(day),
        meals: [for (final d in dishes) free(d)],
      ),
    );

    Future<List<MealPlanEntry>> all() => MealPlanEntry.db.find(
      sessionBuilder.build(),
      where: (t) => t.familyGroupId.equals(familyId),
      orderBy: (t) => t.createdAt,
    );

    List<String> names(MealPlanEntry e) => [
      for (final m in e.meals ?? const <MealRecipe>[]) m.name,
    ];

    Future<MealPlanChangeResult> apply(MealPlanChange change) =>
        endpoints.mealPlanEntry.applyChange(alice.session, change);

    test(
      'AC-10: moving one dish to an empty slot keeps the other dish',
      () async {
        final source = await entry(['Canh chua', 'Cá kho']);

        final result = await apply(
          MealPlanChange(
            familyGroupId: familyId,
            entryId: source.id!,
            dish: _free('Canh chua'),
            scheduledAt: _noon(21),
            mealType: 'dinner',
          ),
        );

        expect(result.merged, isFalse);
        final rows = await all();
        expect(rows, hasLength(2));
        final stayed = rows.firstWhere((e) => e.id == source.id);
        expect(names(stayed), ['Cá kho']);
        final moved = rows.firstWhere((e) => e.id != source.id);
        expect(names(moved), ['Canh chua']);
        expect(moved.scheduledAt, _noon(21));
      },
    );

    test('moving the whole meal to an empty slot edits the same row', () async {
      final source = await entry(['Canh chua', 'Cá kho']);

      await apply(
        MealPlanChange(
          familyGroupId: familyId,
          entryId: source.id!,
          scheduledAt: _noon(21),
          mealType: 'lunch',
        ),
      );

      final rows = await all();
      expect(rows, hasLength(1));
      expect(rows.single.id, source.id);
      expect(names(rows.single), ['Canh chua', 'Cá kho']);
      expect(rows.single.description, 'lunch');
    });

    test(
      'AC-11: moving into a slot that has a meal merges and dedupes',
      () async {
        final source = await entry(['Canh chua', 'Cá kho']);
        final target = await entry(['Canh chua', 'Rau luộc'], day: 21);

        final result = await apply(
          MealPlanChange(
            familyGroupId: familyId,
            entryId: source.id!,
            dish: _free('Canh chua'),
            scheduledAt: _noon(21),
            mealType: 'dinner',
          ),
        );

        expect(result.merged, isTrue);
        final rows = await all();
        expect(rows, hasLength(2));
        expect(names(rows.firstWhere((e) => e.id == target.id)), [
          'Canh chua',
          'Rau luộc',
        ]);
        expect(names(rows.firstWhere((e) => e.id == source.id)), ['Cá kho']);
      },
    );

    test(
      'AC-11: old duplicate rows at the target are merged into one',
      () async {
        final source = await entry(['Phở']);
        final oldest = await entry(['A'], day: 21);
        await entry(['B'], day: 21);

        await apply(
          MealPlanChange(
            familyGroupId: familyId,
            entryId: source.id!,
            scheduledAt: _noon(21),
            mealType: 'dinner',
          ),
        );

        final rows = await all();
        expect(rows, hasLength(1));
        expect(rows.single.id, oldest.id);
        expect(names(rows.single), ['A', 'B', 'Phở']);
      },
    );

    test(
      'AC-10: swapping A for B when B is already there keeps one B',
      () async {
        final source = await entry(['A', 'B', 'C']);

        await apply(
          MealPlanChange(
            familyGroupId: familyId,
            entryId: source.id!,
            dish: _free('A'),
            newDish: _free('B'),
          ),
        );

        final rows = await all();
        expect(names(rows.single), ['B', 'C']);
      },
    );

    test('swap keeps the position and the stored date', () async {
      final source = await entry(['A', 'B']);

      await apply(
        MealPlanChange(
          familyGroupId: familyId,
          entryId: source.id!,
          dish: _free('B'),
          newDish: _free('Phở bò'),
        ),
      );

      final row = (await all()).single;
      expect(names(row), ['A', 'Phở bò']);
      expect(row.scheduledAt, _noon(20));
    });

    test(
      'adding a dish to an empty meal works, a non-empty meal changed',
      () async {
        final empty = await entry([]);
        await apply(
          MealPlanChange(
            familyGroupId: familyId,
            entryId: empty.id!,
            newDish: _free('Phở bò'),
          ),
        );
        expect(names((await all()).single), ['Phở bò']);

        await expectLater(
          apply(
            MealPlanChange(
              familyGroupId: familyId,
              entryId: empty.id!,
              newDish: _free('Bún'),
            ),
          ),
          _throwsChange(MealPlanChangeErrorCode.entryChanged),
        );
      },
    );

    test(
      'AC-12: a failure in the middle leaves both meals untouched',
      () async {
        final source = await entry(['Canh chua', 'Cá kho']);
        final target = await entry(
          [for (var i = 0; i < 50; i++) 'Món $i'],
          day: 21,
        );

        await expectLater(
          apply(
            MealPlanChange(
              familyGroupId: familyId,
              entryId: source.id!,
              dish: _free('Canh chua'),
              scheduledAt: _noon(21),
              mealType: 'dinner',
            ),
          ),
          _throwsChange(MealPlanChangeErrorCode.invalidChange),
        );

        final rows = await all();
        expect(names(rows.firstWhere((e) => e.id == source.id)), [
          'Canh chua',
          'Cá kho',
        ]);
        expect(names(rows.firstWhere((e) => e.id == target.id)), hasLength(50));
      },
    );

    test(
      'AC-15: a dish removed before confirming is entryChanged and nothing is written',
      () async {
        final source = await entry(['A', 'B']);

        await expectLater(
          apply(
            MealPlanChange(
              familyGroupId: familyId,
              entryId: source.id!,
              dish: _free('Đã bị xóa'),
              scheduledAt: _noon(21),
              mealType: 'dinner',
            ),
          ),
          _throwsChange(MealPlanChangeErrorCode.entryChanged),
        );
        expect(names((await all()).single), ['A', 'B']);
      },
    );

    test('AC-15: a deleted meal is entryChanged', () async {
      await expectLater(
        apply(
          MealPlanChange(
            familyGroupId: familyId,
            entryId: const Uuid().v7obj(),
            scheduledAt: _noon(21),
          ),
        ),
        _throwsChange(MealPlanChangeErrorCode.entryChanged),
      );
    });

    test('a dish added by someone else after the card stays (AC-10)', () async {
      final source = await entry(['Canh chua']);
      // Người khác thêm món sau khi thẻ hiện ra.
      await MealPlanEntry.db.updateRow(
        sessionBuilder.build(),
        source.copyWith(meals: [free('Canh chua'), free('Món người khác')]),
      );

      await apply(
        MealPlanChange(
          familyGroupId: familyId,
          entryId: source.id!,
          dish: _free('Canh chua'),
          scheduledAt: _noon(21),
          mealType: 'dinner',
        ),
      );

      final rows = await all();
      expect(
        names(rows.firstWhere((e) => e.id == source.id)),
        ['Món người khác'],
      );
    });

    test(
      'outsiders get notMember, and a foreign meal is entryChanged',
      () async {
        final bob = await signedInAs(sessionBuilder);
        final bobFamily = (await endpoints.familyGroup.create(
          bob.session,
          'Nhà Bob',
        )).id!;
        final mine = await entry(['A']);

        await expectLater(
          endpoints.mealPlanEntry.applyChange(
            bob.session,
            MealPlanChange(
              familyGroupId: familyId,
              entryId: mine.id!,
              scheduledAt: _noon(21),
            ),
          ),
          _throwsChange(MealPlanChangeErrorCode.notMember),
        );
        await expectLater(
          endpoints.mealPlanEntry.removeDish(
            bob.session,
            familyId,
            mine.id!,
            _free('A'),
          ),
          _throwsChange(MealPlanChangeErrorCode.notMember),
        );
        // Bob gửi gia đình của mình kèm bữa của gia đình khác.
        await expectLater(
          endpoints.mealPlanEntry.applyChange(
            bob.session,
            MealPlanChange(
              familyGroupId: bobFamily,
              entryId: mine.id!,
              scheduledAt: _noon(21),
            ),
          ),
          _throwsChange(MealPlanChangeErrorCode.entryChanged),
        );
        await expectLater(
          endpoints.mealPlanEntry.removeDish(
            bob.session,
            bobFamily,
            mine.id!,
            _free('A'),
          ),
          _throwsChange(MealPlanChangeErrorCode.entryChanged),
        );
        expect(names((await all()).single), ['A']);
      },
    );

    test('invalid input is invalidChange', () async {
      final source = await entry(['A']);
      for (final change in [
        MealPlanChange(
          familyGroupId: familyId,
          entryId: source.id!,
          mealType: 'brunch',
        ),
        MealPlanChange(
          familyGroupId: familyId,
          entryId: source.id!,
          dish: _free('A'),
          newDish: _free('  '),
        ),
        MealPlanChange(
          familyGroupId: familyId,
          entryId: source.id!,
          dish: _free('A'),
          newDish: MealDishRef(
            recipeId: const Uuid().v7obj(),
            name: 'Không có',
          ),
        ),
      ]) {
        await expectLater(
          apply(change),
          _throwsChange(MealPlanChangeErrorCode.invalidChange),
        );
      }
    });

    test(
      'AC-13: removing dishes one by one deletes the meal at the last one',
      () async {
        final source = await entry(['A', 'B']);

        await endpoints.mealPlanEntry.removeDish(
          alice.session,
          familyId,
          source.id!,
          _free('A'),
        );
        expect(names((await all()).single), ['B']);

        await endpoints.mealPlanEntry.removeDish(
          alice.session,
          familyId,
          source.id!,
          _free('B'),
        );
        expect(await all(), isEmpty);

        await expectLater(
          endpoints.mealPlanEntry.removeDish(
            alice.session,
            familyId,
            source.id!,
            _free('B'),
          ),
          _throwsChange(MealPlanChangeErrorCode.entryChanged),
        );
      },
    );
  });

  // Gọi song song cần transaction thật, nên không rollback cả test.
  withServerpod(
    'Given MealPlanEntryEndpoint with parallel changes',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      test(
        'AC-11, AC-12: two parallel moves into one empty slot end as one row',
        () async {
          final alice = await signedInAs(sessionBuilder);
          final session = sessionBuilder.build();
          final familyId = (await endpoints.familyGroup.create(
            alice.session,
            'Nhà Song Song',
          )).id!;
          addTearDown(() async {
            await MealPlanEntry.db.deleteWhere(
              session,
              where: (t) => t.familyGroupId.equals(familyId),
            );
            await FamilyGroupAppUser.db.deleteWhere(
              session,
              where: (t) => t.familyGroupId.equals(familyId),
            );
            await FamilyGroup.db.deleteWhere(
              session,
              where: (t) => t.id.equals(familyId),
            );
            await AppUser.db.deleteWhere(
              session,
              where: (t) => t.authUserId.equals(alice.authUserId),
            );
            await AuthUser.db.deleteWhere(
              session,
              where: (t) => t.id.equals(alice.authUserId),
            );
          });

          Future<MealPlanEntry> entry(String dish, int day) =>
              MealPlanEntry.db.insertRow(
                session,
                MealPlanEntry(
                  familyGroupId: familyId,
                  description: 'dinner',
                  scheduledAt: _noon(day),
                  meals: [MealRecipe(name: dish, ingredients: [], step: [])],
                ),
              );
          final a = await entry('Món A', 20);
          final b = await entry('Món B', 22);

          await Future.wait([
            for (final source in [a, b])
              endpoints.mealPlanEntry.applyChange(
                alice.session,
                MealPlanChange(
                  familyGroupId: familyId,
                  entryId: source.id!,
                  scheduledAt: _noon(25),
                  mealType: 'dinner',
                ),
              ),
          ]);

          final rows = await MealPlanEntry.db.find(
            session,
            where: (t) => t.familyGroupId.equals(familyId),
          );
          expect(rows, hasLength(1));
          expect(
            [for (final m in rows.single.meals!) m.name],
            unorderedEquals(['Món A', 'Món B']),
          );
        },
      );
    },
  );
}
