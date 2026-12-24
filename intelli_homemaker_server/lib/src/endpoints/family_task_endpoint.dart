import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/family_task_service.dart';
import 'package:intelli_homemaker_server/src/services/scheduled_notify_instance_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// API quản lý công việc gia đình ([FamilyTask]).
///
/// Yêu cầu đăng nhập. Mọi thao tác đều kiểm tra quyền thành viên trong nhóm gia đình
/// tương ứng trước khi xử lý.
class FamilyTaskEndpoint extends Endpoint {
  final FamilyTaskService _tasks = FamilyTaskService();
  final FamilyGroupService _familyGroups = FamilyGroupService();
  final AppUserService _appUsers = AppUserService();
  final ScheduledNotifyInstanceService _notifications =
      ScheduledNotifyInstanceService();

  @override
  bool get requireLogin => true;

  /// Tạo công việc mới trong nhóm gia đình.
  ///
  /// Người gọi phải là thành viên nhóm. Người được giao việc (`assignedToId`)
  /// cũng phải là thành viên nhóm.
  /// Nếu có hạn chót (`dueDate`), tự động lên lịch thông báo nhắc việc.
  Future<FamilyTask> create(Session session, FamilyTask task) async {
    final currentUser = await _requireCurrentAppUser(session);
    await _requireMembership(session, task.familyGroupId, currentUser.id!);

    final isPersonal = FamilyTaskService.isPersonalDescription(
      task.description,
    );
    // Liên kết lời nhắc do server quản lý, bỏ qua giá trị client gửi.
    final sanitizedTask = task.copyWith(
      scheduledNotifyInstanceId: null,
      assignedToId: isPersonal ? currentUser.id! : task.assignedToId,
    );

    if (!isPersonal) {
      final isAssigneeMember = await _familyGroups.isMember(
        session,
        sanitizedTask.familyGroupId,
        sanitizedTask.assignedToId,
      );
      if (!isAssigneeMember) {
        throw const ValidationException(
          'Người được giao việc phải là thành viên trong nhóm gia đình.',
        );
      }
    }

    final created = await _tasks.create(
      session,
      sanitizedTask,
      creatorAppUserId: currentUser.id!,
    );

    if (sanitizedTask.dueDate == null) return created;

    final reminder = await _notifications.create(
      session,
      ScheduledNotifyInstance(
        description: 'Nhắc việc: ${created.name}',
        targetId: created.assignedToId,
        scheduledAt: sanitizedTask.dueDate,
      ),
    );
    return _tasks.linkReminder(session, created, reminder.id!);
  }

  /// Lấy danh sách công việc của nhóm gia đình [familyGroupId].
  ///
  /// Người gọi phải là thành viên của nhóm. Công việc cá nhân chỉ hiển thị cho người tạo.
  Future<List<FamilyTask>> listByFamily(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    final currentUser = await _requireCurrentAppUser(session);
    await _requireMembership(session, familyGroupId, currentUser.id!);

    return _tasks.listForFamily(
      session,
      familyGroupId,
      viewerAppUserId: currentUser.id!,
      limit: limit,
      offset: offset,
    );
  }

  /// Lấy chi tiết công việc theo [taskId].
  ///
  /// Người gọi phải là thành viên của nhóm gia đình sở hữu công việc này.
  Future<FamilyTask> getById(Session session, UuidValue taskId) async {
    final currentUser = await _requireCurrentAppUser(session);
    final task = await _tasks.getById(session, taskId);
    if (task == null) {
      throw const NotFoundException('Công việc không tồn tại.');
    }

    await _requireMembership(session, task.familyGroupId, currentUser.id!);
    _requirePersonalOwner(task, currentUser.id!);
    return task;
  }

  /// Cập nhật thông tin công việc.
  ///
  /// Người gọi phải là thành viên của nhóm gia đình sở hữu công việc này.
  /// Nếu chỉ định người thực hiện mới (`assignedToId`), người đó cũng phải là thành viên nhóm.
  Future<FamilyTask> update(Session session, FamilyTask task) async {
    final taskId = task.id;
    if (taskId == null) {
      throw const ValidationException('ID công việc không được để trống.');
    }

    final currentUser = await _requireCurrentAppUser(session);
    final existing = await _tasks.getById(session, taskId);
    if (existing == null) {
      throw const NotFoundException('Công việc không tồn tại.');
    }

    await _requireMembership(session, existing.familyGroupId, currentUser.id!);
    _requirePersonalOwner(existing, currentUser.id!);

    final isPersonal = FamilyTaskService.isPersonalDescription(
      task.description,
    );
    final sanitizedTask = isPersonal
        ? task.copyWith(assignedToId: currentUser.id!)
        : task;

    if (!isPersonal && sanitizedTask.assignedToId != existing.assignedToId) {
      final isNewAssigneeMember = await _familyGroups.isMember(
        session,
        existing.familyGroupId,
        sanitizedTask.assignedToId,
      );
      if (!isNewAssigneeMember) {
        throw const ValidationException(
          'Người được giao việc phải là thành viên trong nhóm gia đình.',
        );
      }
    }

    return _tasks.update(session, sanitizedTask);
  }

  /// Xóa công việc theo [taskId].
  ///
  /// Người gọi phải là thành viên của nhóm gia đình sở hữu công việc này.
  Future<bool> delete(Session session, UuidValue taskId) async {
    final currentUser = await _requireCurrentAppUser(session);
    final existing = await _tasks.getById(session, taskId);
    if (existing == null) {
      throw const NotFoundException('Công việc không tồn tại.');
    }

    await _requireMembership(session, existing.familyGroupId, currentUser.id!);
    _requirePersonalOwner(existing, currentUser.id!);
    return _tasks.delete(session, taskId);
  }

  void _requirePersonalOwner(FamilyTask task, int callerId) {
    if (FamilyTaskService.isPersonalDescription(task.description) &&
        task.createById != callerId) {
      throw const ForbiddenException(
        'Bạn không có quyền truy cập công việc cá nhân của người khác.',
      );
    }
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
