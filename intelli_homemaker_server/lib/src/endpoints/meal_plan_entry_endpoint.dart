import 'package:intelli_homemaker_server/src/access/family_access.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/meal_plan_change_service.dart';
import 'package:intelli_homemaker_server/src/services/meal_plan_entry_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// API quản lý kế hoạch bữa ăn ([MealPlanEntry]).
///
/// Yêu cầu đăng nhập. Mọi thành viên trong nhóm gia đình đều có quyền xem, tạo,
/// sửa và xóa kế hoạch bữa ăn của nhóm.
class MealPlanEntryEndpoint extends Endpoint {
  MealPlanEntryEndpoint({
    FamilyAccess? access,
    MealPlanEntryService? entries,
    MealPlanChangeService? changes,
  }) : _access = access ?? FamilyAccess(),
       _entries = entries ?? MealPlanEntryService(),
       _changes = changes ?? MealPlanChangeService();

  final FamilyAccess _access;
  final MealPlanEntryService _entries;
  final MealPlanChangeService _changes;

  @override
  bool get requireLogin => true;

  /// Lấy danh sách kế hoạch bữa ăn của nhóm gia đình [familyGroupId].
  Future<List<MealPlanEntry>> listByFamily(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    final currentUser = await _access.requireCaller(session);
    await _access.requireMember(session, familyGroupId, currentUser.id!);

    return _entries.listForFamily(
      session,
      familyGroupId,
      limit: limit,
      offset: offset,
    );
  }

  /// Lấy chi tiết kế hoạch bữa ăn theo [id].
  Future<MealPlanEntry> getById(Session session, UuidValue id) async {
    final currentUser = await _access.requireCaller(session);
    final entry = await _entries.getById(session, id);
    if (entry == null) {
      throw const NotFoundException('Kế hoạch bữa ăn không tồn tại.');
    }

    await _access.requireMember(session, entry.familyGroupId, currentUser.id!);
    return entry;
  }

  /// Tạo một kế hoạch bữa ăn mới cho nhóm gia đình.
  Future<MealPlanEntry> create(Session session, MealPlanEntry entry) async {
    final currentUser = await _access.requireCaller(session);
    await _access.requireMember(session, entry.familyGroupId, currentUser.id!);

    return _entries.create(session, entry);
  }

  /// Cập nhật kế hoạch bữa ăn.
  Future<MealPlanEntry> update(Session session, MealPlanEntry entry) async {
    final entryId = entry.id;
    if (entryId == null) {
      throw const ValidationException('ID không được để trống.');
    }

    final currentUser = await _access.requireCaller(session);
    final existing = await _entries.getById(session, entryId);
    if (existing == null) {
      throw const NotFoundException('Kế hoạch bữa ăn không tồn tại.');
    }

    await _access.requireMember(
      session,
      existing.familyGroupId,
      currentUser.id!,
    );
    return _entries.update(session, entry);
  }

  /// Xóa kế hoạch bữa ăn theo [id].
  Future<bool> delete(Session session, UuidValue id) async {
    final currentUser = await _access.requireCaller(session);
    final existing = await _entries.getById(session, id);
    if (existing == null) {
      throw const NotFoundException('Kế hoạch bữa ăn không tồn tại.');
    }

    await _access.requireMember(
      session,
      existing.familyGroupId,
      currentUser.id!,
    );
    return _entries.delete(session, id);
  }

  /// Ghi một thay đổi lịch ăn đã xác nhận từ trợ lý (chuyển, đổi món, gộp
  /// bữa), mọi bước cùng thành công hoặc cùng không.
  ///
  /// Lỗi tới app dưới dạng [MealPlanChangeException]. Bữa không tồn tại hoặc
  /// thuộc gia đình khác đều là `entryChanged`, nên không lộ bữa của nhà khác.
  Future<MealPlanChangeResult> applyChange(
    Session session,
    MealPlanChange change,
  ) async {
    await _requireChangeMember(session, change.familyGroupId);
    return _changes.apply(session, change);
  }

  /// Bỏ một món khỏi bữa. Món cuối cùng bị bỏ thì bữa bị xóa.
  Future<void> removeDish(
    Session session,
    UuidValue familyGroupId,
    UuidValue entryId,
    MealDishRef dish,
  ) async {
    await _requireChangeMember(session, familyGroupId);
    await _changes.removeDish(
      session,
      familyGroupId: familyGroupId,
      entryId: entryId,
      dish: dish,
    );
  }

  /// Như `FamilyAccess.requireMember`, nhưng báo người ngoài nhóm bằng
  /// [MealPlanChangeException] để app đọc được mã lỗi.
  Future<void> _requireChangeMember(
    Session session,
    UuidValue familyGroupId,
  ) async {
    final caller = await _access.requireCaller(session);
    try {
      await _access.requireMember(session, familyGroupId, caller.id!);
    } on ForbiddenException catch (e) {
      throw MealPlanChangeException(
        code: MealPlanChangeErrorCode.notMember,
        message: e.message,
      );
    }
  }
}
