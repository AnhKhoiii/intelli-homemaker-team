import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../domain/monthly_food_stat.dart';
import 'monthly_stat_mapper.dart';
import 'stats_repository.dart';

/// Repository thống kê kết nối Serverpod Endpoint ([FridgeStatsEndpoint]).
class ServerpodStatsRepository implements StatsRepository {
  ServerpodStatsRepository({required this.client});

  final protocol.Client client;

  @override
  Future<List<MonthlyFoodStat>> getMonthlyStats({
    required String familyId,
    required int year,
    required int month,
  }) async {
    final result = await client.fridgeStats.getMonthlyStats(
      protocol.UuidValue.fromString(familyId),
      year: year,
      month: month,
    );
    return result.map(monthlyFoodStatFromProtocol).toList();
  }
}
