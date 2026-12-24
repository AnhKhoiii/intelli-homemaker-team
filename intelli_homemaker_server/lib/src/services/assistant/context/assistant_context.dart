import 'package:intelli_homemaker_server/src/generated/protocol.dart';

/// Một mục lịch bữa ăn được gán mã ngắn `M1..Mn` để không lộ UUID.
class IndexedMealPlan {
  const IndexedMealPlan({required this.ref, required this.entry});

  final String ref;
  final MealPlanEntry entry;
}

/// Một công việc gia đình được gán mã ngắn `T1..Tn` và đã làm sạch nhãn.
class IndexedFamilyTask {
  const IndexedFamilyTask({
    required this.ref,
    required this.task,
    required this.cleanDescription,
    required this.isCompleted,
  });

  final String ref;
  final FamilyTask task;
  final String cleanDescription;
  final bool isCompleted;
}

/// Một phần dữ liệu AI đã yêu cầu đọc thêm ở lượt 1 (trừ `fullFridge`, chỉ
/// mở rộng danh sách tủ lạnh nên không tạo phần nào).
sealed class ExtraContextSection {
  const ExtraContextSection();
}

/// Lịch bữa ăn trong một khoảng ngày. [fromDate] và [toDate] là chuỗi
/// `yyyy-MM-dd` đã kiểm.
class MealPlanRangeSection extends ExtraContextSection {
  const MealPlanRangeSection({
    required this.fromDate,
    required this.toDate,
    required this.plans,
  });

  final String fromDate;
  final String toDate;
  final List<IndexedMealPlan> plans;
}

/// Danh sách công việc, có hoặc không gồm việc đã xong.
class TaskListSection extends ExtraContextSection {
  const TaskListSection({required this.includeCompleted, required this.tasks});

  final bool includeCompleted;
  final List<IndexedFamilyTask> tasks;
}

/// Thống kê tủ lạnh của một tháng.
class MonthlyStatsSection extends ExtraContextSection {
  const MonthlyStatsSection({
    required this.year,
    required this.month,
    required this.stats,
  });

  final int year;
  final int month;
  final List<FridgeFoodMonthlyStat> stats;
}

/// Toàn bộ ngữ cảnh gia đình nạp cho một lượt hỏi trợ lý.
class AssistantContextBundle {
  const AssistantContextBundle({
    required this.allFridgeItems,
    required this.promptFridgeItems,
    required this.mealPlans,
    required this.tasks,
    required this.monthlyStats,
    required this.statsYear,
    required this.statsMonth,
    required this.allowUnsavedMealPlan,
    this.extraSections = const [],
  });

  final List<FridgeItem> allFridgeItems;
  final List<FridgeItem> promptFridgeItems;
  int get totalFridgeCount => allFridgeItems.length;

  final List<IndexedMealPlan> mealPlans;
  final List<IndexedFamilyTask> tasks;
  final List<FridgeFoodMonthlyStat> monthlyStats;
  final int statsYear;
  final int statsMonth;
  final bool allowUnsavedMealPlan;
  final List<ExtraContextSection> extraSections;

  AssistantContextBundle copyWith({
    List<FridgeItem>? allFridgeItems,
    List<FridgeItem>? promptFridgeItems,
    List<IndexedMealPlan>? mealPlans,
    List<IndexedFamilyTask>? tasks,
    List<FridgeFoodMonthlyStat>? monthlyStats,
    int? statsYear,
    int? statsMonth,
    bool? allowUnsavedMealPlan,
    List<ExtraContextSection>? extraSections,
  }) => AssistantContextBundle(
    allFridgeItems: allFridgeItems ?? this.allFridgeItems,
    promptFridgeItems: promptFridgeItems ?? this.promptFridgeItems,
    mealPlans: mealPlans ?? this.mealPlans,
    tasks: tasks ?? this.tasks,
    monthlyStats: monthlyStats ?? this.monthlyStats,
    statsYear: statsYear ?? this.statsYear,
    statsMonth: statsMonth ?? this.statsMonth,
    allowUnsavedMealPlan: allowUnsavedMealPlan ?? this.allowUnsavedMealPlan,
    extraSections: extraSections ?? this.extraSections,
  );
}
