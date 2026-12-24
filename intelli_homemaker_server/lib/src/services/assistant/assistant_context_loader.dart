import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/vietnam_date_helper.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_settings_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_text.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/assistant_context.dart';
import 'package:intelli_homemaker_server/src/services/assistant/context/context_fetch_request.dart';
import 'package:intelli_homemaker_server/src/services/fridge_item_service.dart';
import 'package:intelli_homemaker_server/src/services/fridge_stats_service.dart';
import 'package:serverpod/serverpod.dart';

/// Đọc và định dạng ngữ cảnh gia đình cho trợ lý AI.
///
/// Tuyệt đối không đưa tên người, email, tên gia đình, `assignedTo`,
/// `createBy` hay UUID thật vào chuỗi lời nhắc.
class AssistantContextLoader {
  AssistantContextLoader({
    FridgeItemService? fridgeItems,
    FridgeStatsService? fridgeStats,
    AssistantSettingsService? settings,
  }) : _fridgeItems = fridgeItems ?? FridgeItemService(),
       _fridgeStats = fridgeStats ?? FridgeStatsService(),
       _settings = settings ?? AssistantSettingsService();

  static const int defaultFridgeLimit = 200;
  static const int defaultMealPlanDays = 7;
  static const int defaultTasksLimit = 30;
  static const int defaultMonthlyStatsLimit = 30;
  static const int maxAllTasksLimit = 100;

  final FridgeItemService _fridgeItems;
  final FridgeStatsService _fridgeStats;
  final AssistantSettingsService _settings;

  /// Đọc ngữ cảnh mặc định cho lượt 1: toàn bộ tủ lạnh (hiển thị 200 món đầu),
  /// lịch ăn 7 ngày tới, tối đa 30 công việc mở, thống kê tháng hiện tại và
  /// cài đặt `allowUnsavedMealPlan`.
  Future<AssistantContextBundle> loadDefault(
    Session session, {
    required int appUserId,
    required UuidValue familyGroupId,
    required DateTime now,
  }) async {
    final vnToday = VietnamDateHelper.date(now);
    final allFridge = await _fridgeItems.listForAssistant(
      session,
      familyGroupId,
      limit: null,
    );

    final mealStart = VietnamDateHelper.startOfDayOf(vnToday);
    final mealEndExclusive = VietnamDateHelper.startOfDayOf(
      vnToday.add(const Duration(days: defaultMealPlanDays)),
    );
    final rawMealPlans = await MealPlanEntry.db.find(
      session,
      where: (t) =>
          t.familyGroupId.equals(familyGroupId) &
          (t.scheduledAt >= mealStart) &
          (t.scheduledAt < mealEndExclusive),
      orderByList: (t) => [t.scheduledAt.asc(), t.createdAt.asc()],
    );

    final rawTasks = await FamilyTask.db.find(
      session,
      where: (t) =>
          t.familyGroupId.equals(familyGroupId) &
          (t.description.equals(null) | (~t.description.ilike('%[done]%'))) &
          ((t.description.equals(null) |
                  (~t.description.ilike('%[personal]%'))) |
              t.createById.equals(appUserId)),
      orderByList: (t) => [t.dueDate.asc(), t.createdAt.desc()],
      limit: defaultTasksLimit,
    );

    final stats = await _loadTopStats(
      session,
      familyGroupId,
      year: vnToday.year,
      month: vnToday.month,
    );
    final userSettings = await _settings.getForUser(session, appUserId);

    return AssistantContextBundle(
      allFridgeItems: allFridge,
      promptFridgeItems: allFridge.take(defaultFridgeLimit).toList(),
      mealPlans: [
        for (final (index, entry) in rawMealPlans.indexed)
          IndexedMealPlan(ref: 'M${index + 1}', entry: entry),
      ],
      tasks: [
        for (final (index, task) in rawTasks.indexed)
          _indexTask('T${index + 1}', task),
      ],
      monthlyStats: stats,
      statsYear: vnToday.year,
      statsMonth: vnToday.month,
      allowUnsavedMealPlan: userSettings.allowUnsavedMealPlan,
    );
  }

