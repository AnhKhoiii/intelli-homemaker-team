enum HomeDestination {
  tasks,
  fridge,
  mealPlan,
}

class ExpiringItemSummary {
  const ExpiringItemSummary({
    required this.name,
    required this.daysUntilExpiry,
    this.category,
  });

  final String name;
  final int daysUntilExpiry;
  final String? category;
}

class TaskSummaryItem {
  const TaskSummaryItem({
    required this.id,
    required this.title,
    this.dueDate,
    this.assigneeName,
    this.isDone = false,
  });

  final String id;
  final String title;
  final DateTime? dueDate;
  final String? assigneeName;
  final bool isDone;
}

class PlannedMealSummary {
  const PlannedMealSummary({
    required this.dishName,
    required this.mealType,
    this.time,
  });

  final String dishName;
  final String mealType;
  final String? time;
}

class HomeSummary {
  const HomeSummary({
    required this.userName,
    required this.openTaskCount,
    required this.expiringFoodCount,
    required this.mealsTodayCount,
    this.openTasks = const [],
    this.useSoonItems = const [],
    this.upNextMeals = const [],
  });

  final String userName;
  final int openTaskCount;
  final int expiringFoodCount;
  final int mealsTodayCount;
  final List<TaskSummaryItem> openTasks;
  final List<ExpiringItemSummary> useSoonItems;
  final List<PlannedMealSummary> upNextMeals;
}
