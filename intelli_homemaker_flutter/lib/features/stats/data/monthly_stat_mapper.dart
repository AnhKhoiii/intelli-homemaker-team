import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../domain/monthly_food_stat.dart';

/// Đổi [protocol.FridgeFoodMonthlyStat] của Serverpod sang [MonthlyFoodStat].
MonthlyFoodStat monthlyFoodStatFromProtocol(
  protocol.FridgeFoodMonthlyStat stat,
) {
  return MonthlyFoodStat(
    foodId: stat.foodItem.id?.uuid ?? '',
    foodName: stat.foodItem.name,
    unitName: stat.unitName,
    openingQuantity: stat.openingQuantity,
    totalAdded: stat.totalAdded,
    totalConsumed: stat.totalConsumed,
    closingQuantity: stat.closingQuantity,
    entries: [
      for (final entry in stat.entries)
        StatEntry(
          timestamp: entry.timestamp,
          quantityChange: entry.quantityChange,
          unitName: entry.unitName,
        ),
    ],
  );
}
