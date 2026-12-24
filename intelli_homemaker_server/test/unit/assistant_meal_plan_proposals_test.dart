// Đề xuất sửa và bỏ món của lịch ăn (AC-10, AC-13, AC-14, AC-16 của spec 0009).
import 'dart:convert';

import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/assistant_context.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/assistant_parse.dart';

// "Hôm nay" là 2026-12-16 giờ Việt Nam.
final DateTime _now = DateTime.utc(2026, 12, 16, 3);
final UuidValue _twoId = const Uuid().v7obj();
final UuidValue _oneId = const Uuid().v7obj();
final UuidValue _emptyId = const Uuid().v7obj();
final UuidValue _canhChuaId = const Uuid().v7obj();

MealRecipe _dish(String name, {UuidValue? id}) =>
    MealRecipe(id: id, name: name, ingredients: [], step: []);

IndexedMealPlan _plan(String ref, UuidValue id, List<MealRecipe> meals) =>
    IndexedMealPlan(
      ref: ref,
      entry: MealPlanEntry(
        id: id,
        familyGroupId: const Uuid().v7obj(),
        description: 'dinner',
        scheduledAt: DateTime.utc(2026, 12, 20, 5),
        meals: meals,
      ),
    );

final List<IndexedMealPlan> _plans = [
  _plan('M1', _twoId, [_dish('Canh chua', id: _canhChuaId), _dish('Cá kho')]),
  _plan('M2', _oneId, [_dish('Phở bò')]),
  _plan('M3', _emptyId, []),
];

Map<String, Object?> _entry(
  String type, {
  String targetRef = 'M1',
  Object? targetDish,
  String name = '',
  Object? ref,
  String date = '',
  String mealType = '',
}) => {
  'type': type,
  'ref': ref,
  'targetRef': targetRef,
  'targetDish': targetDish,
  'name': name,
  'title': null,
  'description': null,
  'missing': <String>[],
  'date': date,
  'mealType': mealType,
  'isCompleted': null,
};

List<AssistantAction> _parse(
  List<Map<String, Object?>> actions, {
  bool allowUnsaved = false,
  List<SuggestionCandidate> candidates = const [],
}) => parseReply(
  jsonEncode({
    'text': 'Ok',
    'allergyApplied': false,
    'suggestions': <Object?>[],
    'actions': actions,
  }),
  candidates: candidates,
  expiringSoon: const [],
  now: _now,
  mealPlans: _plans,
  allowUnsavedMealPlan: allowUnsaved,
).actions;

