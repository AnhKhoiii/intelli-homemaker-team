// Đề xuất công việc quá hạn và câu báo khi mất thẻ (AC-7, AC-8, AC-9 của
// spec 0009).
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/assistant/actions/assistant_action_registry.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/assistant_context.dart';
import 'package:intelli_homemaker_server/src/services/assistant/reply/assistant_reply_parser.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/assistant_parse.dart';

// "Hôm nay" là 2026-12-16 giờ Việt Nam.
final DateTime _now = DateTime.utc(2026, 12, 16, 3);
final UuidValue _taskId = const Uuid().v7obj();

IndexedFamilyTask _task({
  DateTime? dueDate,
  String name = 'Lau bếp',
  String description = 'Dọn dẹp sau bữa tối',
  bool isCompleted = false,
}) => IndexedFamilyTask(
  ref: 'T1',
  task: FamilyTask(
    id: _taskId,
    familyGroupId: const Uuid().v7obj(),
    assignedToId: 1,
    createById: 1,
    name: name,
    description: description,
    dueDate: dueDate,
    items: const [],
  ),
  cleanDescription: description,
  isCompleted: isCompleted,
);

Map<String, Object?> _entry(
  String type, {
  Object? date = '',
  Object? title,
  Object? description,
  Object? isCompleted,
  List<String> missing = const [],
}) => {
  'type': type,
  'ref': null,
  'targetRef': 'T1',
  'name': '',
  'title': title,
  'description': description,
  'missing': missing,
  'date': date,
  'mealType': '',
  'isCompleted': isCompleted,
};

String _json(List<Map<String, Object?>> actions, {String text = 'Ok'}) {
  final encoded = actions
      .map(
        (a) =>
            '{${a.entries.map((e) => '"${e.key}":${_value(e.value)}').join(',')}}',
      )
      .join(',');
  return '{"text":"$text","allergyApplied":false,"suggestions":[],'
      '"actions":[$encoded]}';
}

String _value(Object? v) => switch (v) {
  null => 'null',
  bool b => '$b',
  List l => '[${l.map(_value).join(',')}]',
  _ => '"$v"',
};

List<AssistantAction> _parse(
  List<Map<String, Object?>> actions, {
  IndexedFamilyTask? task,
}) => parseReply(
  _json(actions),
  candidates: const [],
  expiringSoon: const [],
  now: _now,
  tasks: [task ?? _task()],
).actions;

void main() {
  group('deleteTask (AC-7)', () {
    for (final date in ['2020-01-01', '2026-12-10', 'rác', '2099-01-01', '']) {
      test('shows a card whatever date the AI wrote: "$date"', () {
        final actions = _parse([_entry('deleteTask', date: date)]);

        expect(actions, hasLength(1));
        expect(actions.single.targetId, _taskId);
        expect(actions.single.date, '');
      });
    }
  });

  group('updateTask (AC-8)', () {
    final overdue = DateTime.utc(2026, 12, 9, 17);

    test('copying the stored due date means no change of due date', () {
      final actions = _parse(
        [_entry('updateTask', date: '2026-12-10', title: 'Lau bếp sạch')],
        task: _task(dueDate: overdue),
      );

      expect(actions, hasLength(1));
      expect(actions.single.date, '');
      expect(actions.single.title, 'Lau bếp sạch');
    });

    test('another past date is ignored but the rest of the edit stays', () {
      final actions = _parse(
        [_entry('updateTask', date: '2026-12-01', description: 'Mới')],
        task: _task(dueDate: overdue),
      );

      expect(actions.single.date, '');
      expect(actions.single.description, 'Mới');
    });

    test('garbage date is ignored but the edit stays', () {
      final actions = _parse([
        _entry('updateTask', date: 'mai nhé', isCompleted: true),
      ]);

      expect(actions.single.date, '');
      expect(actions.single.isCompleted, isTrue);
    });

    test('a valid future date is kept', () {
      final actions = _parse([_entry('updateTask', date: '2026-12-20')]);

      expect(actions.single.date, '2026-12-20');
    });

    test('only missing is not a change, so there is no card', () {
      expect(
        _parse([
          _entry('updateTask', missing: ['Cà chua']),
        ]),
        isEmpty,
      );
    });

    test('repeating the stored name, description and state is no change', () {
      expect(
        _parse([
          _entry(
            'updateTask',
            title: 'Lau bếp',
            description: 'Dọn dẹp sau bữa tối',
            isCompleted: false,
          ),
        ]),
        isEmpty,
      );
    });

    test('a different state alone is a change', () {
      final actions = _parse([_entry('updateTask', isCompleted: true)]);

      expect(actions.single.isCompleted, isTrue);
    });
  });

  group('droppedActions (AC-9)', () {
    ParsedReply parse(List<Map<String, Object?>> actions) =>
        AssistantReplyParser(AssistantActionRegistry.standard).parse(
          _json(actions),
          candidates: const [],
          expiringSoon: const [],
          userMessages: const [],
          now: _now,
          tasks: [_task()],
        );

    test('counts unknown types and handlers that return null', () {
      final parsed = parse([
        _entry('khongTonTai'),
        _entry('updateTask'),
        _entry('deleteTask'),
      ]);

      expect(parsed.reply.actions, hasLength(1));
      expect(parsed.droppedActions, 2);
    });

    test('does not count duplicates', () {
      final parsed = parse([_entry('deleteTask'), _entry('deleteTask')]);

      expect(parsed.reply.actions, hasLength(1));
      expect(parsed.droppedActions, 0);
    });

    test('an empty lead-in with every action dropped is still bad_json', () {
      expect(
        () => AssistantReplyParser(AssistantActionRegistry.standard).parse(
          _json([_entry('updateTask')], text: ''),
          candidates: const [],
          expiringSoon: const [],
          userMessages: const [],
          now: _now,
          tasks: [_task()],
        ),
        throwsA(anything),
      );
    });
  });
}
