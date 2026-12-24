import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';

class MealPlanCalendar extends StatefulWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final Set<DateTime> datesWithPlans;

  const MealPlanCalendar({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    this.datesWithPlans = const {},
  });

  @override
  State<MealPlanCalendar> createState() => _MealPlanCalendarState();
}

class _MealPlanCalendarState extends State<MealPlanCalendar> {
  late List<DateTime> _days;

  @override
  void initState() {
    super.initState();
    _generateDays(widget.selectedDate);
  }

  @override
  void didUpdateWidget(covariant MealPlanCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isSameDay(oldWidget.selectedDate, widget.selectedDate)) {
      final contains = _days.any((d) => _isSameDay(d, widget.selectedDate));
      if (!contains) {
        setState(() {
          _generateDays(widget.selectedDate);
        });
      }
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void _generateDays(DateTime baseDate) {
    // Generate 14 days centered around baseDate (2 days before, 11 days after)
    _days = List.generate(
      14,
      (index) => baseDate.add(Duration(days: index - 2)),
    );
  }

  Future<void> _pickDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: widget.selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null && !_isSameDay(pickedDate, widget.selectedDate)) {
      setState(() => _generateDays(pickedDate));
      widget.onDateSelected(pickedDate);
    }
  }

  String _getShortWeekday(int weekday) {
    const days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return days[weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Pick Date button
        Padding(
          padding: const EdgeInsets.only(right: 16.0, bottom: 8.0),
          child: InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.all(4.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Chọn ngày',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Horizontal days strip
        SizedBox(
          height: 92,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _days.length,
            itemBuilder: (context, index) {
              final date = _days[index];
              final isSelected = _isSameDay(date, widget.selectedDate);
              final hasPlan = widget.datesWithPlans.any(
                (d) => _isSameDay(d, date),
              );

              return Semantics(
                button: true,
                selected: isSelected,
                label: '${_getShortWeekday(date.weekday)} ${date.day}',
                child: InkWell(
                  onTap: () => widget.onDateSelected(date),
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 64,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: isSelected
                          ? null
                          : Border.all(color: AppColors.outline),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withAlpha(80),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _getShortWeekday(date.weekday),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white.withAlpha(200)
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: hasPlan
                                ? (isSelected
                                      ? Colors.white
                                      : AppColors.primary)
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
