import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/assistant/application/action_proposal_controller.dart';
import 'package:intelli_homemaker_flutter/features/assistant/data/mock_assistant_repository.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/assistant_failure.dart';
import 'package:intelli_homemaker_flutter/features/assistant/domain/chat_message.dart';

AssistantActionView _action() => AssistantActionView(
  kind: AssistantActionKind.updateTask,
  meal: const MealSuggestionView(name: 'Rửa bát'),
  targetId: 'task-1',
);

void main() {
  late MockAssistantRepository repository;
  late ActionProposalController controller;
  var current = true;

  setUp(() {
    repository = MockAssistantRepository(consented: true);
    current = true;
    controller = ActionProposalController(
      mealPlans: repository,
      familyGroupId: 'family-a',
      isFamilyCurrent: () => current,
    );
  });

  tearDown(() => controller.dispose());

  test('bấm hai lần chỉ chạy một lần', () async {
    final action = _action();
    final gate = Completer<void>();
    var runs = 0;
    Future<String> execute(String _) async {
      runs++;
      await gate.future;
      return 'xong';
    }

    final first = controller.run(
      action,
      execute: execute,
      fallbackErrorMessage: 'lỗi',
    );
    expect(action.status, ActionStatus.working);
    final second = await controller.run(
      action,
      execute: execute,
      fallbackErrorMessage: 'lỗi',
    );
    expect(second, (done: false, message: ''));

    gate.complete();
    expect(await first, (done: true, message: 'xong'));
    expect(runs, 1);
    expect(action.status, ActionStatus.done);
    expect(action.note, 'xong');

    // Đã xong thì không chạy lại.
    final third = await controller.run(
      action,
      execute: execute,
      fallbackErrorMessage: 'lỗi',
    );
    expect(third, (done: false, message: ''));
    expect(runs, 1);
  });

  test('lỗi lạ dùng câu mặc định, rồi thử lại được', () async {
    final action = _action();
    var fail = true;
    Future<String> execute(String _) async {
      if (fail) throw StateError('hỏng');
      return 'xong';
    }

    final failed = await controller.run(
      action,
      execute: execute,
      fallbackErrorMessage: 'câu mặc định',
    );
    expect(failed, (done: false, message: 'câu mặc định'));
    expect(action.status, ActionStatus.failed);
    expect(action.note, 'câu mặc định');

    fail = false;
    final retried = await controller.run(
      action,
      execute: execute,
      fallbackErrorMessage: 'câu mặc định',
    );
    expect(retried.done, isTrue);
    expect(action.status, ActionStatus.done);
  });

  test('AssistantFailure dùng câu của nó', () async {
    final action = _action();
    final result = await controller.run(
      action,
      execute: (_) async => throw const AssistantFailure(
        AssistantFailureKind.notMember,
        'câu riêng',
      ),
      fallbackErrorMessage: 'câu mặc định',
    );
    expect(result.message, 'câu riêng');
  });

  test('gia đình đã đổi thì không chạy và báo lỗi', () async {
    final action = _action();
    current = false;
    var ran = false;
    final result = await controller.run(
      action,
      execute: (_) async {
        ran = true;
        return 'xong';
      },
      fallbackErrorMessage: 'lỗi',
    );
    expect(ran, isFalse);
    expect(result.message, AssistantFailure.familyChangedMessage);
    expect(action.status, ActionStatus.failed);
  });

  test('không có gia đình thì cũng bị từ chối', () async {
    final noFamily = ActionProposalController(
      mealPlans: repository,
      familyGroupId: null,
      isFamilyCurrent: () => true,
    );
    addTearDown(noFamily.dispose);
    expect(noFamily.hasFamily, isFalse);
    expect(noFamily.isFamilyCurrent, isFalse);
    final result = await noFamily.run(
      _action(),
      execute: (_) async => 'xong',
      fallbackErrorMessage: 'lỗi',
    );
    expect(result.message, AssistantFailure.familyChangedMessage);
  });

  test('đóng màn trong lúc chờ thì kết quả về sau không ném lỗi', () async {
    final closing = ActionProposalController(
      mealPlans: repository,
      familyGroupId: 'family-a',
      isFamilyCurrent: () => true,
    );
    final action = _action();
    final gate = Completer<void>();
    final pending = closing.run(
      action,
      execute: (_) async {
        await gate.future;
        return 'xong';
      },
      fallbackErrorMessage: 'lỗi',
    );
    closing.dispose();
    gate.complete();
    expect((await pending).done, isTrue);
    expect(action.status, ActionStatus.done);
  });

  test('markDone và markFailed đặt trạng thái và câu ghi chú', () {
    final action = _action();
    controller.markFailed(action, 'hỏng rồi');
    expect(action.status, ActionStatus.failed);
    expect(action.note, 'hỏng rồi');
    controller.markDone(action, 'ổn rồi');
    expect(action.status, ActionStatus.done);
    expect(action.note, 'ổn rồi');
  });
}
