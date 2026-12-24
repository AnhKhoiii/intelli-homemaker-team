import 'dart:convert';

import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/ai_chat_client.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'support/auth_helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

class _Ai implements AiChatClient {
  List<Object?> changes = [];
  String? cookedRecipeRef;
  String? system;

  @override
  Future<AiChatResult> complete({
    required String system,
    required List<AssistantChatMessage> messages,
    Map<String, Object?>? responseSchema,
  }) async {
    this.system = system;
    return AiChatResult(
      text: jsonEncode({
        'text': 'Bạn xem thẻ rồi xác nhận nhé.',
        'allergyApplied': false,
        'suggestions': <Object?>[],
        'fridgeChanges': changes,
        'cookedRecipeRef': cookedRecipeRef,
      }),
      stopReason: AiStopReason.completed,
    );
  }
}

Map<String, Object?> _change(
  String name, {
  String kind = 'add',
  Object? quantity = 1,
  String? unit = 'kg',
  String? expiry,
  String? ref,
}) => {
  'kind': kind,
  'ref': ref,
  'name': name,
  'quantity': quantity,
  'unit': unit,
  'expiry': expiry,
};

Matcher _throwsChange(FridgeChangeErrorCode code, [List<int>? indexes]) {
  var matcher = isA<FridgeChangeException>().having(
    (e) => e.code,
    'code',
    code,
  );
  if (indexes != null) {
    matcher = matcher.having((e) => e.lineIndexes, 'lineIndexes', indexes);
  }
  return throwsA(matcher);
}

