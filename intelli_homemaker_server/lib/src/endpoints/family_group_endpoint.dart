import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/access/family_access.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:serverpod/serverpod.dart';

/// API nhóm gia đình.
///
/// Phân quyền:
/// - Mọi method yêu cầu đăng nhập.
/// - Xem nhóm / danh sách thành viên: chỉ thành viên của nhóm.
/// - Đổi tên, thêm thành viên, xóa nhóm: chỉ trưởng nhóm (người tạo).
/// - Xóa thành viên: trưởng nhóm xóa bất kỳ ai (trừ chính mình), hoặc một
///   thành viên tự rời nhóm.
class FamilyGroupEndpoint extends Endpoint {
  FamilyGroupEndpoint({FamilyAccess? access, FamilyGroupService? groups})
    : _access = access ?? FamilyAccess(),
      _groups = groups ?? FamilyGroupService();

  final FamilyAccess _access;
  final FamilyGroupService _groups;

  @override
  bool get requireLogin => true;

  /// Tạo nhóm; người gọi trở thành trưởng nhóm và thành viên đầu tiên.
  Future<FamilyGroup> create(Session session, String name) async {
    final me = await _access.requireCaller(session);
    return _groups.create(session, creatorAppUserId: me.id!, name: name);
  }

  /// Các nhóm người gọi đang tham gia.
  Future<List<FamilyGroup>> listMine(Session session) async {
    final me = await _access.requireCaller(session);
    return _groups.listForUser(session, me.id!);
  }

  Future<FamilyGroup> getById(Session session, UuidValue groupId) async {
    final me = await _access.requireCaller(session);
    return _access.requireGroupMember(session, groupId, me.id!);
  }

  Future<List<FamilyGroupAppUser>> listMembers(
    Session session,
    UuidValue groupId,
  ) async {
    final me = await _access.requireCaller(session);
    await _access.requireGroupMember(session, groupId, me.id!);
    return _groups.listMembers(session, groupId);
  }

  Future<FamilyGroup> rename(
    Session session,
    UuidValue groupId,
    String name,
  ) async {
    final me = await _access.requireCaller(session);
    await _access.requireLeader(session, groupId, me.id!);
    return _groups.rename(session, groupId, name);
  }

  /// Thêm thành viên bằng email đăng nhập của họ (chỉ trưởng nhóm).
  Future<FamilyGroupAppUser> addMemberByEmail(
    Session session,
    UuidValue groupId,
    String email,
  ) async {
    final me = await _access.requireCaller(session);
    await _access.requireLeader(session, groupId, me.id!);
    return _groups.addMemberByEmail(session, groupId, email);
  }

  /// Xóa [appUserId] khỏi nhóm, hoặc tự rời nhóm khi [appUserId] là chính mình.
  Future<void> removeMember(
    Session session,
    UuidValue groupId,
    int appUserId,
  ) async {
    final me = await _access.requireCaller(session);
    await _access.requireGroupMember(session, groupId, me.id!);
    await _groups.removeMemberAs(
      session,
      groupId,
      callerAppUserId: me.id!,
      targetAppUserId: appUserId,
    );
  }

  /// Xóa nhóm (chỉ trưởng nhóm).
  Future<void> delete(Session session, UuidValue groupId) async {
    final me = await _access.requireCaller(session);
    await _access.requireLeader(session, groupId, me.id!);
    await _groups.delete(session, groupId);
  }
}
