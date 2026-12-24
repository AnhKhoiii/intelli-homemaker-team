import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;
import 'package:intelli_homemaker_flutter/features/assistant/data/assistant_repositories.dart';
import '../support/serverpod_assistant_facade.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_action.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_failure.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_type.dart';

import '../support/fake_assistant_client.dart';

/// Luật tìm bữa và ghép món của lịch ăn qua `Client` giả (spec 0008, AC-10).
/// Việc ghép món của bữa nay do máy chủ làm (spec 0009).
const _familyA = '018e0000-0000-7000-8000-00000000fa01';
const _familyB = '018e0000-0000-7000-8000-00000000fb01';
const _recipe1 = '018e0000-0000-7000-8000-0000000000a1';
const _recipe2 = '018e0000-0000-7000-8000-0000000000a2';

final _day = DateTime(2030, 3, 10);

protocol.UuidValue _uuid(String id) => protocol.UuidValue.fromString(id);

protocol.MealRecipe _meal(String name, {String? id}) => protocol.MealRecipe(
  id: id == null ? null : _uuid(id),
  name: name,
  ingredients: const [],
  step: const [],
);

protocol.MealPlanEntry _entry({
  String family = _familyA,
  DateTime? day,
  MealType type = MealType.dinner,
  List<protocol.MealRecipe> meals = const [],
}) {
  final d = day ?? _day;
  return protocol.MealPlanEntry(
    familyGroupId: _uuid(family),
    description: type.name,
    scheduledAt: DateTime(d.year, d.month, d.day, 12),
    meals: meals,
  );
}