void main() {
  withServerpod(
    'Cập nhật tủ lạnh từ chat',
    // Cần commit thật để thử khóa chống trùng và transaction.
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      late Session session;
      late _Ai ai;
      late TestSessionBuilder member;
      late int memberId;
      late FamilyGroup family;
      late FoodItem pork;
      late MeasuringUnit kg;
      late MeasuringUnit gram;

      setUp(() async {
        session = sessionBuilder.build();
        ai = _Ai();
        AssistantService.clientFactory = (_) => ai;

        final signedIn = await signedInAs(sessionBuilder);
        member = signedIn.session;
        memberId = (await AppUserService().getOrCreateByAuthUserId(
          session,
          signedIn.authUserId,
        )).id!;
        await endpoints.assistant.giveConsent(member);
        family = await endpoints.familyGroup.create(member, 'Nhà thử');

        final suffix = const Uuid().v4().substring(0, 8);
        pork = await FoodItem.db.insertRow(
          session,
          FoodItem(name: 'Thịt heo $suffix'),
        );
        final unitId = const Uuid().v7obj();
        kg = await MeasuringUnit.db.insertRow(
          session,
          MeasuringUnit(id: unitId, name: 'kg$suffix', baseUnitId: unitId),
        );
        gram = await MeasuringUnit.db.insertRow(
          session,
          MeasuringUnit(
            name: 'g$suffix',
            baseUnitId: kg.id!,
            scaleFactor: 0.001,
          ),
        );
      });

      // Database không tự rollback, nên dọn để không ảnh hưởng test khác.
      tearDown(() async {
        AssistantService.clientFactory = AssistantService.defaultClientFactory;
        await FridgeItem.db.deleteWhere(
          session,
          where: (t) => t.familyId.equals(family.id!),
        );
        await ScheduledNotifyInstance.db.deleteWhere(
          session,
          where: (t) => t.targetId.equals(memberId),
        );
        await FridgeTransaction.db.deleteWhere(
          session,
          where: (t) => t.familyId.equals(family.id!),
        );
        await FoodItem.db.deleteRow(session, pork);
        await MeasuringUnit.db.deleteRow(session, gram);
        await MeasuringUnit.db.deleteRow(session, kg);
      });

      Future<List<FridgeItem>> fridge() => FridgeItem.db.find(
        session,
        where: (t) => t.familyId.equals(family.id!),
      );

      Future<List<FridgeTransaction>> transactions() =>
          FridgeTransaction.db.find(
            session,
            where: (t) => t.familyId.equals(family.id!),
          );

      FridgeChangeInput addLine({
        double quantity = 1,
        UuidValue? foodId,
        DateTime? expiry,
      }) => FridgeChangeInput(
        kind: FridgeChangeKind.add,
        foodItemId: foodId ?? pork.id!,
        quantity: quantity,
        measuringUnitId: kg.id!,
        expiry: expiry,
      );

      test('ask trả thẻ khớp danh mục bỏ dấu và không sửa tủ', () async {
        ai.changes = [
          _change(
            pork.name.toUpperCase().replaceAll('Ị', 'I'),
            unit: kg.name,
            expiry: '2099-03-05',
          ),
          _change('Món lạ không có', quantity: -2, expiry: '2099-02-31'),
          _change('Món lạ để trừ', kind: 'deduct'),
        ];

        final reply = await endpoints.assistant.ask(
          member,
          family.id!,
          null,
          'Tôi vừa mua 1 kg thịt, hạn 05/03/2099',
        );

        final proposal = reply.fridgeProposal!;
        expect(proposal.familyGroupId, family.id);
        expect(proposal.lines, hasLength(2));
        expect(proposal.lines[0].foodItem?.id, pork.id);
        expect(proposal.lines[0].measuringUnit?.id, kg.id);
        expect(proposal.lines[0].issues, isEmpty);
        expect(proposal.lines[0].expiry, DateTime.utc(2099, 3, 4, 17));
        expect(proposal.lines[1].foodItem, isNull);
        expect(proposal.lines[1].quantity, isNull);
        expect(proposal.lines[1].expiry, isNull);
        expect(proposal.lines[1].issues, [
          FridgeChangeIssue.notInCatalog,
          FridgeChangeIssue.missingAmount,
        ]);
        expect(ai.system, contains('Đơn vị dùng được:'));
        expect(ai.system, contains(kg.name));
        expect(await fridge(), isEmpty);
      });

      test('không còn dòng hợp lệ thì không có thẻ và có câu báo', () async {
        ai.changes = [_change('Món lạ để trừ', kind: 'deduct')];

        final reply = await endpoints.assistant.ask(
          member,
          family.id!,
          null,
          'Tôi vừa ăn trứng',
        );

        expect(reply.fridgeProposal, isNull);
        expect(reply.text, endsWith(AssistantService.emptyProposalNote));
      });

      Future<FridgeItem> stock(
        double quantity, {
        MeasuringUnit? unit,
        DateTime? expiry,
      }) => endpoints.fridgeItem.create(
        member,
        FridgeItem(
          familyId: family.id!,
          foodItemId: pork.id!,
          quantity: quantity,
          measuringUnitId: (unit ?? kg).id!,
          expiry: expiry,
        ),
      );

      FridgeChangeInput deductLine(
        FridgeItem row,
        double quantity, {
        MeasuringUnit? unit,
      }) => FridgeChangeInput(
        kind: FridgeChangeKind.deduct,
        foodItemId: pork.id!,
        quantity: quantity,
        measuringUnitId: (unit ?? kg).id!,
        fridgeItemId: row.id,
      );

      Future<FridgeChangeResult> apply(List<FridgeChangeInput> lines) =>
          endpoints.fridgeItem.applyChanges(
            member,
            family.id!,
            const Uuid().v4obj(),
            lines,
          );

      Future<double?> quantityOf(FridgeItem row) async =>
          (await FridgeItem.db.findById(session, row.id!))?.quantity;

      test(
        'dòng trừ: chọn sẵn dòng còn hạn sớm nhất, mã F thắng tên',
        () async {
          final expired = await stock(1, expiry: DateTime.utc(2020));
          final later = await stock(2, expiry: DateTime.utc(2099, 5));
          final sooner = await stock(
            500,
            unit: gram,
            expiry: DateTime.utc(2099),
          );
          // Lời nhắc xếp theo hạn: F1 quá hạn, F2 sooner, F3 later.
          ai.changes = [
            _change('tên sai', kind: 'deduct', ref: 'F3', unit: kg.name),
            _change(
              pork.name,
              kind: 'deduct',
              ref: 'F99',
              quantity: 9,
              unit: kg.name,
            ),
            _change(pork.name, kind: 'deduct', quantity: null, unit: null),
          ];

          final reply = await endpoints.assistant.ask(
            member,
            family.id!,
            null,
            'Tôi vừa dùng 1 kg thịt, rồi thêm 9 kg thịt',
          );

          final lines = reply.fridgeProposal!.lines;
          expect(lines[0].foodItem?.id, pork.id);
          expect(lines[0].fridgeItemId, sooner.id);
          expect(lines[0].stockOptions.map((o) => o.fridgeItemId), [
            expired.id,
            sooner.id,
            later.id,
          ]);
          expect(lines[0].issues, isEmpty);
          expect(lines[1].issues, [FridgeChangeIssue.overDeduct]);
          expect(lines[2].issues, [FridgeChangeIssue.missingAmount]);
          expect(ai.system, contains('F1. ${pork.name}'));
          expect(await quantityOf(later), 2);
        },
      );

      test('đã nấu: dòng trừ lấy từ công thức đọc được', () async {
        final suffix = const Uuid().v4().substring(0, 8);
        final egg = await FoodItem.db.insertRow(
          session,
          FoodItem(name: 'Trứng $suffix'),
        );
        addTearDown(() => FoodItem.db.deleteRow(session, egg));
        final other = await signedInAs(sessionBuilder);
        final otherId = (await AppUserService().getOrCreateByAuthUserId(
          session,
          other.authUserId,
        )).id!;

        Future<MealRecipe> recipe(String name, int creatorId) async {
          final created = await MealRecipe.db.insertRow(
            session,
            MealRecipe(
              name: '$name $suffix',
              creatorId: creatorId,
              ingredients: [
                FoodItemInstance(
                  foodItem: pork,
                  quantity: 300,
                  measuringUnit: gram,
                ),
                FoodItemInstance(
                  foodItem: egg,
                  quantity: 2,
                  measuringUnit: kg,
                ),
              ],
              step: [],
            ),
          );
          addTearDown(() => MealRecipe.db.deleteRow(session, created));
          return created;
        }

        final mine = await recipe('Thịt kho', memberId);
        final secret = await recipe('Món kín', otherId);
        final row = await stock(1);

        Future<AssistantReply> cooked() => endpoints.assistant.ask(
          member,
          family.id!,
          null,
          'Tôi nấu xong rồi, dùng 0,5 kg thịt',
          recentRecipeIds: [secret.id!, mine.id!],
        );

        ai.cookedRecipeRef = 'R1';
        final proposal = (await cooked()).fridgeProposal!;

        expect(ai.system, isNot(contains(secret.name)));
        expect(ai.system, contains('R1. ${mine.name}'));
        expect(proposal.recipeName, mine.name);
        expect(proposal.missingFromFridge, [egg.name]);
        final line = proposal.lines.single;
        expect(line.kind, FridgeChangeKind.deduct);
        expect(line.quantity, 300);
        expect(line.measuringUnit?.id, gram.id);
        expect(line.fridgeItemId, row.id);
        expect(await quantityOf(row), 1);

        // Người dùng nói rõ định lượng thì thay dòng công thức.
        ai.changes = [
          _change(pork.name, kind: 'deduct', quantity: 0.5, unit: kg.name),
        ];
        expect((await cooked()).fridgeProposal!.lines.single.quantity, 0.5);

        // Dòng AI không có số lượng thì nhường cho công thức.
        ai.changes = [
          _change(pork.name, kind: 'deduct', quantity: null, unit: null),
        ];
        expect((await cooked()).fridgeProposal!.lines.single.quantity, 300);

        ai
          ..changes = []
          ..cookedRecipeRef = 'R99';
        final unknown = await cooked();
        expect(unknown.fridgeProposal, isNull);
        expect(unknown.text, endsWith(AssistantService.emptyProposalNote));
      });

      test('món tủ không có mang notInFridge', () async {
        ai.changes = [_change(pork.name, kind: 'deduct', ref: 'F1')];

        final reply = await endpoints.assistant.ask(
          member,
          family.id!,
          null,
          'Tôi vừa dùng thịt',
        );

        expect(reply.fridgeProposal!.lines.single.issues, [
          FridgeChangeIssue.notInFridge,
        ]);
      });

      test('trừ 300 g từ dòng 1 kg còn 0,7 kg', () async {
        final row = await stock(1);

        final result = await apply([deductLine(row, 300, unit: gram)]);

        expect(result.deductedCount, 1);
        expect(result.removedCount, 0);
        expect(await quantityOf(row), closeTo(0.7, 1e-9));
        expect(
          (await transactions()).map((t) => t.quantityChange),
          contains(closeTo(-0.3, 1e-9)),
        );
      });

      test('trừ quá một dòng thì chia sang dòng sau và xóa dòng hết', () async {
        final first = await stock(2, expiry: DateTime.utc(2099));
        final second = await stock(2, expiry: DateTime.utc(2099, 5));

        final result = await apply([deductLine(first, 3)]);

        expect(result.deductedCount, 2);
        expect(result.removedCount, 1);
        expect(await quantityOf(first), isNull);
        expect(await quantityOf(second), 1);
        final reminders = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(memberId),
        );
        expect(reminders, hasLength(1));
      });

      test('trừ nhiều hơn tủ có thì không bao giờ âm', () async {
        final row = await stock(2);

        final result = await apply([deductLine(row, 3), deductLine(row, 1)]);

        expect(result.removedCount, 1);
        expect(await quantityOf(row), isNull);
        expect(
          (await transactions()).map((t) => t.quantityChange),
          unorderedEquals([2, -2]),
        );
      });

      test('dòng tủ mất hoặc lệch đơn vị thì rowGone, không ghi gì', () async {
        final row = await stock(1);
        final gone = await stock(1);
        await endpoints.fridgeItem.delete(member, gone.id!);
        final boxId = const Uuid().v7obj();
        final box = await MeasuringUnit.db.insertRow(
          session,
          MeasuringUnit(id: boxId, name: 'hộp$boxId', baseUnitId: boxId),
        );

        await expectLater(
          apply([
            addLine(),
            deductLine(row, 1),
            deductLine(gone, 1),
            deductLine(row, 1, unit: box),
          ]),
          _throwsChange(FridgeChangeErrorCode.rowGone, [2, 3]),
        );

        expect(await fridge(), hasLength(1));
        expect(await quantityOf(row), 1);
        await MeasuringUnit.db.deleteRow(session, box);
      });

      test('dòng tủ của gia đình khác bị báo rowGone', () async {
        final other = (await signedInAs(sessionBuilder)).session;
        final otherFamily = await endpoints.familyGroup.create(other, 'Nhà B');
        final theirs = await endpoints.fridgeItem.create(
          other,
          FridgeItem(
            familyId: otherFamily.id!,
            foodItemId: pork.id!,
            quantity: 1,
            measuringUnitId: kg.id!,
          ),
        );

        await expectLater(
          apply([deductLine(theirs, 1)]),
          _throwsChange(FridgeChangeErrorCode.rowGone, [0]),
        );

        expect(await quantityOf(theirs), 1);
        await FridgeItem.db.deleteRow(session, theirs);
        await FridgeTransaction.db.deleteWhere(
          session,
          where: (t) => t.familyId.equals(otherFamily.id!),
        );
      });

      test('hai lần trừ song song theo thứ tự ngược nhau đều xong', () async {
        final first = await stock(10);
        final second = await stock(10);

        await Future.wait([
          apply([deductLine(first, 1), deductLine(second, 2)]),
          apply([deductLine(second, 3), deductLine(first, 4)]),
        ]);

        expect(await quantityOf(first), 5);
        expect(await quantityOf(second), 5);
      });

      test('xác nhận ghi dòng mới, giao dịch và nhắc hạn', () async {
        final expiry = DateTime.utc(2099, 3, 4, 17);

        final result = await endpoints.fridgeItem.applyChanges(
          member,
          family.id!,
          const Uuid().v4obj(),
          [addLine(expiry: expiry), addLine(quantity: 2)],
        );

        expect(result.addedCount, 2);
        expect(result.alreadyApplied, isFalse);
        expect(await fridge(), hasLength(2));
        expect(
          (await transactions()).map((t) => t.quantityChange),
          unorderedEquals([1, 2]),
        );
        final reminders = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(memberId),
        );
        expect(reminders, hasLength(1));
      });

      test('cùng khóa chỉ ghi một lần, tuần tự và song song', () async {
        final key = const Uuid().v4obj();
        Future<FridgeChangeResult> apply() => endpoints.fridgeItem.applyChanges(
          member,
          family.id!,
          key,
          [addLine()],
        );

        final parallel = await Future.wait([apply(), apply()]);
        final again = await apply();

        expect(parallel.where((r) => r.alreadyApplied), hasLength(1));
        expect(again.alreadyApplied, isTrue);
        expect(again.addedCount, 1);
        expect(await fridge(), hasLength(1));
        expect(await transactions(), hasLength(1));
      });

      test('khóa của người khác trả keyConflict', () async {
        final key = const Uuid().v4obj();
        await endpoints.fridgeItem.applyChanges(member, family.id!, key, [
          addLine(),
        ]);
        final other = (await signedInAs(sessionBuilder)).session;
        final otherFamily = await endpoints.familyGroup.create(
          other,
          'Nhà khác',
        );

        await expectLater(
          endpoints.fridgeItem.applyChanges(other, otherFamily.id!, key, [
            addLine(),
          ]),
          _throwsChange(FridgeChangeErrorCode.keyConflict),
        );
        await expectLater(
          endpoints.fridgeItem.applyChanges(
            other,
            family.id!,
            const Uuid().v4obj(),
            [addLine()],
          ),
          _throwsChange(FridgeChangeErrorCode.notMember),
        );
        expect(await fridge(), hasLength(1));
      });

      test('một dòng lỗi thì không ghi gì, thử lại cùng khóa được', () async {
        final key = const Uuid().v4obj();

        await expectLater(
          endpoints.fridgeItem.applyChanges(member, family.id!, key, [
            addLine(),
            addLine(foodId: const Uuid().v4obj()),
          ]),
          _throwsChange(FridgeChangeErrorCode.invalidLine, [1]),
        );
        await expectLater(
          endpoints.fridgeItem.applyChanges(member, family.id!, key, [
            addLine(quantity: 0),
          ]),
          _throwsChange(FridgeChangeErrorCode.invalidLine, [0]),
        );
        await expectLater(
          endpoints.fridgeItem.applyChanges(member, family.id!, key, []),
          _throwsChange(FridgeChangeErrorCode.invalidLine),
        );
        await expectLater(
          endpoints.fridgeItem.applyChanges(member, family.id!, key, [
            for (var i = 0; i < 21; i++) addLine(),
          ]),
          _throwsChange(FridgeChangeErrorCode.invalidLine),
        );
        await expectLater(
          endpoints.fridgeItem.applyChanges(member, family.id!, key, [
            addLine().copyWith(fridgeItemId: const Uuid().v4obj()),
            addLine().copyWith(kind: FridgeChangeKind.deduct),
            addLine(quantity: -1),
          ]),
          _throwsChange(FridgeChangeErrorCode.invalidLine, [0, 1, 2]),
        );
        await expectLater(
          endpoints.fridgeItem.applyChanges(member, family.id!, key, [
            addLine().copyWith(measuringUnitId: const Uuid().v4obj()),
          ]),
          _throwsChange(FridgeChangeErrorCode.invalidLine, [0]),
        );
        expect(await fridge(), isEmpty);

        final result = await endpoints.fridgeItem.applyChanges(
          member,
          family.id!,
          key,
          [addLine()],
        );
        expect(result.alreadyApplied, isFalse);
        expect(await fridge(), hasLength(1));
      });

      test('dòng thêm được làm tròn hạn về 00:00 giờ Việt Nam', () async {
        await endpoints.fridgeItem.applyChanges(
          member,
          family.id!,
          const Uuid().v4obj(),
          [addLine(expiry: DateTime.utc(2099, 12, 5, 5))],
        );

        expect((await fridge()).single.expiry, DateTime.utc(2099, 12, 4, 17));
        final reminders = await ScheduledNotifyInstance.db.find(
          session,
          where: (t) => t.targetId.equals(memberId),
        );
        expect(reminders.single.scheduledAt, DateTime.utc(2099, 12, 1, 17));
      });

      FridgeChangeInput updateLine(
        FridgeItem row,
        double quantity, {
        MeasuringUnit? unit,
        DateTime? expiry,
      }) => FridgeChangeInput(
        kind: FridgeChangeKind.update,
        foodItemId: pork.id!,
        quantity: quantity,
        measuringUnitId: (unit ?? kg).id!,
        expiry: expiry,
        fridgeItemId: row.id,
      );

      FridgeChangeInput deleteLine(
        FridgeItem row, {
        double quantity = 0,
      }) => FridgeChangeInput(
        kind: FridgeChangeKind.delete,
        foodItemId: pork.id!,
        quantity: quantity,
        measuringUnitId: row.measuringUnitId,
        fridgeItemId: row.id,
      );

      test(
        'ask hỗ trợ đề xuất update và delete với ref F<k>, không tự sửa tủ',
        () async {
          final row = await stock(2, expiry: DateTime.utc(2099, 3, 4, 17));
          ai.changes = [
            _change(
              pork.name,
              kind: 'update',
              ref: 'F1',
              quantity: 5,
              unit: kg.name,
              expiry: null,
            ),
            _change(
              pork.name,
              kind: 'delete',
              ref: 'F1',
              quantity: null,
              unit: null,
            ),
          ];

          final reply = await endpoints.assistant.ask(
            member,
            family.id!,
            null,
            'Sửa thịt heo lên 5 kg hoặc bỏ đi',
          );

          final lines = reply.fridgeProposal!.lines;
          expect(lines, hasLength(2));
          expect(lines[0].kind, FridgeChangeKind.update);
          expect(lines[0].fridgeItemId, row.id);
          expect(lines[0].quantity, 5);
          expect(lines[0].expiry, DateTime.utc(2099, 3, 4, 17));
          expect(lines[1].kind, FridgeChangeKind.delete);
          expect(lines[1].fridgeItemId, row.id);
          expect(lines[1].quantity, 2);
          expect(await quantityOf(row), 2);
        },
      );

      test(
        'update đổi số lượng và hạn dùng ghi giao dịch hiệu số và cập nhật nhắc hạn',
        () async {
          final row = await stock(2, expiry: DateTime.utc(2099, 3, 4, 17));
          final newExpiry = DateTime.utc(2099, 4, 9, 17);

          final result = await apply([
            updateLine(row, 5, expiry: DateTime.utc(2099, 4, 10, 5)),
          ]);

          expect(result.updatedCount, 1);
          expect(result.addedCount, 0);
          expect(result.deductedCount, 0);
          expect(result.removedCount, 0);
          final updated = await FridgeItem.db.findById(session, row.id!);
          expect(updated!.quantity, 5);
          expect(updated.expiry, newExpiry);
          expect(
            (await transactions()).map((t) => t.quantityChange),
            unorderedEquals([2, 3]),
          );
          final reminders = await ScheduledNotifyInstance.db.find(
            session,
            where: (t) => t.targetId.equals(memberId),
          );
          expect(reminders, hasLength(1));
          expect(reminders.single.scheduledAt, DateTime.utc(2099, 4, 6, 17));
        },
      );

      test(
        'update đổi đơn vị: quy đổi được ghi hiệu số, không quy đổi được ghi 2 giao dịch',
        () async {
          final convertible = await stock(1);
          final boxId = const Uuid().v7obj();
          final box = await MeasuringUnit.db.insertRow(
            session,
            MeasuringUnit(id: boxId, name: 'hộp$boxId', baseUnitId: boxId),
          );
          addTearDown(() async {
            await FridgeItem.db.deleteWhere(
              session,
              where: (t) => t.familyId.equals(family.id!),
            );
            await FridgeTransaction.db.deleteWhere(
              session,
              where: (t) => t.familyId.equals(family.id!),
            );
            await MeasuringUnit.db.deleteRow(session, box);
          });
          final nonConvertible = await stock(2);

          final result = await apply([
            updateLine(convertible, 1500, unit: gram),
            updateLine(nonConvertible, 3, unit: box),
          ]);

          expect(result.updatedCount, 2);
          final txs = await transactions();
          // stock(1 kg) -> +1 kg; update -> +500 g
          // stock(2 kg) -> +2 kg; update -> -2 kg và +3 hộp
          expect(
            txs
                .where((t) => t.measuringUnitId == gram.id)
                .map((t) => t.quantityChange),
            [closeTo(500, 1e-9)],
          );
          expect(
            txs
                .where((t) => t.measuringUnitId == kg.id)
                .map((t) => t.quantityChange),
            unorderedEquals([1, 2, -2]),
          );
          expect(
            txs
                .where((t) => t.measuringUnitId == box.id)
                .map((t) => t.quantityChange),
            [3],
          );
        },
      );

      test(
        'delete xóa dòng tủ, ghi giao dịch âm, xóa nhắc hạn và tăng removedCount',
        () async {
          final row = await stock(2.5, expiry: DateTime.utc(2099, 3, 4, 17));

          final result = await apply([deleteLine(row, quantity: 0)]);

          expect(result.removedCount, 1);
          expect(result.deductedCount, 0);
          expect(result.updatedCount, 0);
          expect(await fridge(), isEmpty);
          expect(
            (await transactions()).map((t) => t.quantityChange),
            unorderedEquals([2.5, -2.5]),
          );
          final reminders = await ScheduledNotifyInstance.db.find(
            session,
            where: (t) => t.targetId.equals(memberId),
          );
          expect(reminders, isEmpty);
        },
      );

      test(
        'update hoặc delete dòng gia đình khác hoặc đã xóa báo rowGone và rollback sạch',
        () async {
          final other = (await signedInAs(sessionBuilder)).session;
          final otherFamily = await endpoints.familyGroup.create(
            other,
            'Nhà B',
          );
          final theirs = await endpoints.fridgeItem.create(
            other,
            FridgeItem(
              familyId: otherFamily.id!,
              foodItemId: pork.id!,
              quantity: 4,
              measuringUnitId: kg.id!,
            ),
          );
          final gone = await stock(1);
          await endpoints.fridgeItem.delete(member, gone.id!);

          final keyUpdateOther = const Uuid().v4obj();
          await expectLater(
            endpoints.fridgeItem.applyChanges(
              member,
              family.id!,
              keyUpdateOther,
              [
                addLine(),
                updateLine(theirs, 9),
              ],
            ),
            _throwsChange(FridgeChangeErrorCode.rowGone, [1]),
          );

          final keyDeleteOther = const Uuid().v4obj();
          await expectLater(
            endpoints.fridgeItem.applyChanges(
              member,
              family.id!,
              keyDeleteOther,
              [
                addLine(),
                deleteLine(theirs),
              ],
            ),
            _throwsChange(FridgeChangeErrorCode.rowGone, [1]),
          );

          final keyGone = const Uuid().v4obj();
          await expectLater(
            endpoints.fridgeItem.applyChanges(member, family.id!, keyGone, [
              addLine(),
              updateLine(gone, 3),
              deleteLine(gone),
            ]),
            _throwsChange(FridgeChangeErrorCode.rowGone, [1, 2]),
          );

          expect(await fridge(), isEmpty);
          expect(await quantityOf(theirs), 4);
          expect(
            await FridgeChatApply.db.findById(session, keyUpdateOther),
            isNull,
          );
          expect(
            await FridgeChatApply.db.findById(session, keyDeleteOther),
            isNull,
          );
          expect(await FridgeChatApply.db.findById(session, keyGone), isNull);

          await FridgeItem.db.deleteRow(session, theirs);
          await FridgeTransaction.db.deleteWhere(
            session,
            where: (t) => t.familyId.equals(otherFamily.id!),
          );
        },
      );

      test(
        'idempotency cho update và delete giữ nguyên updatedCount và removedCount',
        () async {
          final toUpdate = await stock(2);
          final toDelete = await stock(3);
          final key = const Uuid().v4obj();

          final first = await endpoints.fridgeItem.applyChanges(
            member,
            family.id!,
            key,
            [updateLine(toUpdate, 6), deleteLine(toDelete)],
          );
          final second = await endpoints.fridgeItem.applyChanges(
            member,
            family.id!,
            key,
            [updateLine(toUpdate, 6), deleteLine(toDelete)],
          );

          expect(first.alreadyApplied, isFalse);
          expect(first.updatedCount, 1);
          expect(first.removedCount, 1);
          expect(second.alreadyApplied, isTrue);
          expect(second.updatedCount, 1);
          expect(second.removedCount, 1);
          expect(await quantityOf(toUpdate), 6);
          expect(await quantityOf(toDelete), isNull);
        },
      );

      test('validate update và delete không hợp lệ báo invalidLine', () async {
        final row = await stock(2);
        final key = const Uuid().v4obj();

        await expectLater(
          endpoints.fridgeItem.applyChanges(member, family.id!, key, [
            updateLine(row, 0),
            updateLine(row, 2).copyWith(fridgeItemId: null),
            deleteLine(row, quantity: -1),
            deleteLine(row).copyWith(fridgeItemId: null),
          ]),
          _throwsChange(FridgeChangeErrorCode.invalidLine, [0, 1, 2, 3]),
        );
        expect(await quantityOf(row), 2);
      });
    },
  );
}
