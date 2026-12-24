import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/meal_slot_helper.dart';
import 'package:intelli_homemaker_server/src/helpers/vietnam_date_helper.dart';
import 'package:intelli_homemaker_server/src/services/meal_plan_entry_service.dart';
import 'package:serverpod/serverpod.dart';

/// Ghi các thay đổi lịch ăn người dùng đã xác nhận từ trợ lý: mọi bước cùng
/// thành công hoặc cùng không. Người gọi phải đã được kiểm tra là thành viên
/// của `familyGroupId` (việc này thuộc tầng Endpoint).
///
/// Hai món trùng khi cùng `recipeId`, hoặc cùng là món tự do và cùng tên
/// không kể hoa thường. Món được chuyển giữ nguyên đối tượng đang lưu, gồm cả
/// nguyên liệu.
class MealPlanChangeService {
  static const int maxNameLength = 150;

  static MealPlanChangeException _entryChanged() => MealPlanChangeException(
    code: MealPlanChangeErrorCode.entryChanged,
    message: 'Bữa ăn này vừa thay đổi. Bạn hỏi lại trợ lý nhé.',
  );

  static MealPlanChangeException _invalid(String message) =>
      MealPlanChangeException(
        code: MealPlanChangeErrorCode.invalidChange,
        message: message,
      );

  /// Chuyển hoặc đổi món, hoặc chuyển cả bữa.
  Future<MealPlanChangeResult> apply(
    Session session,
    MealPlanChange change,
  ) async {
    _validateInput(change);
    return session.db.transaction((transaction) async {
      final source = await _lockAndRead(
        session,
        transaction,
        familyGroupId: change.familyGroupId,
        entryId: change.entryId,
      );
      final sourceMeals = List<MealRecipe>.of(source.meals ?? const []);

      // Món bị đụng tới: `null` là cả bữa.
      final MealRecipe? target;
      final ref = change.dish;
      if (ref == null) {
        target = null;
      } else {
        target = _find(sourceMeals, ref);
        if (target == null) throw _entryChanged();
      }
      if (ref == null && change.newDish != null && sourceMeals.isNotEmpty) {
        // Thêm món vào bữa trống: bữa không còn trống nữa.
        throw _entryChanged();
      }

      final newDish = change.newDish == null
          ? null
          : await _resolveNewDish(session, transaction, change.newDish!);

      // Phần chuyển đi và phần còn lại ở nguồn.
      final List<MealRecipe> moving;
      final List<MealRecipe> remaining;
      if (ref == null) {
        moving = newDish != null ? [newDish] : sourceMeals;
        remaining = const [];
      } else {
        moving = [newDish ?? target!];
        remaining = [
          for (final meal in sourceMeals)
            if (!identical(meal, target)) meal,
        ];
      }

      final sourceDate = VietnamDateHelper.date(
        source.scheduledAt ?? DateTime.now().toUtc(),
      );
      final targetDate = change.scheduledAt == null
          ? sourceDate
          : VietnamDateHelper.date(change.scheduledAt!);
      final sourceSlot = MealSlotHelper.slotOf(source.description);
      final targetSlot = change.mealType ?? sourceSlot;
      final sameTarget = targetDate == sourceDate && targetSlot == sourceSlot;

      if (sameTarget) {
        return _replaceInPlace(
          session,
          transaction,
          source: source,
          sourceMeals: sourceMeals,
          target: target,
          newDish: newDish,
        );
      }

      return _moveToOtherSlot(
        session,
        transaction,
        change: change,
        source: source,
        moving: moving,
        remaining: remaining,
        targetDate: targetDate,
        targetSlot: targetSlot,
      );
    });
  }

  /// Bỏ một món khỏi bữa. Hết món thì xóa bữa.
  Future<void> removeDish(
    Session session, {
    required UuidValue familyGroupId,
    required UuidValue entryId,
    required MealDishRef dish,
  }) async {
    await session.db.transaction((transaction) async {
      final source = await _lockAndRead(
        session,
        transaction,
        familyGroupId: familyGroupId,
        entryId: entryId,
      );
      final meals = List<MealRecipe>.of(source.meals ?? const []);
      final target = _find(meals, dish);
      if (target == null) throw _entryChanged();
      meals.removeWhere((meal) => identical(meal, target));
      await _saveOrDelete(session, transaction, source, meals);
    });
  }

