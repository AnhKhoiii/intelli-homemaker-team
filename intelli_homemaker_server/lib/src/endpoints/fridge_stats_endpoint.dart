import 'package:intelli_homemaker_server/src/access/family_access.dart';
import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/fridge_stats_service.dart';
import 'package:serverpod/serverpod.dart';

/// API thống kê mua sắm và tiêu thụ thực phẩm theo tháng của nhóm gia đình.
class FridgeStatsEndpoint extends Endpoint {
  FridgeStatsEndpoint({FamilyAccess? access, FridgeStatsService? stats})
    : _access = access ?? FamilyAccess(),
      _stats = stats ?? FridgeStatsService();

  final FamilyAccess _access;
  final FridgeStatsService _stats;

  @override
  bool get requireLogin => true;

  /// Lấy báo cáo thống kê thực phẩm của gia đình [familyGroupId] trong [year]/[month].
  Future<List<FridgeFoodMonthlyStat>> getMonthlyStats(
    Session session,
    UuidValue familyGroupId, {
    required int year,
    required int month,
  }) async {
    final caller = await _access.requireCaller(session);
    await _access.requireMember(session, familyGroupId, caller.id!);

    return _stats.getMonthlyStats(
      session,
      familyGroupId,
      year: year,
      month: month,
    );
  }
}