  /// Đọc bổ sung tối đa [maxFetchRequests] mục theo yêu cầu từ lượt 1.
  Future<AssistantContextBundle> loadRequested(
    Session session, {
    required UuidValue familyGroupId,
    required AssistantContextBundle base,
    required List<ContextFetchRequest> requests,
    required DateTime now,
    int? appUserId,
  }) async {
    final sanitized = sanitizeFetchRequests(requests, now: now);
    if (sanitized.isEmpty) return base;

    var promptFridge = base.promptFridgeItems;
    final mealPlans = List<IndexedMealPlan>.from(base.mealPlans);
    final tasks = List<IndexedFamilyTask>.from(base.tasks);
    final extraSections = List<ExtraContextSection>.from(base.extraSections);

    final mealIndexById = <UuidValue, IndexedMealPlan>{
      for (final m in mealPlans)
        if (m.entry.id != null) m.entry.id!: m,
    };
    final taskIndexById = <UuidValue, IndexedFamilyTask>{
      for (final t in tasks)
        if (t.task.id != null) t.task.id!: t,
    };

    for (final request in sanitized) {
      switch (request.kind) {
        case ContextFetchKind.fullFridge:
          promptFridge = base.allFridgeItems;

        case ContextFetchKind.mealPlanRange:
          final from = parseIsoDate(request.fromDate)!;
          final to = parseIsoDate(request.toDate)!;
          final startUtc = VietnamDateHelper.startOfDayOf(from);
          final endExclusiveUtc = VietnamDateHelper.startOfDayOf(
            to.add(const Duration(days: 1)),
          );
          final entries = await MealPlanEntry.db.find(
            session,
            where: (t) =>
                t.familyGroupId.equals(familyGroupId) &
                (t.scheduledAt >= startUtc) &
                (t.scheduledAt < endExclusiveUtc),
            orderByList: (t) => [t.scheduledAt.asc(), t.createdAt.asc()],
          );
          final rangeIndexed = <IndexedMealPlan>[];
          for (final entry in entries) {
            final id = entry.id;
            if (id != null && mealIndexById.containsKey(id)) {
              rangeIndexed.add(mealIndexById[id]!);
              continue;
            }
            final indexed = IndexedMealPlan(
              ref: 'M${mealPlans.length + 1}',
              entry: entry,
            );
            mealPlans.add(indexed);
            if (id != null) mealIndexById[id] = indexed;
            rangeIndexed.add(indexed);
          }
          extraSections.add(
            MealPlanRangeSection(
              fromDate: request.fromDate!,
              toDate: request.toDate!,
              plans: rangeIndexed,
            ),
          );

        case ContextFetchKind.allTasks:
          final includeCompleted = request.includeCompleted ?? false;
          final found = await FamilyTask.db.find(
            session,
            where: (t) {
              var expr = t.familyGroupId.equals(familyGroupId);
              if (!includeCompleted) {
                expr =
                    expr &
                    (t.description.equals(null) |
                        (~t.description.ilike('%[done]%')));
              }
              if (appUserId != null) {
                expr =
                    expr &
                    ((t.description.equals(null) |
                            (~t.description.ilike('%[personal]%'))) |
                        t.createById.equals(appUserId));
              }
              return expr;
            },
            orderByList: (t) => [t.createdAt.desc(), t.dueDate.desc()],
            limit: maxAllTasksLimit,
          );
          final fetchedIndexed = <IndexedFamilyTask>[];
          for (final task in found) {
            final id = task.id;
            if (id != null && taskIndexById.containsKey(id)) {
              fetchedIndexed.add(taskIndexById[id]!);
              continue;
            }
            final indexed = _indexTask('T${tasks.length + 1}', task);
            tasks.add(indexed);
            if (id != null) taskIndexById[id] = indexed;
            fetchedIndexed.add(indexed);
          }
          extraSections.add(
            TaskListSection(
              includeCompleted: includeCompleted,
              tasks: fetchedIndexed,
            ),
          );

        case ContextFetchKind.monthlyStats:
          final year = request.year!;
          final month = request.month!;
          final stats = await _loadTopStats(
            session,
            familyGroupId,
            year: year,
            month: month,
          );
          extraSections.add(
            MonthlyStatsSection(year: year, month: month, stats: stats),
          );
      }
    }

    return base.copyWith(
      promptFridgeItems: promptFridge,
      mealPlans: mealPlans,
      tasks: tasks,
      extraSections: extraSections,
    );
  }

  Future<List<FridgeFoodMonthlyStat>> _loadTopStats(
    Session session,
    UuidValue familyGroupId, {
    required int year,
    required int month,
  }) async {
    final all = await _fridgeStats.getMonthlyStats(
      session,
      familyGroupId,
      year: year,
      month: month,
    );
    final sorted = List<FridgeFoodMonthlyStat>.from(all)
      ..sort((a, b) {
        final magA = a.totalAdded + a.totalConsumed;
        final magB = b.totalAdded + b.totalConsumed;
        final cmp = magB.compareTo(magA);
        if (cmp != 0) return cmp;
        return a.foodItem.name.compareTo(b.foodItem.name);
      });
    return sorted.take(defaultMonthlyStatsLimit).toList();
  }

  static IndexedFamilyTask _indexTask(String ref, FamilyTask task) =>
      IndexedFamilyTask(
        ref: ref,
        task: task,
        cleanDescription: cleanTaskDescription(task.description),
        isCompleted: isTaskCompleted(task.description),
      );
}
