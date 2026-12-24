import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;
import 'package:intelli_homemaker_flutter/features/assistant/data/assistant_repositories.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/serverpod/serverpod_assistant_repositories.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_action.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_failure.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/fridge_proposal.dart';
import 'package:intelli_homemaker_flutter/features/meal_plan/domain/meal_type.dart';

import '../support/fake_assistant_client.dart';

/// Bộ test chung của spec 0008, bảng "Hợp đồng chung". Chạy trên cả bản Mock
/// và bản Serverpod (client giả), nên hai bản dùng thay nhau được.
const _familyId = '018e0000-0000-7000-8000-0000000000a1';
const _otherFamilyId = '018e0000-0000-7000-8000-0000000000a2';
const _missingId = '018e0000-0000-7000-8000-0000000000ee';
const _recipeId = '018e0000-0000-7000-8000-0000000000b1';

/// Một bản cài đặt đang được kiểm, kèm cách đổi gia đình đang chọn.
class _Subject {
  _Subject(this.repos, this.selectFamily, {this.client});

  final AssistantRepositories repos;
  final void Function(String? familyId) selectFamily;

  /// Chỉ có ở bản Serverpod.
  final FakeClient? client;
}

_Subject _mock() {
  final mock = MockAssistantRepository()..familyId = _familyId;
  return _Subject(mock.asRepositories, (id) {
    mock.hasActiveFamily = id != null;
    if (id != null) mock.familyId = id;
  });
}

_Subject _serverpod() {
  final client = FakeClient();
  String? active = _familyId;
  final repos = serverpodAssistantRepositories(
    client: client,
    activeFamilyGroupIdProvider: () {
      final id = active;
      return id == null ? null : protocol.UuidValue.fromString(id);
    },
  );
  return _Subject(repos, (id) => active = id, client: client);
}

FridgeProposal _proposal() => FridgeProposal(
  familyGroupId: _familyId,
  applyKey: '018e0000-0000-7000-8000-0000000000c1',
  lines: [
    FridgeProposalLine(
      name: 'Thịt heo',
      foodItemId: '018e0000-0000-7000-8000-0000000000f1',
      quantity: 1,
      unitId: '018e0000-0000-7000-8000-000000000004',
      unitName: 'kg',
    ),
  ],
);

Matcher _failure(AssistantFailureKind kind) =>
    isA<AssistantFailure>().having((e) => e.kind, 'kind', kind);