void main() {
  late FakeClient client;
  late FakeMealPlanEntryEndpoint plans;
  late ServerpodAssistantFacade repository;

  setUp(() {
    client = FakeClient();
    plans = client.mealPlanEntry;
    repository = ServerpodAssistantFacade(client: client);
  });

  Future<MealPlanAddResult> add({
    String family = _familyA,
    String? recipeId,
    String name = 'Canh chua',
    DateTime? date,
    MealType type = MealType.dinner,
  }) => repository.addRecipeToMealPlan(
    familyGroupId: family,
    recipeId: recipeId,
    recipeName: name,
    date: date ?? _day,
    mealType: type,
  );

  group('AC-10: thêm món vào lịch ăn', () {
    test('bữa trống: tạo bản ghi 12:00 với tên bữa và một món', () async {
      expect(await add(recipeId: _recipe1), MealPlanAddResult.added);

      expect(plans.entries, hasLength(1));
      final saved = plans.entries.single;
      expect(saved.familyGroupId, _uuid(_familyA));
      expect(saved.description, 'dinner');
      expect(saved.scheduledAt, DateTime(2030, 3, 10, 12));
      expect(saved.meals!.single.id, _uuid(_recipe1));
      expect(saved.meals!.single.name, 'Canh chua');
    });

    test(
      'bữa đã có món khác: ghép thêm vào cuối, không tạo bản ghi mới',
      () async {
        plans.seed(_entry(meals: [_meal('Cá kho', id: _recipe2)]));

        expect(await add(recipeId: _recipe1), MealPlanAddResult.added);

        expect(plans.entries, hasLength(1));
        expect(plans.entries.single.meals!.map((m) => m.name), [
          'Cá kho',
          'Canh chua',
        ]);
      },
    );

    test('cùng công thức hai lần: lần hai là đã có, không ghi gì', () async {
      expect(await add(recipeId: _recipe1), MealPlanAddResult.added);
      final writesAfterFirst = plans.writes;

      expect(await add(recipeId: _recipe1), MealPlanAddResult.alreadyPlanned);
      expect(plans.writes, writesAfterFirst);
      expect(plans.entries.single.meals, hasLength(1));
    });

    test('món tự do so theo tên, bỏ qua hoa thường và khoảng trắng', () async {
      expect(await add(name: 'Sữa chua'), MealPlanAddResult.added);
      expect(
        await add(name: '  SỮA CHUA '),
        MealPlanAddResult.alreadyPlanned,
      );
      expect(plans.entries.single.meals, hasLength(1));
    });

    test('món tự do trùng tên với món có công thức vẫn được thêm', () async {
      plans.seed(_entry(meals: [_meal('Canh chua', id: _recipe1)]));
      expect(await add(name: 'Canh chua'), MealPlanAddResult.added);
      expect(plans.entries.single.meals, hasLength(2));
    });

    test('khác bữa hoặc khác ngày thì là bản ghi riêng', () async {
      plans.seed(_entry(meals: [_meal('Cá kho', id: _recipe2)]));

      await add(recipeId: _recipe1, type: MealType.lunch);
      await add(recipeId: _recipe1, date: _day.add(const Duration(days: 1)));

      expect(plans.entries, hasLength(3));
    });

    test('bản ghi của gia đình khác không được tính', () async {
      plans.seed(
        _entry(
          family: _familyB,
          meals: [_meal('Canh chua', id: _recipe1)],
        ),
      );

      expect(await add(recipeId: _recipe1), MealPlanAddResult.added);
      expect(plans.entries, hasLength(2));
    });

    test('đọc hết các trang: bữa nằm sau 100 bản ghi vẫn được ghép', () async {
      for (var i = 1; i <= 150; i++) {
        plans.seed(_entry(day: DateTime(2031, 1, 1).add(Duration(days: i))));
      }
      final target = plans.seed(
        _entry(meals: [_meal('Cá kho', id: _recipe2)]),
      );

      expect(await add(recipeId: _recipe1), MealPlanAddResult.added);

      expect(plans.entries, hasLength(151));
      final updated = plans.entries.firstWhere((e) => e.id == target.id);
      expect(updated.meals, hasLength(2));
      expect(plans.listLimits.every((l) => l == 100), isTrue);
      expect(plans.listLimits.length, greaterThan(1));
    });

    test('bản ghi đầu tiên của bữa được chọn khi có hai bản ghi', () async {
      final first = plans.seed(_entry(meals: [_meal('Món 1', id: _recipe2)]));
      plans.seed(_entry(meals: [_meal('Món 2', id: _recipe1)]));

      // Món có ở bản ghi thứ hai nhưng luật chỉ nhìn bản ghi đầu.
      expect(await add(recipeId: _recipe1), MealPlanAddResult.added);
      final updated = plans.entries.firstWhere((e) => e.id == first.id);
      expect(updated.meals, hasLength(2));
    });

    test('lỗi từ server: câu lịch ăn mặc định', () async {
      plans.error = StateError('mất mạng');
      await expectLater(
        add(recipeId: _recipe1),
        throwsA(
          isA<AssistantFailure>()
              .having((f) => f.kind, 'kind', AssistantFailureKind.unavailable)
              .having(
                (f) => f.message,
                'message',
                AssistantFailure.mealPlanFailedMessage,
              ),
        ),
      );
    });
  });

  group(
    'AC-11, AC-12: chuyển, đổi, gộp món (máy chủ làm trong một giao dịch)',
    () {
      final entryId = _uuid(_recipe2);

      test('chuyển một món: gửi đúng món, ngày 12:00 và tên bữa', () async {
        await repository.changeMeal(
          familyGroupId: _familyA,
          entryId: entryId.uuid,
          dish: const MealDish(recipeId: _recipe1, name: 'Canh chua'),
          date: DateTime(2030, 3, 12),
          mealType: MealType.lunch,
        );

        final sent = plans.changes.single;
        expect(sent.familyGroupId, _uuid(_familyA));
        expect(sent.entryId, entryId);
        expect(sent.dish?.recipeId, _uuid(_recipe1));
        expect(sent.dish?.name, 'Canh chua');
        expect(sent.newDish, isNull);
        expect(sent.scheduledAt, DateTime(2030, 3, 12, 12));
        expect(sent.mealType, 'lunch');
        // Không đọc hay ghi từng bản ghi ở máy khách nữa.
        expect(plans.writes, 0);
      });

      test('không đổi ngày hay bữa thì không gửi ngày và bữa', () async {
        await repository.changeMeal(
          familyGroupId: _familyA,
          entryId: entryId.uuid,
          dish: const MealDish(name: 'A'),
          newDish: const MealDish(name: 'B'),
        );

        final sent = plans.changes.single;
        expect(sent.scheduledAt, isNull);
        expect(sent.mealType, isNull);
        expect(sent.newDish?.name, 'B');
        expect(sent.dish?.recipeId, isNull);
      });

      test('trả merged theo máy chủ', () async {
        plans.mergedResult = true;
        expect(
          await repository.changeMeal(
            familyGroupId: _familyA,
            entryId: entryId.uuid,
            date: _day,
          ),
          isTrue,
        );
      });

      test('entryChanged: câu bảo hỏi lại trợ lý', () async {
        plans.error = protocol.MealPlanChangeException(
          code: protocol.MealPlanChangeErrorCode.entryChanged,
          message: 'x',
        );
        await expectLater(
          repository.changeMeal(
            familyGroupId: _familyA,
            entryId: entryId.uuid,
            date: _day,
          ),
          throwsA(
            isA<AssistantFailure>().having(
              (f) => f.message,
              'message',
              AssistantFailure.mealPlanEntryChangedMessage,
            ),
          ),
        );
      });

      test('notMember và lỗi khác được đổi thành AssistantFailure', () async {
        plans.error = protocol.MealPlanChangeException(
          code: protocol.MealPlanChangeErrorCode.notMember,
          message: 'x',
        );
        await expectLater(
          repository.changeMeal(
            familyGroupId: _familyA,
            entryId: entryId.uuid,
            date: _day,
          ),
          throwsA(
            isA<AssistantFailure>().having(
              (f) => f.kind,
              'kind',
              AssistantFailureKind.notMember,
            ),
          ),
        );

        plans.error = StateError('mạng');
        await expectLater(
          repository.changeMeal(
            familyGroupId: _familyA,
            entryId: entryId.uuid,
            date: _day,
          ),
          throwsA(
            isA<AssistantFailure>().having(
              (f) => f.message,
              'message',
              AssistantFailure.mealPlanUpdateFailedMessage,
            ),
          ),
        );
      });

      test('removeDish gửi đúng món cần bỏ', () async {
        await repository.removeDish(
          familyGroupId: _familyA,
          entryId: entryId.uuid,
          dish: const MealDish(name: 'Cá kho'),
        );

        expect(plans.removedDishes.single.entryId, entryId);
        expect(plans.removedDishes.single.dish.name, 'Cá kho');
      });

      test('removeDish gặp lỗi thì báo câu xóa lịch ăn', () async {
        plans.error = StateError('mạng');
        await expectLater(
          repository.removeDish(
            familyGroupId: _familyA,
            entryId: entryId.uuid,
            dish: const MealDish(name: 'Cá kho'),
          ),
          throwsA(
            isA<AssistantFailure>().having(
              (f) => f.message,
              'message',
              AssistantFailure.mealPlanDeleteFailedMessage,
            ),
          ),
        );
      });
    },
  );

  group('AC-10: xóa bữa trong lịch ăn', () {
    test('xóa đúng bản ghi của gia đình mình', () async {
      final keep = plans.seed(_entry(type: MealType.lunch));
      final target = plans.seed(_entry());

      await repository.deleteMealPlanEntry(
        familyGroupId: _familyA,
        entryId: target.id!.uuid,
      );

      expect(plans.entries.map((e) => e.id), [keep.id]);
    });

    test('bản ghi của gia đình khác: notMember, không xóa', () async {
      final target = plans.seed(_entry(family: _familyB));
      await expectLater(
        repository.deleteMealPlanEntry(
          familyGroupId: _familyA,
          entryId: target.id!.uuid,
        ),
        throwsA(
          isA<AssistantFailure>().having(
            (f) => f.kind,
            'kind',
            AssistantFailureKind.notMember,
          ),
        ),
      );
      expect(plans.entries, hasLength(1));
    });

    test('không có bản ghi: câu xóa lịch ăn mặc định', () async {
      await expectLater(
        repository.deleteMealPlanEntry(
          familyGroupId: _familyA,
          entryId: _recipe1,
        ),
        // Fake `getById` ném khi không tìm thấy.
        throwsA(
          isA<AssistantFailure>().having(
            (f) => f.message,
            'message',
            AssistantFailure.mealPlanDeleteFailedMessage,
          ),
        ),
      );
    });
  });
}
