import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// Xác định người gọi và kiểm tra tư cách thành viên gia đình.
///
/// Đây là nơi duy nhất đọc danh tính từ [Session] cho việc kiểm quyền gia đình.
/// Service không được làm vậy: nó nhận mã người gọi qua tham số.
class FamilyAccess {
  FamilyAccess({AppUserService? appUsers, FamilyGroupService? familyGroups})
    : _appUsers = appUsers ?? AppUserService(),
      _familyGroups = familyGroups ?? FamilyGroupService();

  final AppUserService _appUsers;
  final FamilyGroupService _familyGroups;

  /// Trả [AppUser] của người đang đăng nhập (tạo lười nếu chưa có).
  ///
  /// Không gọi trong một transaction đang mở, vì tạo lười có thể làm hỏng nó.
  Future<AppUser> requireCaller(Session session) async {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw const ForbiddenException('Yêu cầu đăng nhập.');
    }
    return _appUsers.getOrCreateByAuthUserId(session, authInfo.authUserId);
  }

  /// Ném [ForbiddenException] nếu [appUserId] không thuộc [familyGroupId].
  Future<void> requireMember(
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

  /// Trả nhóm nếu [appUserId] là thành viên.
  ///
  /// Nhóm không tồn tại và người ngoài nhóm cùng nhận [NotFoundException]
  /// "Nhóm không tồn tại." để không lộ sự tồn tại của nhóm. Khác với
  /// [requireMember], dùng cho API quản lý chính nhóm.
  Future<FamilyGroup> requireGroupMember(
    Session session,
    UuidValue familyGroupId,
    int appUserId,
  ) async {
    final group = await _familyGroups.getById(session, familyGroupId);
    if (group == null ||
        !await _familyGroups.isMember(session, familyGroupId, appUserId)) {
      throw const NotFoundException('Nhóm không tồn tại.');
    }
    return group;
  }

  /// Như [requireGroupMember], và ném [ForbiddenException] nếu [appUserId]
  /// không phải trưởng nhóm (người tạo).
  Future<FamilyGroup> requireLeader(
    Session session,
    UuidValue familyGroupId,
    int appUserId,
  ) async {
    final group = await requireGroupMember(session, familyGroupId, appUserId);
    if (group.createById != appUserId) {
      throw const ForbiddenException('Chỉ trưởng nhóm mới có quyền này.');
    }
    return group;
  }
}
