import 'package:flutter/foundation.dart';
import '../data/meal_plan_repository.dart';
import '../domain/meal_dish.dart';
import '../domain/meal_type.dart';
import '../domain/planned_meal.dart';

class MealPlanController extends ChangeNotifier {
  MealPlanController({
    required this.repository,
    DateTime? initialDate,
  }) : _selectedDate = _normalizeDate(initialDate ?? DateTime.now());

  final MealPlanRepository repository;

  static DateTime _normalizeDate(DateTime d) =>
      DateTime(d.year, d.month, d.day);

  DateTime _selectedDate;
  DateTime get selectedDate => _selectedDate;

  List<MealDish> _availableDishes = const [];
  List<MealDish> get availableDishes => _availableDishes;

  List<PlannedMeal> _selectedDayPlan = const [];
  List<PlannedMeal> get selectedDayPlan => _selectedDayPlan;

  final Set<DateTime> _datesWithPlans = <DateTime>{};
  Set<DateTime> get datesWithPlans => Set.unmodifiable(_datesWithPlans);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _actionErrorMessage;
  String? get actionErrorMessage => _actionErrorMessage;

  int _dateSelectionVersion = 0;

  Future<void> refreshAvailableDishes() async {
    try {
      final dishes = await repository.getAvailableDishes();
      _availableDishes = dishes;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final dishes = await repository.getAvailableDishes();
      _availableDishes = dishes;

      // Scan days in a 2-week window around selected date to populate dots
      final scanTasks = <Future<List<PlannedMeal>>>[];
      final scanDates = <DateTime>[];
      for (int offset = -7; offset <= 7; offset++) {
        final d = _selectedDate.add(Duration(days: offset));
        final normalized = _normalizeDate(d);
        scanDates.add(normalized);
        scanTasks.add(repository.getPlanForDate(normalized));
      }

      final scannedResults = await Future.wait(scanTasks);
      _datesWithPlans.clear();
      for (int i = 0; i < scanDates.length; i++) {
        if (scannedResults[i].isNotEmpty) {
          _datesWithPlans.add(scanDates[i]);
        }
      }

      final currentDayPlan = await repository.getPlanForDate(_selectedDate);
      _selectedDayPlan = currentDayPlan;
      if (currentDayPlan.isNotEmpty) {
        _datesWithPlans.add(_selectedDate);
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage =
          'Không thể tải dữ liệu kế hoạch bữa ăn. Vui lòng thử lại.';
      notifyListeners();
    }
  }

  Future<void> selectDate(DateTime date) async {
    final normalized = _normalizeDate(date);
    if (_selectedDate == normalized && _errorMessage == null) {
      return;
    }

    _selectedDate = normalized;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final version = ++_dateSelectionVersion;

    try {
      final plan = await repository.getPlanForDate(normalized);
      // Discard stale async responses if user changed date again
      if (version != _dateSelectionVersion) {
        return;
      }
      _selectedDayPlan = plan;
      if (plan.isNotEmpty) {
        _datesWithPlans.add(normalized);
      } else {
        _datesWithPlans.remove(normalized);
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      if (version != _dateSelectionVersion) {
        return;
      }
      _isLoading = false;
      _errorMessage = 'Không thể tải kế hoạch cho ngày đã chọn.';
      notifyListeners();
    }
  }

  Future<void> retry() async {
    await selectDate(_selectedDate);
  }

  Future<bool> addDish(MealType mealType, String dishId) async {
    _actionErrorMessage = null;
    try {
      final success = await repository.addDish(
        date: _selectedDate,
        mealType: mealType,
        dishId: dishId,
      );

      if (success) {
        final updatedPlan = await repository.getPlanForDate(_selectedDate);
        _selectedDayPlan = updatedPlan;
        if (updatedPlan.isNotEmpty) {
          _datesWithPlans.add(_selectedDate);
        }
        notifyListeners();
        return true;
      }
      _actionErrorMessage = 'Món này đã có trong bữa ăn.';
      notifyListeners();
      return false;
    } catch (e) {
      _actionErrorMessage =
          'Không thể thêm món vào kế hoạch. Vui lòng thử lại.';
      notifyListeners();
      return false;
    }
  }

  Future<void> removeDish(MealType mealType, String dishId) async {
    _actionErrorMessage = null;
    try {
      await repository.removeDish(
        date: _selectedDate,
        mealType: mealType,
        dishId: dishId,
      );

      final updatedPlan = await repository.getPlanForDate(_selectedDate);
      _selectedDayPlan = updatedPlan;
      if (updatedPlan.isEmpty) {
        _datesWithPlans.remove(_selectedDate);
      }
      notifyListeners();
    } catch (e) {
      _actionErrorMessage =
          'Không thể xóa món khỏi kế hoạch. Vui lòng thử lại.';
      notifyListeners();
    }
  }
}
