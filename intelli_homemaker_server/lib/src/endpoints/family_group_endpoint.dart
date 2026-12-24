import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// API nhóm gia đình.
///
/// Phân quyền:
/// - Mọi method yêu cầu đăng nhập.
/// - Xem nhóm / danh sách thành viên: chỉ thành viên của nhóm.
/// - Đổi tên, thêm thành viên, xóa nhóm: chỉ trưởng nhóm (người tạo).
/// - Xóa thành viên: trưởng nhóm xóa bất kỳ ai (trừ chính mình), hoặc một
///   thành viên tự rời nhóm.
class FamilyGroupEndpoint extends Endpoint {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final FamilyGroupService _groups = FamilyGroupService();
  final AppUserService _appUsers = AppUserService();

  @override
  bool get requireLogin => true;

  /// Tạo nhóm; người gọi trở thành trưởng nhóm và thành viên đầu tiên.
  Future<FamilyGroup> create(Session session, String name) async {
    final me = await _currentAppUser(session);
    return _groups.create(
      session,
      creatorAppUserId: me.id!,
      name: name,
    );
  }

  /// Các nhóm người gọi đang tham gia.
  Future<List<FamilyGroup>> listMine(Session session) async {
    final me = await _currentAppUser(session);
    return _groups.listForUser(session, me.id!);
  }

  Future<FamilyGroup> getById(Session session, UuidValue groupId) async {
    final me = await _currentAppUser(session);
    return _requireMemberOf(session, groupId, me);
  }

  Future<List<FamilyGroupAppUser>> listMembers(
    Session session,
    UuidValue groupId,
  ) async {
    final me = await _currentAppUser(session);
    await _requireMemberOf(session, groupId, me);
    return _groups.listMembers(session, groupId);
  }

  Future<FamilyGroup> rename(
    Session session,
    UuidValue groupId,
    String name,
  ) async {
    final me = await _currentAppUser(session);
    await _requireLeaderOf(session, groupId, me);
    return _groups.rename(session, groupId, name);
  }

  /// Thêm thành viên bằng email đăng nhập của họ (chỉ trưởng nhóm).
  Future<FamilyGroupAppUser> addMemberByEmail(
    Session session,
    UuidValue groupId,
    String email,
  ) async {
    final me = await _currentAppUser(session);
    await _requireLeaderOf(session, groupId, me);

    final cleanEmail = email.trim();
    if (cleanEmail.length > 254 || !_emailPattern.hasMatch(cleanEmail)) {
      throw const ValidationException('Email không hợp lệ.');
    }

    final target = await _appUsers.getOrCreateByEmail(session, cleanEmail);
    if (target == null) {
      throw const NotFoundException('Không tìm thấy người dùng với email này.');
    }
    return _groups.addMember(session, groupId, target.id!);
  }

  /// Xóa [appUserId] khỏi nhóm, hoặc tự rời nhóm khi [appUserId] là chính mình.
  Future<void> removeMember(
    Session session,
    UuidValue groupId,
    int appUserId,
  ) async {
    final me = await _currentAppUser(session);
    final group = await _requireMemberOf(session, groupId, me);

    final isSelf = appUserId == me.id;
    final isLeader = group.createById == me.id;
    if (!isSelf && !isLeader) {
      throw const ForbiddenException(
        'Chỉ trưởng nhóm mới được xóa thành viên khác.',
      );
    }

    final removed = await _groups.removeMember(session, groupId, appUserId);
    if (!removed) {
      throw const NotFoundException('Người này không thuộc nhóm.');
    }
  }

  /// Xóa nhóm (chỉ trưởng nhóm).
  Future<void> delete(Session session, UuidValue groupId) async {
    final me = await _currentAppUser(session);
    await _requireLeaderOf(session, groupId, me);
    await _groups.delete(session, groupId);
  }

  Future<AppUser> _currentAppUser(Session session) {
    final authUserId = session.authenticated?.authUserId;
    if (authUserId == null) {
      throw const ForbiddenException('Cần đăng nhập.');
    }
    return _appUsers.getOrCreateByAuthUserId(session, authUserId);
  }

  /// Trả về nhóm nếu [me] là thành viên. Nhóm không tồn tại và người gọi
  /// không phải thành viên cùng trả [NotFoundException] để không lộ sự tồn tại.
  Future<FamilyGroup> _requireMemberOf(
    Session session,
    UuidValue groupId,
    AppUser me,
  ) async {
    final group = await _groups.getById(session, groupId);
    if (group == null || !await _groups.isMember(session, groupId, me.id!)) {
      throw const NotFoundException('Nhóm không tồn tại.');
    }
    return group;
  }

  Future<FamilyGroup> _requireLeaderOf(
    Session session,
    UuidValue groupId,
    AppUser me,
  ) async {
    final group = await _requireMemberOf(session, groupId, me);
    if (group.createById != me.id) {
      throw const ForbiddenException('Chỉ trưởng nhóm mới có quyền này.');
    }
    return group;
  }
}