void main() {
  group('updateMealPlan (AC-10, AC-14)', () {
    test('moves one named dish and lists the dishes that stay', () {
      final actions = _parse([
        _entry(
          'updateMealPlan',
          targetDish: 'Canh chua',
          date: '2026-12-21',
          mealType: 'lunch',
        ),
      ]);

      final action = actions.single;
      expect(action.targetId, _twoId);
      expect(action.targetDish?.name, 'Canh chua');
      expect(action.targetDish?.recipeId, _canhChuaId);
      expect(action.newDish, isNull);
      expect(action.keptDishes, ['Cá kho']);
      expect(action.date, '2026-12-21');
      expect(action.mealType, 'lunch');
    });

    test('matches the dish name ignoring case and accents', () {
      expect(
        _parse([
          _entry('updateMealPlan', targetDish: 'CANH CHUA', date: '2026-12-21'),
        ]).single.targetDish?.name,
        'Canh chua',
      );
      expect(
        _parse([
          _entry('updateMealPlan', targetDish: 'ca kho', date: '2026-12-21'),
        ]).single.targetDish?.name,
        'Cá kho',
      );
    });

    test('an unknown targetDish drops the whole proposal', () {
      expect(
        _parse([
          _entry('updateMealPlan', targetDish: 'Bún bò', date: '2026-12-21'),
        ]),
        isEmpty,
      );
    });

    test('a meal with two dishes and a new dish but no target is dropped', () {
      expect(
        _parse([_entry('updateMealPlan', name: 'Lẩu')], allowUnsaved: true),
        isEmpty,
      );
    });

    test('a one dish meal swaps its only dish', () {
      final action = _parse([
        _entry('updateMealPlan', targetRef: 'M2', name: 'Bún bò'),
      ], allowUnsaved: true).single;

      expect(action.targetDish?.name, 'Phở bò');
      expect(action.newDish?.name, 'Bún bò');
      expect(action.isUnsavedMeal, isTrue);
      expect(action.keptDishes, isEmpty);
    });

    test('an empty meal gets the dish added', () {
      final action = _parse([
        _entry('updateMealPlan', targetRef: 'M3', name: 'Bún bò'),
      ], allowUnsaved: true).single;

      expect(action.targetDish, isNull);
      expect(action.newDish?.name, 'Bún bò');
    });

    test('a free dish needs allowUnsavedMealPlan', () {
      expect(
        _parse([_entry('updateMealPlan', targetRef: 'M3', name: 'Bún bò')]),
        isEmpty,
      );
    });

    test('a new dish already in the meal is the target, not a new dish', () {
      final action = _parse([
        _entry('updateMealPlan', name: 'Cá kho', date: '2026-12-22'),
      ]).single;

      expect(action.targetDish?.name, 'Cá kho');
      expect(action.newDish, isNull);
      expect(action.keptDishes, ['Canh chua']);
    });

    test('naming the target as the new dish is not a swap', () {
      expect(
        _parse([
          _entry('updateMealPlan', targetDish: 'Cá kho', name: 'Cá kho'),
        ]),
        isEmpty,
      );
    });

    test('same date and same slot as stored means no change', () {
      expect(
        _parse([
          _entry(
            'updateMealPlan',
            targetDish: 'Cá kho',
            date: '2026-12-20',
            mealType: 'dinner',
          ),
        ]),
        isEmpty,
      );
    });

    test(
      'a bad date drops the proposal so a dish never moves to a wrong day',
      () {
        expect(
          _parse([
            _entry('updateMealPlan', targetDish: 'Cá kho', date: 'mai nhé'),
          ]),
          isEmpty,
        );
      },
    );

    test('moving a whole meal needs a new date or slot', () {
      final action = _parse([
        _entry('updateMealPlan', date: '2026-12-22'),
      ]).single;

      expect(action.targetDish, isNull);
      expect(action.date, '2026-12-22');
    });

    test('two proposals for two dishes of one meal both stay', () {
      final actions = _parse([
        _entry('updateMealPlan', targetDish: 'Canh chua', date: '2026-12-21'),
        _entry('updateMealPlan', targetDish: 'Cá kho', date: '2026-12-21'),
      ]);

      expect(actions, hasLength(2));
    });
  });

  group('deleteMealPlan (AC-13, AC-14)', () {
    test('without targetDish deletes the whole meal', () {
      final action = _parse([_entry('deleteMealPlan')]).single;

      expect(action.targetDish, isNull);
      expect(action.targetId, _twoId);
    });

    test('with targetDish removes only that dish', () {
      final action = _parse([
        _entry('deleteMealPlan', targetDish: 'Cá kho'),
      ]).single;

      expect(action.targetDish?.name, 'Cá kho');
      expect(action.keptDishes, ['Canh chua']);
    });

    test('an unknown targetDish never falls back to deleting the meal', () {
      expect(
        _parse([_entry('deleteMealPlan', targetDish: 'Món lạ')]),
        isEmpty,
      );
    });

    test('two removals of two dishes are two proposals', () {
      final actions = _parse([
        _entry('deleteMealPlan', targetDish: 'Canh chua'),
        _entry('deleteMealPlan', targetDish: 'Cá kho'),
      ]);

      expect(actions, hasLength(2));
    });
  });
}
