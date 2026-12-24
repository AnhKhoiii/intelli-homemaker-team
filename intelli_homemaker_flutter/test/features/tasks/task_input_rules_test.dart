import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_draft.dart';
import 'package:intelli_homemaker_flutter/features/tasks/domain/task_item.dart';

void main() {
  group('findTaskInputIssue', () {
    test('empty or blank title is checked first', () {
      expect(
        findTaskInputIssue(title: '  ', quantity: -1),
        TaskInputIssue.emptyTitle,
      );
    });

    test('null quantity is valid', () {
      expect(findTaskInputIssue(title: 'Mua sữa'), isNull);
    });

    test('zero, negative and non finite quantities are invalid', () {
      for (final q in [0.0, -3.0, double.nan, double.infinity]) {
        expect(
          findTaskInputIssue(title: 'Mua sữa', quantity: q),
          TaskInputIssue.invalidQuantity,
        );
      }
    });

    test('TaskDraft.validate keeps its messages', () {
      expect(
        () => const TaskDraft(title: ' ', scope: TaskScope.family).validate(),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            'Task title must not be empty',
          ),
        ),
      );
    });
  });
}
