import 'package:intelli_homemaker_server/src/access/family_access.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/family_task_service.dart';
import 'package:serverpod/serverpod.dart';

/// API quản lý công việc gia đình ([FamilyTask]).
///
/// Yêu cầu đăng nhập. Endpoint chỉ xác định người gọi, kiểm tra họ thuộc gia
/// đình rồi gọi [FamilyTaskService]; mọi luật nghiệp vụ nằm trong service.
class FamilyTaskEndpoint extends Endpoint {
  /// Serverpod tạo endpoint không tham số, nên mọi tham số phải tùy chọn.
  FamilyTaskEndpoint({FamilyAccess? access, FamilyTaskService? tasks})
    : _access = access ?? FamilyAccess(),
      _tasks = tasks ?? FamilyTaskService();

  final FamilyAccess _access;
  final FamilyTaskService _tasks;

  @override
  bool get requireLogin => true;

  /// Tạo công việc mới trong nhóm gia đình. Người gọi phải là thành viên nhóm.
  Future<FamilyTask> create(Session session, FamilyTask task) async {
    final caller = await _access.requireCaller(session);
    await _access.requireMember(session, task.familyGroupId, caller.id!);
    return _tasks.create(session, task, creatorAppUserId: caller.id!);
  }

  /// Lấy danh sách công việc của nhóm gia đình [familyGroupId].
  ///
  /// Công việc cá nhân chỉ hiển thị cho người tạo.
  Future<List<FamilyTask>> listByFamily(
    Session session,
    UuidValue familyGroupId, {
    int? limit,
    int? offset,
  }) async {
    final caller = await _access.requireCaller(session);
    await _access.requireMember(session, familyGroupId, caller.id!);
    return _tasks.listForFamily(
      session,
      familyGroupId,
      viewerAppUserId: caller.id!,
      limit: limit,
      offset: offset,
    );
  }

  /// Lấy chi tiết công việc theo [taskId].
  Future<FamilyTask> getById(Session session, UuidValue taskId) async {
    final caller = await _access.requireCaller(session);
    final familyId = await _tasks.familyIdOf(session, taskId);
    await _access.requireMember(session, familyId, caller.id!);
    return _tasks.getById(session, taskId, callerAppUserId: caller.id!);
  }

  /// Cập nhật thông tin công việc.
  Future<FamilyTask> update(Session session, FamilyTask task) async {
    final caller = await _access.requireCaller(session);
    final familyId = await _tasks.familyIdOf(session, task.id);
    await _access.requireMember(session, familyId, caller.id!);
    return _tasks.update(session, task, callerAppUserId: caller.id!);
  }

  /// Xóa công việc theo [taskId].
  Future<bool> delete(Session session, UuidValue taskId) async {
    final caller = await _access.requireCaller(session);
    final familyId = await _tasks.familyIdOf(session, taskId);
    await _access.requireMember(session, familyId, caller.id!);
    return _tasks.delete(session, taskId, callerAppUserId: caller.id!);
  }
}
