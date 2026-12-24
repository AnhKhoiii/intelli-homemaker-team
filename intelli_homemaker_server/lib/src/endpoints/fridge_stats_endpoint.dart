import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/app_user_service.dart';
import 'package:intelli_homemaker_server/src/services/family_group_service.dart';
import 'package:intelli_homemaker_server/src/services/fridge_stats_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

/// API thống kê mua sắm và tiêu thụ thực phẩm theo tháng của nhóm gia đình.
class FridgeStatsEndpoint extends Endpoint {
  final FridgeStatsService _statsService = FridgeStatsService();
  final FamilyGroupService _familyGroups = FamilyGroupService();
  final AppUserService _appUsers = AppUserService();

  @override
  bool get requireLogin => true;

  /// Lấy báo cáo thống kê thực phẩm của gia đình [familyGroupId] trong [year]/[month].
  Future<List<FridgeFoodMonthlyStat>> getMonthlyStats(
    Session session,
    UuidValue familyGroupId, {
    required int year,
    required int month,
  }) async {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw const ForbiddenException('Yêu cầu đăng nhập.');
    }

    final currentUser = await _appUsers.getOrCreateByAuthUserId(
      session,
      authInfo.authUserId,
    );
    final isMember = await _familyGroups.isMember(
      session,
      familyGroupId,
      currentUser.id!,
    );
    if (!isMember) {
      throw const ForbiddenException(
        'Bạn không phải là thành viên của nhóm gia đình này.',
      );
    }

    return _statsService.getMonthlyStats(
      session,
      familyGroupId,
      year: year,
      month: month,
    );
  }
}