  void _validateInput(MealPlanChange change) {
    final type = change.mealType;
    if (type != null && !MealSlotHelper.slots.contains(type)) {
      throw _invalid('Bữa ăn không hợp lệ.');
    }
    final fresh = change.newDish;
    if (fresh != null) {
      final name = fresh.name.trim();
      if (name.isEmpty || name.runes.length > maxNameLength) {
        throw _invalid('Tên món phải từ 1 tới $maxNameLength ký tự.');
      }
    }
    if (change.dish == null && change.newDish == null && type == null) {
      if (change.scheduledAt == null) {
        throw _invalid('Chưa có gì để thay đổi.');
      }
    }
  }

  /// Khóa gia đình rồi khóa bữa nguồn và đọc lại. Không còn, hoặc thuộc gia
  /// đình khác, là `entryChanged` để không lộ bữa của gia đình khác.
  Future<MealPlanEntry> _lockAndRead(
    Session session,
    Transaction transaction, {
    required UuidValue familyGroupId,
    required UuidValue entryId,
  }) async {
    await session.db.unsafeQuery(
      'SELECT 1 FROM "family_group" WHERE "id" = CAST(@id AS uuid) '
      'FOR NO KEY UPDATE',
      transaction: transaction,
      parameters: QueryParameters.named({'id': familyGroupId.uuid}),
    );
    final entry = await MealPlanEntry.db.findFirstRow(
      session,
      where: (t) => t.id.equals(entryId),
      lockMode: LockMode.forUpdate,
      transaction: transaction,
    );
    if (entry == null || entry.familyGroupId != familyGroupId) {
      throw _entryChanged();
    }
    return entry;
  }

  /// Món mới: công thức phải tồn tại, món tự do chỉ cần tên.
  Future<MealRecipe> _resolveNewDish(
    Session session,
    Transaction transaction,
    MealDishRef ref,
  ) async {
    final id = ref.recipeId;
    if (id == null) {
      return MealRecipe(name: ref.name.trim(), ingredients: [], step: []);
    }
    final recipe = await MealRecipe.db.findById(
      session,
      id,
      transaction: transaction,
    );
    if (recipe == null) throw _invalid('Công thức nấu ăn không tồn tại.');
    return MealRecipe(id: id, name: recipe.name, ingredients: [], step: []);
  }

  /// Đích trùng nguồn: chỉ thay món tại đúng vị trí cũ, giữ `scheduledAt`.
  Future<MealPlanChangeResult> _replaceInPlace(
    Session session,
    Transaction transaction, {
    required MealPlanEntry source,
    required List<MealRecipe> sourceMeals,
    required MealRecipe? target,
    required MealRecipe? newDish,
  }) async {
    if (newDish == null) throw _invalid('Chưa có gì để thay đổi.');
    final meals = List<MealRecipe>.of(sourceMeals);
    if (target == null) {
      meals.add(newDish);
    } else {
      final index = meals.indexWhere((meal) => identical(meal, target));
      meals[index] = newDish;
    }
    await _saveOrDelete(
      session,
      transaction,
      source,
      _dedupe(meals),
    );
    return MealPlanChangeResult(merged: false);
  }