void main() {
  final subjects = <String, _Subject Function()>{
    'Mock': _mock,
    'Serverpod': _serverpod,
  };

  for (final entry in subjects.entries) {
    group('AC-3: Hợp đồng chung trên ${entry.key}', () {
      late _Subject s;
      setUp(() => s = entry.value());

      test(
        'chưa chọn gia đình: ask và listConversations báo notMember',
        () async {
          s.selectFamily(null);
          await expectLater(
            s.repos.chat.ask(question: 'xin chào'),
            throwsA(_failure(AssistantFailureKind.notMember)),
          );
          await expectLater(
            s.repos.conversations.listConversations(),
            throwsA(_failure(AssistantFailureKind.notMember)),
          );
        },
      );

      test('notMember thắng mã cuộc trò chuyện sai dạng', () async {
        s.selectFamily(null);
        await expectLater(
          s.repos.chat.ask(conversationId: 'không-phải-mã', question: 'hi'),
          throwsA(_failure(AssistantFailureKind.notMember)),
        );
      });

      test(
        'cuộc trò chuyện không có hoặc mã sai dạng báo conversationNotFound',
        () async {
          for (final id in [_missingId, 'không-phải-mã']) {
            await expectLater(
              s.repos.chat.ask(conversationId: id, question: 'hi'),
              throwsA(_failure(AssistantFailureKind.conversationNotFound)),
            );
            await expectLater(
              s.repos.conversations.loadConversation(id),
              throwsA(_failure(AssistantFailureKind.conversationNotFound)),
            );
            await expectLater(
              s.repos.conversations.deleteConversation(id),
              throwsA(_failure(AssistantFailureKind.conversationNotFound)),
            );
          }
        },
      );

      test(
        'ask lần đầu trả conversationId và cuộc đó đứng đầu danh sách',
        () async {
          await s.repos.chat.ask(question: 'cuộc cũ');
          final answer = await s.repos.chat.ask(question: 'cuộc mới');
          expect(answer.conversationId, isNotNull);
          final list = await s.repos.conversations.listConversations();
          expect(list.first.id, answer.conversationId);
          expect(list, hasLength(2));
        },
      );

      test('danh sách chỉ có cuộc của gia đình đang chọn', () async {
        await s.repos.chat.ask(question: 'của nhà một');
        s.selectFamily(_otherFamilyId);
        expect(await s.repos.conversations.listConversations(), isEmpty);
      });

      test('hết lượt thì ask báo quotaExceeded', () async {
        for (var i = 0; i < 20; i++) {
          await s.repos.chat.ask(question: 'câu $i');
        }
        await expectLater(
          s.repos.chat.ask(question: 'câu thừa'),
          throwsA(_failure(AssistantFailureKind.quotaExceeded)),
        );
      });

      test('getQuota giảm đúng 1 sau một câu hỏi', () async {
        final before = await s.repos.chat.getQuota();
        await s.repos.chat.ask(question: 'một câu');
        final after = await s.repos.chat.getQuota();
        expect(after.remaining, before.remaining - 1);
      });

      test('đồng ý rồi rút: trạng thái false và danh sách trống', () async {
        final recipient = (await s.repos.consents.getConsentStatus()).recipient;
        await s.repos.consents.giveConsent(recipient.id);
        expect((await s.repos.consents.getConsentStatus()).granted, isTrue);
        await s.repos.chat.ask(question: 'có lịch sử');
        await s.repos.consents.revokeConsent();
        expect((await s.repos.consents.getConsentStatus()).granted, isFalse);
        expect(await s.repos.conversations.listConversations(), isEmpty);
      });

      test(
        'thêm cùng một món vào cùng bữa hai lần: lần hai alreadyPlanned',
        () async {
          final date = DateTime(2026, 5, 4);
          Future<MealPlanAddResult> add(String? recipeId, String name) =>
              s.repos.mealPlans.addRecipeToMealPlan(
                familyGroupId: _familyId,
                recipeId: recipeId,
                recipeName: name,
                date: date,
                mealType: MealType.lunch,
              );
          expect(await add(_recipeId, 'Canh chua'), MealPlanAddResult.added);
          expect(
            await add(_recipeId, 'Canh chua'),
            MealPlanAddResult.alreadyPlanned,
          );
          expect(await add(null, 'Cơm Tấm'), MealPlanAddResult.added);
          expect(
            await add(null, 'cơm tấm'),
            MealPlanAddResult.alreadyPlanned,
          );
        },
      );

      test('đổi cài đặt trả giá trị mới và đọc lại đúng giá trị đó', () async {
        expect(await s.repos.settings.getAllowUnsavedMealPlan(), isFalse);
        expect(await s.repos.settings.updateAllowUnsavedMealPlan(true), isTrue);
        expect(await s.repos.settings.getAllowUnsavedMealPlan(), isTrue);
      });

      test('searchFoods không khớp thì trả danh sách rỗng', () async {
        expect(await s.repos.fridge.searchFoods('không có món này'), isEmpty);
        expect(await s.repos.fridge.searchFoods('thịt'), isNotEmpty);
      });
    });
  }

  group('Hợp đồng chung: lỗi mạng (chỉ bản Serverpod)', () {
    late _Subject s;
    late FakeClient client;
    setUp(() {
      s = _serverpod();
      client = s.client!;
    });

    test(
      'mọi hàm trả Future lỗi AssistantFailure, không ném ngay lúc gọi',
      () async {
        client.assistant.error = Exception('mất mạng');
        client.foodItem.error = Exception('mất mạng');
        client.mealPlanEntry.error = Exception('mất mạng');
        final calls = <String, Future<Object?> Function()>{
          'getConsentStatus': s.repos.consents.getConsentStatus,
          'giveConsent': () => s.repos.consents.giveConsent('gemini'),
          'revokeConsent': s.repos.consents.revokeConsent,
          'ask': () => s.repos.chat.ask(question: 'hi'),
          'getQuota': s.repos.chat.getQuota,
          'listConversations': s.repos.conversations.listConversations,
          'loadConversation': () =>
              s.repos.conversations.loadConversation(_missingId),
          'deleteConversation': () =>
              s.repos.conversations.deleteConversation(_missingId),
          'searchFoods': () => s.repos.fridge.searchFoods('thịt'),
          'addRecipeToMealPlan': () => s.repos.mealPlans.addRecipeToMealPlan(
            familyGroupId: _familyId,
            recipeName: 'Cơm',
            date: DateTime(2026, 5, 4),
            mealType: MealType.lunch,
          ),
          'changeMeal': () => s.repos.mealPlans.changeMeal(
            familyGroupId: _familyId,
            entryId: _missingId,
            date: DateTime(2026, 5, 4),
          ),
          'removeDish': () => s.repos.mealPlans.removeDish(
            familyGroupId: _familyId,
            entryId: _missingId,
            dish: const MealDish(name: 'Cơm'),
          ),
          'deleteMealPlanEntry': () => s.repos.mealPlans.deleteMealPlanEntry(
            familyGroupId: _familyId,
            entryId: _missingId,
          ),
          'getAllowUnsavedMealPlan': s.repos.settings.getAllowUnsavedMealPlan,
          'updateAllowUnsavedMealPlan': () =>
              s.repos.settings.updateAllowUnsavedMealPlan(true),
        };
        for (final call in calls.entries) {
          final future = call.value();
          await expectLater(
            future,
            throwsA(isA<AssistantFailure>()),
            reason: call.key,
          );
        }
      },
    );

    test('applyFridgeChanges gặp lỗi thì ném FridgeApplyFailure', () async {
      client.fridgeItem.error = Exception('mất mạng');
      await expectLater(
        s.repos.fridge.applyFridgeChanges(_proposal()),
        throwsA(isA<FridgeApplyFailure>()),
      );
    });
  });
}
