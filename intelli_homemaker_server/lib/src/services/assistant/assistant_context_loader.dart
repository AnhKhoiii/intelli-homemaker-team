import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/vietnam_date_helper.dart';
import 'package:intelli_homemaker_server/src/services/assistant/assistant_settings_service.dart';
import 'package:intelli_homemaker_server/src/services/assistant/meal_suggestion_service.dart';
import 'package:intelli_homemaker_server/src/services/fridge_item_service.dart';
import 'package:intelli_homemaker_server/src/services/fridge_stats_service.dart';
import 'package:serverpod/serverpod.dart';

/// Loại dữ liệu bổ sung AI có thể yêu cầu đọc thêm ở lượt 1.
enum ContextFetchKind { fullFridge, mealPlanRange, allTasks, monthlyStats }

/// Một yêu cầu đọc thêm ngữ cảnh đã được chuẩn hóa từ JSON của AI.
class ContextFetchRequest {
  const ContextFetchRequest({
    required this.kind,
    this.fromDate,
    this.toDate,
    this.includeCompleted,
    this.year,
    this.month,
  });

  final ContextFetchKind kind;
  final String? fromDate;
  final String? toDate;
  final bool? includeCompleted;
  final int? year;
  final int? month;
}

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
  final List<String> extraSections;

  AssistantContextBundle copyWith({
    List<FridgeItem>? allFridgeItems,
    List<FridgeItem>? promptFridgeItems,
    List<IndexedMealPlan>? mealPlans,
    List<IndexedFamilyTask>? tasks,
    List<FridgeFoodMonthlyStat>? monthlyStats,
    int? statsYear,
    int? statsMonth,
    bool? allowUnsavedMealPlan,
    List<String>? extraSections,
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
  static const int maxFetchRequests = 2;
  static const int maxMealPlanRangeDays = 60;
  static const int maxAllTasksLimit = 100;
  static const int maxMonthlyStatsMonthsBack = 24;
  static const int maxDescriptionLength = 150;

  static final RegExp _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
  static final RegExp _controlTagPattern = RegExp(
    r'\[(personal|done)\]',
    caseSensitive: false,
  );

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
    final sanitized = _sanitizeRequests(requests, now: now);
    if (sanitized.isEmpty) return base;

    var promptFridge = base.promptFridgeItems;
    final mealPlans = List<IndexedMealPlan>.from(base.mealPlans);
    final tasks = List<IndexedFamilyTask>.from(base.tasks);
    final extraSections = List<String>.from(base.extraSections);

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
            'Lịch bữa ăn từ ${request.fromDate} đến ${request.toDate}:\n'
            '${formatMealPlans(rangeIndexed, emptyText: '(Không có lịch bữa ăn nào trong khoảng này)')}',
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
          final label = includeCompleted ? ' (gồm cả đã xong)' : ' (đang mở)';
          extraSections.add(
            'Danh sách công việc$label:\n'
            '${formatTasks(fetchedIndexed, emptyText: '(Không có công việc nào)')}',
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
          final monthLabel = month.toString().padLeft(2, '0');
          extraSections.add(
            'Thống kê tủ lạnh tháng $monthLabel/$year:\n'
            '${formatMonthlyStats(stats)}',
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

  /// Giải mã và làm sạch danh sách yêu cầu `fetchContext` từ JSON của AI.
  static List<ContextFetchRequest> parseFetchRequests(
    Object? raw, {
    required DateTime now,
  }) {
    if (raw is! List) return const [];
    final candidates = <ContextFetchRequest>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final kind = switch (entry['kind']) {
        'fullFridge' => ContextFetchKind.fullFridge,
        'mealPlanRange' => ContextFetchKind.mealPlanRange,
        'allTasks' => ContextFetchKind.allTasks,
        'monthlyStats' => ContextFetchKind.monthlyStats,
        _ => null,
      };
      if (kind == null) continue;
      final sanitized = _sanitizeRequest(
        ContextFetchRequest(
          kind: kind,
          fromDate: entry['fromDate'] is String
              ? entry['fromDate'] as String
              : null,
          toDate: entry['toDate'] is String ? entry['toDate'] as String : null,
          includeCompleted: entry['includeCompleted'] is bool
              ? entry['includeCompleted'] as bool
              : null,
          year: entry['year'] is int ? entry['year'] as int : null,
          month: entry['month'] is int ? entry['month'] as int : null,
        ),
        now: now,
      );
      if (sanitized == null) continue;
      candidates.add(sanitized);
      if (candidates.length == maxFetchRequests) break;
    }
    return candidates;
  }

  static List<ContextFetchRequest> _sanitizeRequests(
    List<ContextFetchRequest> raw, {
    required DateTime now,
  }) {
    final result = <ContextFetchRequest>[];
    for (final req in raw) {
      final clean = _sanitizeRequest(req, now: now);
      if (clean == null) continue;
      result.add(clean);
      if (result.length == maxFetchRequests) break;
    }
    return result;
  }

  static ContextFetchRequest? _sanitizeRequest(
    ContextFetchRequest req, {
    required DateTime now,
  }) {
    switch (req.kind) {
      case ContextFetchKind.fullFridge:
        return const ContextFetchRequest(kind: ContextFetchKind.fullFridge);

      case ContextFetchKind.mealPlanRange:
        final from = parseIsoDate(req.fromDate);
        if (from == null) return null;
        final DateTime to;
        if (req.toDate == null) {
          to = from;
        } else {
          final parsedTo = parseIsoDate(req.toDate);
          if (parsedTo == null || parsedTo.isBefore(from)) return null;
          to = parsedTo.difference(from).inDays > maxMealPlanRangeDays
              ? from.add(const Duration(days: maxMealPlanRangeDays))
              : parsedTo;
        }
        return ContextFetchRequest(
          kind: ContextFetchKind.mealPlanRange,
          fromDate: isoDay(from),
          toDate: isoDay(to),
        );

      case ContextFetchKind.allTasks:
        return ContextFetchRequest(
          kind: ContextFetchKind.allTasks,
          includeCompleted: req.includeCompleted ?? false,
        );

      case ContextFetchKind.monthlyStats:
        final year = req.year;
        final month = req.month;
        if (year == null || month == null || month < 1 || month > 12) {
          return null;
        }
        final vnNow = VietnamDateHelper.date(now);
        final diffMonths =
            (vnNow.year * 12 + vnNow.month) - (year * 12 + month);
        if (diffMonths < 0 || diffMonths > maxMonthlyStatsMonthsBack) {
          return null;
        }
        return ContextFetchRequest(
          kind: ContextFetchKind.monthlyStats,
          year: year,
          month: month,
        );
    }
  }

  /// Kiểm tra nhãn `[DONE]` trong mô tả công việc.
  static bool isTaskCompleted(String? description) =>
      (description ?? '').toUpperCase().contains('[DONE]');

  /// Gỡ `[PERSONAL]`, `[DONE]` và làm phẳng khoảng trắng/ký tự đầu dòng.
  static String cleanTaskDescription(String? description) {
    if (description == null || description.trim().isEmpty) return '';
    return _flattenText(
      description.replaceAll(_controlTagPattern, ''),
      maxLength: maxDescriptionLength,
    );
  }

  /// Định dạng danh sách lịch bữa ăn (`M1..Mn`) không chứa dữ liệu cá nhân/UUID.
  static String formatMealPlans(
    List<IndexedMealPlan> plans, {
    String emptyText = '(Chưa có lịch bữa ăn nào trong 7 ngày tới)',
  }) {
    if (plans.isEmpty) return emptyText;
    final lines = <String>[];
    for (final item in plans) {
      final entry = item.entry;
      final datePart = entry.scheduledAt == null
          ? 'chưa rõ ngày'
          : () {
              final d = VietnamDateHelper.date(entry.scheduledAt!);
              return '${isoDay(d)} (${formatDate(d)})';
            }();
      final mealLabel = _mealSlotLabel(entry.description);
      final dishNames = [
        for (final m in entry.meals ?? const <MealRecipe>[])
          if (MealSuggestionService.flattenName(m.name).isNotEmpty)
            MealSuggestionService.flattenName(m.name),
      ];
      final dishesText = dishNames.isEmpty
          ? '(chưa ghi món)'
          : dishNames.join(', ');
      lines.add('${item.ref}. $datePart - $mealLabel: $dishesText');
    }
    return lines.join('\n');
  }

  /// Định dạng danh sách công việc (`T1..Tn`) không chứa tên người/UUID.
  static String formatTasks(
    List<IndexedFamilyTask> tasks, {
    String emptyText = '(Không có công việc nào đang mở)',
  }) {
    if (tasks.isEmpty) return emptyText;
    final lines = <String>[];
    for (final item in tasks) {
      final task = item.task;
      final status = item.isCompleted ? 'đã xong' : 'đang mở';
      final title = MealSuggestionService.flattenName(task.name ?? '');
      final safeTitle = title.isEmpty ? 'Công việc' : title;
      final parts = <String>['${item.ref}. [$status] $safeTitle'];
      if (task.dueDate != null) {
        final due = VietnamDateHelper.date(task.dueDate!);
        parts.add('(hạn ${isoDay(due)})');
      }
      if (item.cleanDescription.isNotEmpty) {
        parts.add('— ${item.cleanDescription}');
      }
      if (task.items.isNotEmpty) {
        final itemNames = [
          for (final fi in task.items)
            if (fi.foodItem != null &&
                MealSuggestionService.flattenName(
                  fi.foodItem!.name,
                ).isNotEmpty)
              _formatTaskFoodItem(fi),
        ];
        if (itemNames.isNotEmpty) {
          parts.add('[đồ: ${itemNames.join(', ')}]');
        }
      }
      lines.add(parts.join(' '));
    }
    return lines.join('\n');
  }

  static String _formatTaskFoodItem(FoodItemInstance fi) {
    final name = MealSuggestionService.flattenName(fi.foodItem!.name);
    if (fi.quantity <= 0) return name;
    final qty = formatQuantity(fi.quantity);
    final unit = fi.measuringUnit?.name;
    if (unit == null || unit.trim().isEmpty) return '$name ($qty)';
    return '$name ($qty ${MealSuggestionService.flattenName(unit)})';
  }

  /// Định dạng thống kê tủ lạnh theo tháng không chứa UUID.
  static String formatMonthlyStats(List<FridgeFoodMonthlyStat> stats) {
    if (stats.isEmpty) return '(Chưa có biến động tủ lạnh trong tháng này)';
    return [
      for (final s in stats)
        '• ${MealSuggestionService.flattenName(s.foodItem.name)} '
            '(${MealSuggestionService.flattenName(s.unitName)}): '
            'đầu kỳ ${formatQuantity(s.openingQuantity)}, '
            'thêm ${formatQuantity(s.totalAdded)}, '
            'dùng ${formatQuantity(s.totalConsumed)}, '
            'cuối kỳ ${formatQuantity(s.closingQuantity)}',
    ].join('\n');
  }

  static String _mealSlotLabel(String? description) {
    final raw = description?.trim() ?? '';
    if (raw.isEmpty) return 'bữa ăn';
    final lower = raw.toLowerCase();
    if (lower == 'breakfast') return 'bữa sáng';
    if (lower == 'lunch') return 'bữa trưa';
    if (lower == 'dinner') return 'bữa tối';
    if (lower == 'snack') return 'bữa phụ';
    return _flattenText(raw, maxLength: 60);
  }

  static String _flattenText(String text, {required int maxLength}) {
    final flat = text.replaceAll(RegExp(r'[\s•]+'), ' ').trim();
    if (flat.runes.length <= maxLength) return flat;
    return '${String.fromCharCodes(flat.runes.take(maxLength - 1)).trimRight()}…';
  }

  /// Parse ngày `yyyy-MM-dd` hợp lệ thành nửa đêm UTC đại diện ngày lịch.
  static DateTime? parseIsoDate(String? raw) {
    if (raw == null) return null;
    final match = _isoDate.firstMatch(raw.trim());
    if (match == null) return null;
    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  /// `yyyy-MM-dd` của một ngày lịch.
  static String isoDay(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// `dd/MM/yyyy` của một ngày lịch.
  static String formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';

  /// Định dạng số lượng gọn kiểu Việt Nam (dấu phẩy).
  static String formatQuantity(double quantity) {
    var text = quantity.toStringAsFixed(2);
    text = text.replaceFirst(RegExp(r'\.?0+$'), '');
    return text.replaceAll('.', ',');
  }
}