  Future<MealPlanChangeResult> _moveToOtherSlot(
    Session session,
    Transaction transaction, {
    required MealPlanChange change,
    required MealPlanEntry source,
    required List<MealRecipe> moving,
    required List<MealRecipe> remaining,
    required DateTime targetDate,
    required String targetSlot,
  }) async {
    final start = VietnamDateHelper.startOfDayOf(targetDate);
    final end = VietnamDateHelper.startOfDayOf(
      targetDate.add(const Duration(days: 1)),
    );
    final inDay = await MealPlanEntry.db.find(
      session,
      where: (t) =>
          t.familyGroupId.equals(change.familyGroupId) &
          (t.scheduledAt >= start) &
          (t.scheduledAt < end),
      transaction: transaction,
    );
    final atTarget = [
      for (final entry in inDay)
        if (entry.id != source.id &&
            MealSlotHelper.slotOf(entry.description) == targetSlot)
          entry,
    ]..sort(_byAge);

    final scheduledAt = change.scheduledAt ?? source.scheduledAt;

    if (atTarget.isEmpty) {
      if (remaining.isEmpty) {
        // Chuyển hết món của nguồn: đổi ngày và bữa ngay trên bản ghi nguồn.
        await _check(moving);
        await MealPlanEntry.db.updateRow(
          session,
          source.copyWith(
            meals: moving,
            description: change.mealType ?? source.description,
            scheduledAt: scheduledAt,
          ),
          columns: (t) => [t.meals, t.description, t.scheduledAt],
          transaction: transaction,
        );
      } else {
        await _check(moving);
        await MealPlanEntry.db.insertRow(
          session,
          MealPlanEntry(
            familyGroupId: change.familyGroupId,
            meals: moving,
            description: targetSlot,
            scheduledAt: scheduledAt,
          ),
          transaction: transaction,
        );
        await _saveOrDelete(session, transaction, source, remaining);
      }
      return MealPlanChangeResult(merged: false);
    }

    // Gộp hết vào bản ghi cũ nhất ở đích, xóa các bản ghi đích thừa.
    final keeper = atTarget.first;
    final merged = <MealRecipe>[
      ...?keeper.meals,
      for (final extra in atTarget.skip(1)) ...?extra.meals,
      ...moving,
    ];
    final deduped = _dedupe(merged);
    await _check(deduped);
    await MealPlanEntry.db.updateRow(
      session,
      keeper.copyWith(meals: deduped),
      columns: (t) => [t.meals],
      transaction: transaction,
    );
    for (final extra in atTarget.skip(1)) {
      await MealPlanEntry.db.deleteRow(
        session,
        extra,
        transaction: transaction,
      );
    }
    await _saveOrDelete(session, transaction, source, remaining);
    return MealPlanChangeResult(merged: true);
  }

  Future<void> _saveOrDelete(
    Session session,
    Transaction transaction,
    MealPlanEntry entry,
    List<MealRecipe> meals,
  ) async {
    if (meals.isEmpty) {
      await MealPlanEntry.db.deleteRow(
        session,
        entry,
        transaction: transaction,
      );
      return;
    }
    await _check(meals);
    await MealPlanEntry.db.updateRow(
      session,
      entry.copyWith(meals: meals),
      columns: (t) => [t.meals],
      transaction: transaction,
    );
  }

  Future<void> _check(List<MealRecipe> meals) async {
    if (meals.length > MealPlanEntryService.maxMealsCount) {
      throw _invalid(
        'Một bữa ăn tối đa ${MealPlanEntryService.maxMealsCount} món.',
      );
    }
  }

  static int _byAge(MealPlanEntry a, MealPlanEntry b) {
    final byTime = (a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
        .compareTo(b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0));
    if (byTime != 0) return byTime;
    return a.id.toString().compareTo(b.id.toString());
  }

  /// Giữ món đầu tiên của mỗi nhóm món trùng.
  static List<MealRecipe> _dedupe(List<MealRecipe> meals) {
    final kept = <MealRecipe>[];
    for (final meal in meals) {
      if (kept.any((other) => _same(other, meal))) continue;
      kept.add(meal);
    }
    return kept;
  }

  static MealRecipe? _find(List<MealRecipe> meals, MealDishRef ref) {
    for (final meal in meals) {
      if (_matches(meal, ref)) return meal;
    }
    return null;
  }

  static bool _matches(MealRecipe meal, MealDishRef ref) => ref.recipeId != null
      ? meal.id == ref.recipeId
      : meal.id == null &&
            meal.name.trim().toLowerCase() == ref.name.trim().toLowerCase();

  static bool _same(MealRecipe a, MealRecipe b) => a.id != null || b.id != null
      ? a.id == b.id
      : a.name.trim().toLowerCase() == b.name.trim().toLowerCase();
}
