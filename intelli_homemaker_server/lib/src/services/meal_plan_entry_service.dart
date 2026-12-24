import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/pagination_helper.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Nghiệp vụ quản lý kế hoạch bữa ăn ([MealPlanEntry]).
///
/// Service chỉ bảo vệ các invariant của dữ liệu và truy vấn DB;
/// việc kiểm tra quyền thành viên gia đình thuộc về tầng Endpoint.
class MealPlanEntryService {
  static const int maxDescriptionLength = 1000;
  static const int maxMealsCount = 50;

  /// Lấy danh sách kế hoạch bữa ăn của nhóm gia đình [familyGroupId].
  Future<List<MealPlanEntry>> listForFamily(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) {
    return MealPlanEntry.db.find(
      session,
      where: (t) => t.familyGroupId.equals(familyGroupId),
      orderBy: (t) => t.scheduledAt,
      limit: PaginationHelper.limit(limit),
      offset: PaginationHelper.offset(offset),
    );
  }

  /// Lấy chi tiết một kế hoạch bữa ăn theo [id].
  Future<MealPlanEntry?> getById(Session session, UuidValue id) {
    return MealPlanEntry.db.findById(
      session,
      id,
      include: MealPlanEntry.include(
        familyGroup: FamilyGroup.include(),
      ),
    );
  }

  /// Tạo một kế hoạch bữa ăn mới.
  Future<MealPlanEntry> create(Session session, MealPlanEntry entry) async {
    _validateDescription(entry.description);
    await _validateMeals(session, entry.meals);

    return MealPlanEntry.db.insertRow(session, entry);
  }

  /// Cập nhật thông tin kế hoạch bữa ăn.
  ///
  /// Chỉ cập nhật: `meals`, `description`, `scheduledAt`.
  Future<MealPlanEntry> update(Session session, MealPlanEntry entry) async {
    if (entry.id == null) {
      throw const ValidationException('ID không được để trống.');
    }

    final existing = await MealPlanEntry.db.findById(session, entry.id!);
    if (existing == null) {
      throw const NotFoundException('Kế hoạch bữa ăn không tồn tại.');
    }

    _validateDescription(entry.description);
    await _validateMeals(session, entry.meals);

    final updated = existing.copyWith(
      meals: entry.meals,
      description: entry.description,
      scheduledAt: entry.scheduledAt,
    );

    return MealPlanEntry.db.updateRow(
      session,
      updated,
      columns: (t) => [
        t.meals,
        t.description,
        t.scheduledAt,
      ],
    );
  }

  /// Xóa kế hoạch bữa ăn theo [id].
  Future<bool> delete(Session session, UuidValue id) async {
    final existing = await MealPlanEntry.db.findById(session, id);
    if (existing == null) {
      throw const NotFoundException('Kế hoạch bữa ăn không tồn tại.');
    }

    final deleted = await MealPlanEntry.db.deleteRow(session, existing);
    return deleted.id != null;
  }

  void _validateDescription(String? description) {
    final trimmed = description?.trim() ?? '';
    if (trimmed.length > maxDescriptionLength) {
      throw const ValidationException(
        'Mô tả tối đa $maxDescriptionLength ký tự.',
      );
    }
  }

  /// Xác thực danh sách món ăn.
  /// Nếu món ăn có ID định sẵn (`MealRecipe.id != null`), cần kiểm tra tồn tại trong DB.
  /// Nếu món ăn không có ID (món tự do/tạo tức thời), cho phép lưu tuần tự trực tiếp.
  Future<void> _validateMeals(
    Session session,
    List<MealRecipe>? meals,
  ) async {
    if (meals == null) return;

    if (meals.length > maxMealsCount) {
      throw const ValidationException(
        'Danh sách món ăn tối đa $maxMealsCount.',
      );
    }

    for (final meal in meals) {
      if (meal.id != null) {
        final existing = await MealRecipe.db.findById(session, meal.id!);
        if (existing == null) {
          throw ValidationException(
            'Công thức nấu ăn ${meal.id} không tồn tại.',
          );
        }
      }
    }
  }
}
