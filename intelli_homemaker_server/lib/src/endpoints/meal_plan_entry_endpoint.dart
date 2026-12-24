import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/meal_plan_entry_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// API quản lý kế hoạch bữa ăn ([MealPlanEntry]).
///
/// Yêu cầu đăng nhập. Mọi thành viên trong nhóm gia đình đều có quyền xem, tạo,
/// sửa và xóa kế hoạch bữa ăn của nhóm.
class MealPlanEntryEndpoint extends Endpoint {
  final MealPlanEntryService _entries = MealPlanEntryService();
  final FamilyGroupService _familyGroups = FamilyGroupService();
  final AppUserService _appUsers = AppUserService();

  @override
  bool get requireLogin => true;

  /// Lấy danh sách kế hoạch bữa ăn của nhóm gia đình [familyGroupId].
  Future<List<MealPlanEntry>> listByFamily(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    final currentUser = await _requireCurrentAppUser(session);
    await _requireMembership(session, familyGroupId, currentUser.id!);

    return _entries.listForFamily(
      session,
      familyGroupId,
      limit: limit,
      offset: offset,
    );
  }

  /// Lấy chi tiết kế hoạch bữa ăn theo [id].
  Future<MealPlanEntry> getById(Session session, UuidValue id) async {
    final currentUser = await _requireCurrentAppUser(session);
    final entry = await _entries.getById(session, id);
    if (entry == null) {
      throw const NotFoundException('Kế hoạch bữa ăn không tồn tại.');
    }

    await _requireMembership(session, entry.familyGroupId, currentUser.id!);
    return entry;
  }

  /// Tạo một kế hoạch bữa ăn mới cho nhóm gia đình.
  Future<MealPlanEntry> create(Session session, MealPlanEntry entry) async {
    final currentUser = await _requireCurrentAppUser(session);
    await _requireMembership(session, entry.familyGroupId, currentUser.id!);

    return _entries.create(session, entry);
  }

  /// Cập nhật kế hoạch bữa ăn.
  Future<MealPlanEntry> update(Session session, MealPlanEntry entry) async {
    final entryId = entry.id;
    if (entryId == null) {
      throw const ValidationException('ID không được để trống.');
    }

    final currentUser = await _requireCurrentAppUser(session);
    final existing = await _entries.getById(session, entryId);
    if (existing == null) {
      throw const NotFoundException('Kế hoạch bữa ăn không tồn tại.');
    }

    await _requireMembership(session, existing.familyGroupId, currentUser.id!);
    return _entries.update(session, entry);
  }

  /// Xóa kế hoạch bữa ăn theo [id].
  Future<bool> delete(Session session, UuidValue id) async {
    final currentUser = await _requireCurrentAppUser(session);
    final existing = await _entries.getById(session, id);
    if (existing == null) {
      throw const NotFoundException('Kế hoạch bữa ăn không tồn tại.');
    }

    await _requireMembership(session, existing.familyGroupId, currentUser.id!);
    return _entries.delete(session, id);
  }

  Future<AppUser> _requireCurrentAppUser(Session session) async {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw const ForbiddenException('Yêu cầu đăng nhập.');
    }
    return _appUsers.getOrCreateByAuthUserId(session, authInfo.authUserId);
  }

  Future<void> _requireMembership(
    Session session,
    UuidValue familyGroupId,
    int appUserId,
  ) async {
    final isMember = await _familyGroups.isMember(
      session,
      familyGroupId,
      appUserId,
    );
    if (!isMember) {
      throw const ForbiddenException(
        'Bạn không phải là thành viên của nhóm gia đình này.',
      );
    }
  }
}
