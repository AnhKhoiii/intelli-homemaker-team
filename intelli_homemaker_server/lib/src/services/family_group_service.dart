import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/user_profile_lookup.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// Nghiệp vụ nhóm gia đình ([FamilyGroup] + [FamilyGroupAppUser]).
///
/// Trưởng nhóm là người tạo nhóm (`FamilyGroup.createById`). Service không
/// xác thực người gọi và không kiểm tra quyền; endpoint làm việc đó trước khi
/// gọi, service chỉ bảo vệ các invariant của dữ liệu.
class FamilyGroupService {
  FamilyGroupService({AppUserService? appUsers})
    : _appUsers = appUsers ?? AppUserService();

  static const int maxNameLength = 100;
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final AppUserService _appUsers;

  /// Tạo nhóm và thêm người tạo làm thành viên đầu tiên (một transaction).
  Future<FamilyGroup> create(
    Session session, {
    required int creatorAppUserId,
    required String name,
  }) async {
    final cleanName = _validateName(name);

    return session.db.transaction((transaction) async {
      final group = await FamilyGroup.db.insertRow(
        session,
        FamilyGroup(name: cleanName, createById: creatorAppUserId),
        transaction: transaction,
      );
      await FamilyGroupAppUser.db.insertRow(
        session,
        FamilyGroupAppUser(
          familyGroupId: group.id!,
          appUserId: creatorAppUserId,
        ),
        transaction: transaction,
      );
      return group;
    });
  }

  Future<FamilyGroup?> getById(Session session, UuidValue groupId) {
    return FamilyGroup.db.findById(session, groupId);
  }

  /// Các nhóm mà [appUserId] là thành viên (kể cả nhóm do mình tạo).
  Future<List<FamilyGroup>> listForUser(
    Session session,
    int appUserId,
  ) async {
    final memberships = await FamilyGroupAppUser.db.find(
      session,
      where: (t) => t.appUserId.equals(appUserId),
      include: FamilyGroupAppUser.include(familyGroup: FamilyGroup.include()),
      orderBy: (t) => t.createdAt,
    );
    return [
      for (final m in memberships)
        if (m.familyGroup != null) m.familyGroup!,
    ];
  }

  Future<bool> isMember(
    Session session,
    UuidValue groupId,
    int appUserId,
  ) async {
    final row = await FamilyGroupAppUser.db.findFirstRow(
      session,
      where: (t) =>
          t.familyGroupId.equals(groupId) & t.appUserId.equals(appUserId),
    );
    return row != null;
  }

  /// Danh sách thành viên kèm [AppUser] và thông tin hồ sơ hiển thị, theo thứ tự tham gia.
  Future<List<FamilyGroupAppUser>> listMembers(
    Session session,
    UuidValue groupId,
  ) async {
    final rows = await FamilyGroupAppUser.db.find(
      session,
      where: (t) => t.familyGroupId.equals(groupId),
      include: FamilyGroupAppUser.include(appUser: AppUser.include()),
      orderBy: (t) => t.createdAt,
    );
    final infoByUser = await UserProfileLookupHelper.resolveByAppUserIds(
      session,
      rows.map((r) => r.appUserId),
    );
    return [
      for (final row in rows)
        row.copyWith(
          displayName: infoByUser[row.appUserId]?.displayName,
          userName: infoByUser[row.appUserId]?.userName,
          email: infoByUser[row.appUserId]?.email,
        ),
    ];
  }

  Future<FamilyGroup> rename(
    Session session,
    UuidValue groupId,
    String name,
  ) async {
    final cleanName = _validateName(name);
    final group = await FamilyGroup.db.findById(session, groupId);
    if (group == null) throw const NotFoundException('Nhóm không tồn tại.');

    return FamilyGroup.db.updateRow(
      session,
      group.copyWith(name: cleanName),
      columns: (t) => [t.name],
    );
  }

  /// Thêm thành viên. Idempotent: đã là thành viên thì trả lại bản ghi cũ.
  Future<FamilyGroupAppUser> addMember(
    Session session,
    UuidValue groupId,
    int appUserId,
  ) async {
    final group = await FamilyGroup.db.findById(session, groupId);
    if (group == null) throw const NotFoundException('Nhóm không tồn tại.');

    final existing = await FamilyGroupAppUser.db.findFirstRow(
      session,
      where: (t) =>
          t.familyGroupId.equals(groupId) & t.appUserId.equals(appUserId),
    );
    final row =
        existing ??
        await FamilyGroupAppUser.db.insertRow(
          session,
          FamilyGroupAppUser(familyGroupId: groupId, appUserId: appUserId),
        );
    final infoByUser = await UserProfileLookupHelper.resolveByAppUserIds(
      session,
      [row.appUserId],
    );
    final info = infoByUser[row.appUserId];
    return row.copyWith(
      displayName: info?.displayName,
      userName: info?.userName,
      email: info?.email,
    );
  }

