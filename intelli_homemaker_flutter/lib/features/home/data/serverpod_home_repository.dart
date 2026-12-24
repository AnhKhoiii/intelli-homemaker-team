import '../../fridge/data/fridge_repository.dart';
import '../../../shared/utils/vietnam_date.dart';
import '../../meal_plan/data/meal_plan_repository.dart';
import '../../settings/data/settings_repository.dart';
import '../../tasks/data/task_repository.dart';
import '../../tasks/domain/task_item.dart';
import '../domain/home_summary.dart';
import 'home_repository.dart';

/// Repository tổng quan trang chủ tổng hợp dữ liệu thời gian thực từ các Serverpod Repositories.
class ServerpodHomeRepository implements HomeRepository {
  ServerpodHomeRepository({
    required TaskRepository taskRepository,
    required FridgeRepository fridgeRepository,
    required MealPlanRepository mealPlanRepository,
    required SettingsRepository settingsRepository,
  }) : _taskRepo = taskRepository,
       _fridgeRepo = fridgeRepository,
       _mealPlanRepo = mealPlanRepository,
       _settingsRepo = settingsRepository;

  final TaskRepository _taskRepo;
  final FridgeRepository _fridgeRepo;
  final MealPlanRepository _mealPlanRepo;
  final SettingsRepository _settingsRepo;

  @override
  Future<HomeSummary> loadSummary(DateTime date) async {
    final profile = await _settingsRepo.getProfile();
    final personalTasks = await _taskRepo.getTasks(TaskScope.personal);
    final familyTasks = await _taskRepo.getTasks(TaskScope.family);

    final allTasks = [...personalTasks, ...familyTasks];
    final openTasksList = allTasks.where((t) => !t.isDone).toList();
    final openTaskCount = openTasksList.length;

    final openTasksSummaries = openTasksList.take(3).map((t) {
      return TaskSummaryItem(
        id: t.id,
        title: t.title,
        dueDate: t.dueDate,
        assigneeName: t.assignee?.name,
        isDone: t.isDone,
      );
    }).toList();

    final fridgeItems = await _fridgeRepo.getFridgeItems();
    final targetDay = date;

    final expiringItems = fridgeItems.where((item) {
      if (item.expiryDate == null) return false;
      final diff = daysBetween(targetDay, item.expiryDate!);
      return diff >= 0 && diff <= 3;
    }).toList();

    final useSoonSummaries = expiringItems.map((item) {
      return ExpiringItemSummary(
        name: item.name,
        daysUntilExpiry: daysBetween(targetDay, item.expiryDate!),
      );
    }).toList();

    // Lịch bữa ăn làm việc với ngày theo giờ máy; đưa ngày UTC vào sẽ bị
    // đổi múi giờ và lùi một ngày trên máy ở UTC âm.
    final plannedMeals = await _mealPlanRepo.getPlanForDate(
      DateTime(date.year, date.month, date.day),
    );
    final availableDishes = await _mealPlanRepo.getAvailableDishes();
    final dishMap = {for (final d in availableDishes) d.id: d};

    final upNextMeals = plannedMeals.map((planned) {
      final dish = dishMap[planned.dishId];
      return PlannedMealSummary(
        dishName: dish?.name ?? 'Món ăn',
        mealType: planned.mealType.label,
        time: dish != null ? '${dish.preparationMinutes} phút' : null,
      );
    }).toList();

    return HomeSummary(
      userName: profile.name,
      openTaskCount: openTaskCount,
      expiringFoodCount: expiringItems.length,
      mealsTodayCount: plannedMeals.length,
      openTasks: openTasksSummaries,
      useSoonItems: useSoonSummaries,
      upNextMeals: upNextMeals,
    );
  }
}
