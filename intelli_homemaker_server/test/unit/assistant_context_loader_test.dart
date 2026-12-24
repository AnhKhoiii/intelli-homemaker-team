import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart' show Uuid;
import 'package:test/test.dart';
import 'package:intelli_homemaker_server/src/services/assistant/prompt/assistant_prompt_builder.dart';
import 'package:intelli_homemaker_server/src/services/assistant/prompt/assistant_context_formatter.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/context_fetch_request.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/assistant_context.dart';

void main() {
  // 10:00 ngày 05/12/2026 giờ Việt Nam.
  final now = DateTime.utc(2026, 12, 5, 3);

  group('AssistantContextLoader formatting', () {
    test(
      'formats meal plans with M refs and hides IDs and family names',
      () {
        final entryId = const Uuid().v7obj();
        final familyId = const Uuid().v7obj();
        final recipeId = const Uuid().v7obj();
        final mealPlans = [
          IndexedMealPlan(
            ref: 'M1',
            entry: MealPlanEntry(
              id: entryId,
              familyGroupId: familyId,
              familyGroup: FamilyGroup(
                id: familyId,
                name: 'Gia đình Bí Mật',
                createById: 1,
              ),
              description: 'dinner',
              // 12:00 giờ VN ngày 06/12/2026
              scheduledAt: DateTime.utc(2026, 12, 6, 5),
              meals: [
                MealRecipe(
                  id: recipeId,
                  name: 'Canh\n• chua cá',
                  isPublic: false,
                  ingredients: [],
                  step: [],
                ),
              ],
            ),
          ),
        ];

        final text = AssistantContextFormatter.mealPlans(mealPlans);

        expect(text, contains('M1. 2026-12-06 (06/12/2026)'));
        expect(text, contains('bữa tối'));
        expect(text, contains('Canh chua cá'));
        expect(text, isNot(contains(entryId.uuid)));
        expect(text, isNot(contains(familyId.uuid)));
        expect(text, isNot(contains(recipeId.uuid)));
        expect(text, isNot(contains('Gia đình Bí Mật')));
      },
    );

    test(
      'formats tasks with T refs, strips [PERSONAL]/[DONE], and never leaks people',
      () {
        final taskId = const Uuid().v7obj();
        final familyId = const Uuid().v7obj();
        final foodId = const Uuid().v7obj();
        final tasks = [
          IndexedFamilyTask(
            ref: 'T1',
            task: FamilyTask(
              id: taskId,
              name: 'Đi chợ\n• sáng',
              description: '[PERSONAL] [DONE] Mua dứa và hành lá',
              items: [
                FoodItemInstance(
                  foodItem: FoodItem(id: foodId, name: 'Dứa'),
                  quantity: 2,
                ),
              ],
              familyGroupId: familyId,
              assignedToId: 99,
              assignedToName: 'Nguyễn Văn Bí Mật',
              createById: 88,
              dueDate: DateTime.utc(2026, 12, 6, 5),
            ),
            cleanDescription: cleanTaskDescription(
              '[PERSONAL] [DONE] Mua dứa và hành lá',
            ),
            isCompleted: true,
          ),
        ];

        final text = AssistantContextFormatter.tasks(tasks);

        expect(text, contains('T1. [đã xong] Đi chợ sáng'));
        expect(text, contains('hạn 2026-12-06'));
        expect(text, contains('Mua dứa và hành lá'));
        expect(text, contains('Dứa'));
        expect(text, isNot(contains('[PERSONAL]')));
        expect(text, isNot(contains('[DONE]')));
        expect(text, isNot(contains('Nguyễn Văn Bí Mật')));
        expect(text, isNot(contains(taskId.uuid)));
        expect(text, isNot(contains(familyId.uuid)));
        expect(text, isNot(contains(foodId.uuid)));
      },
    );

    test('formats monthly stats without leaking IDs', () {
      final foodId = const Uuid().v7obj();
      final stats = [
        FridgeFoodMonthlyStat(
          foodItem: FoodItem(id: foodId, name: 'Thịt\nheo'),
          unitName: 'kg',
          openingQuantity: 1,
          totalAdded: 2.5,
          totalConsumed: 1.5,
          closingQuantity: 2,
          entries: const [],
        ),
      ];

      final text = AssistantContextFormatter.monthlyStats(stats);

      expect(text, contains('Thịt heo (kg)'));
      expect(text, contains('đầu kỳ 1'));
      expect(text, contains('thêm 2,5'));
      expect(text, contains('dùng 1,5'));
      expect(text, contains('cuối kỳ 2'));
      expect(text, isNot(contains(foodId.uuid)));
    });

    test(
      'buildSystemPrompt includes >200 fridge note, meal plans, tasks, stats, '
      'and allowUnsavedMealPlan',
      () {
        final familyId = const Uuid().v7obj();
        final unitId = const Uuid().v7obj();
        final unit = MeasuringUnit(
          id: unitId,
          name: 'cái',
          baseUnitId: unitId,
          scaleFactor: 1,
        );
        final allItems = [
          for (var i = 1; i <= 205; i++)
            FridgeItem(
              familyId: familyId,
              foodItemId: const Uuid().v7obj(),
              foodItem: FoodItem(name: 'Món $i'),
              measuringUnitId: unitId,
              measuringUnit: unit,
              quantity: 1,
            ),
        ];

        final bundle = AssistantContextBundle(
          allFridgeItems: allItems,
          promptFridgeItems: allItems.take(200).toList(),
          mealPlans: [
            IndexedMealPlan(
              ref: 'M1',
              entry: MealPlanEntry(
                familyGroupId: familyId,
                description: 'lunch',
                scheduledAt: DateTime.utc(2026, 12, 5, 5),
                meals: [
                  MealRecipe(
                    name: 'Cơm tấm',
                    isPublic: false,
                    ingredients: [],
                    step: [],
                  ),
                ],
              ),
            ),
          ],
          tasks: [
            IndexedFamilyTask(
              ref: 'T1',
              task: FamilyTask(
                name: 'Mua gạo',
                description: '[PERSONAL] Mua 5kg',
                items: [],
                familyGroupId: familyId,
                assignedToId: 1,
                createById: 1,
              ),
              cleanDescription: 'Mua 5kg',
              isCompleted: false,
            ),
          ],
          monthlyStats: [
            FridgeFoodMonthlyStat(
              foodItem: FoodItem(name: 'Gạo'),
              unitName: 'kg',
              openingQuantity: 5,
              totalAdded: 0,
              totalConsumed: 2,
              closingQuantity: 3,
              entries: const [],
            ),
          ],
          statsYear: 2026,
          statsMonth: 12,
          allowUnsavedMealPlan: true,
        );

        final prompt = const AssistantPromptBuilder().build(
          bundle.promptFridgeItems,
          now,
          bundle: bundle,
        );

        expect(prompt, contains('200/205'));
        expect(prompt, contains('fullFridge'));
        expect(prompt, contains('M1. 2026-12-05'));
        expect(prompt, contains('Cơm tấm'));
        expect(prompt, contains('T1. [đang mở] Mua gạo'));
        expect(prompt, contains('Mua 5kg'));
        expect(prompt, isNot(contains('[PERSONAL]')));
        expect(prompt, contains('Thống kê tủ lạnh tháng 12/2026'));
        expect(prompt, contains('Gạo (kg)'));
        expect(prompt, contains('allowUnsavedMealPlan: true'));
      },
    );
  });

  group('AssistantContextLoader.parseFetchRequests', () {
    test('limits to at most 2 valid requests and skips malformed entries', () {
      final parsed = parseFetchRequests([
        'not-a-map',
        {'kind': 'unknownKind'},
        {'kind': 'fullFridge'},
        {'kind': 'allTasks', 'includeCompleted': true},
        {'kind': 'monthlyStats', 'year': 2026, 'month': 11},
      ], now: now);

      expect(parsed, hasLength(2));
      expect(parsed[0].kind, ContextFetchKind.fullFridge);
      expect(parsed[1].kind, ContextFetchKind.allTasks);
      expect(parsed[1].includeCompleted, isTrue);
    });

    test('clamps mealPlanRange over 60 days and skips invalid ranges', () {
      final parsed = parseFetchRequests([
        // > 60 ngày -> cắt còn 60 ngày từ fromDate.
        {
          'kind': 'mealPlanRange',
          'fromDate': '2026-12-01',
          'toDate': '2027-04-01',
        },
        // toDate < fromDate -> bỏ qua.
        {
          'kind': 'mealPlanRange',
          'fromDate': '2026-12-10',
          'toDate': '2026-12-05',
        },
        // Ngày không có thật -> bỏ qua.
        {
          'kind': 'mealPlanRange',
          'fromDate': '2026-02-30',
          'toDate': '2026-03-05',
        },
      ], now: now);

      expect(parsed, hasLength(1));
      expect(parsed.single.kind, ContextFetchKind.mealPlanRange);
      expect(parsed.single.fromDate, '2026-12-01');
      expect(parsed.single.toDate, '2027-01-30');
    });

    test('ignores monthlyStats outside 24 months or in the future', () {
      final parsed = parseFetchRequests([
        // Ngoài 24 tháng (2024-11 so với 2026-12 là 25 tháng).
        {'kind': 'monthlyStats', 'year': 2024, 'month': 11},
        // Tương lai.
        {'kind': 'monthlyStats', 'year': 2027, 'month': 1},
        // Tháng sai.
        {'kind': 'monthlyStats', 'year': 2026, 'month': 13},
        // Đúng mốc 24 tháng gần nhất (2024-12).
        {'kind': 'monthlyStats', 'year': 2024, 'month': 12},
        // Tháng trước (2026-11).
        {'kind': 'monthlyStats', 'year': 2026, 'month': 11},
      ], now: now);

      expect(parsed, hasLength(2));
      expect((parsed[0].year, parsed[0].month), (2024, 12));
      expect((parsed[1].year, parsed[1].month), (2026, 11));
    });
  });
}
