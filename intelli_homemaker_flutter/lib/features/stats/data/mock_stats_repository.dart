import '../domain/monthly_food_stat.dart';
import 'stats_repository.dart';

/// Bản giả cho chế độ chưa có server và cho test.
class MockStatsRepository implements StatsRepository {
  MockStatsRepository({this.stats = const []});

  final List<MonthlyFoodStat> stats;

  @override
  Future<List<MonthlyFoodStat>> getMonthlyStats({
    required String familyId,
    required int year,
    required int month,
  }) async => stats;
}