  /// Xóa thành viên. Trưởng nhóm không thể bị xóa/rời nhóm.
  ///
  /// Trả về `true` nếu có bản ghi bị xóa.
  Future<bool> removeMember(
    Session session,
    UuidValue groupId,
    int appUserId,
  ) async {
    final group = await FamilyGroup.db.findById(session, groupId);
    if (group == null) throw const NotFoundException('Nhóm không tồn tại.');
    if (group.createById == appUserId) {
      throw const ValidationException(
        'Trưởng nhóm không thể rời nhóm; hãy xóa nhóm nếu không còn dùng.',
      );
    }

    final removed = await FamilyGroupAppUser.db.deleteWhere(
      session,
      where: (t) =>
          t.familyGroupId.equals(groupId) & t.appUserId.equals(appUserId),
    );
    return removed.isNotEmpty;
  }

  /// Xóa nhóm cùng danh sách thành viên (một transaction).
  ///
  /// Nếu nhóm còn dữ liệu tham chiếu (ví dụ thực phẩm trong tủ lạnh) database
  /// từ chối xóa; khi đó ném [ConflictException] và không xóa gì cả.
  Future<void> delete(Session session, UuidValue groupId) async {
    final group = await FamilyGroup.db.findById(session, groupId);
    if (group == null) throw const NotFoundException('Nhóm không tồn tại.');

    try {
      await session.db.transaction((transaction) async {
        await FamilyGroupAppUser.db.deleteWhere(
          session,
          where: (t) => t.familyGroupId.equals(groupId),
          transaction: transaction,
        );
        await FamilyGroup.db.deleteRow(
          session,
          group,
          transaction: transaction,
        );
      });
    } on DatabaseException catch (e) {
      session.log(
        'Không xóa được nhóm $groupId: $e',
        level: LogLevel.warning,
      );
      throw const ConflictException(
        'Nhóm vẫn còn dữ liệu liên quan nên chưa thể xóa.',
      );
    }
  }

  String _validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException('Tên nhóm không được để trống.');
    }
    if (trimmed.length > maxNameLength) {
      throw const ValidationException(
        'Tên nhóm tối đa $maxNameLength ký tự.',
      );
    }
    return trimmed;
  }

  /// Thêm thành viên bằng email đăng nhập của họ.
  ///
  /// Ném [ValidationException] khi email sai định dạng và [NotFoundException]
  /// khi không có người dùng với email đó.
  Future<FamilyGroupAppUser> addMemberByEmail(
    Session session,
    UuidValue groupId,
    String email,
  ) async {
    final cleanEmail = email.trim();
    if (cleanEmail.length > 254 || !_emailPattern.hasMatch(cleanEmail)) {
      throw const ValidationException('Email không hợp lệ.');
    }

    final target = await _appUsers.getOrCreateByEmail(session, cleanEmail);
    if (target == null) {
      throw const NotFoundException('Không tìm thấy người dùng với email này.');
    }
    return addMember(session, groupId, target.id!);
  }

  /// Xóa [targetAppUserId] khỏi nhóm khi [callerAppUserId] gọi.
  ///
  /// Trưởng nhóm xóa được bất kỳ ai, thành viên khác chỉ tự rời được. Người
  /// gọi phải đã được kiểm là thành viên nhóm.
  Future<void> removeMemberAs(
    Session session,
    UuidValue groupId, {
    required int callerAppUserId,
    required int targetAppUserId,
  }) async {
    final group = await getById(session, groupId);
    final isSelf = targetAppUserId == callerAppUserId;
    final isLeader = group?.createById == callerAppUserId;
    if (!isSelf && !isLeader) {
      throw const ForbiddenException(
        'Chỉ trưởng nhóm mới được xóa thành viên khác.',
      );
    }

    final removed = await removeMember(session, groupId, targetAppUserId);
    if (!removed) {
      throw const NotFoundException('Người này không thuộc nhóm.');
    }
  }
}
