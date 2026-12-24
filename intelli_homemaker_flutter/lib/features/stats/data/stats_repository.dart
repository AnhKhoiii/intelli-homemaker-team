import '../domain/monthly_food_stat.dart';

abstract interface class StatsRepository {
  /// Biến động thực phẩm của gia đình [familyId] trong [year]/[month].
  Future<List<MonthlyFoodStat>> getMonthlyStats({
    required String familyId,
    required int year,
    required int month,
  });
}
