import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';
import '../application/meal_plan_controller.dart';
import '../domain/meal_dish.dart';
import '../domain/meal_type.dart';
import 'widgets/meal_plan_add_form.dart';
import 'widgets/meal_plan_calendar.dart';
import 'widgets/meal_plan_section.dart';

class MealPlanScreen extends StatefulWidget {
  final MealPlanController controller;

  const MealPlanScreen({super.key, required this.controller});

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.refreshAvailableDishes();
  }

  List<MealDish> _getDishesForMealType(MealType type) {
    final plannedDishIds = widget.controller.selectedDayPlan
        .where((m) => m.mealType == type)
        .map((m) => m.dishId)
        .toList();

    final result = <MealDish>[];
    for (final id in plannedDishIds) {
      final dish = widget.controller.availableDishes
          .cast<MealDish?>()
          .firstWhere(
            (d) => d?.id == id,
            orElse: () => null,
          );
      if (dish != null) {
        result.add(dish);
      } else {
        final shortId = id.length > 6 ? id.substring(0, 6) : id;
        result.add(
          MealDish(
            id: id,
            name: 'Món đã chọn (#$shortId)',
            suggestedMealType: type,
            preparationMinutes: 20,
          ),
        );
      }
    }
    return result;
  }

  Future<void> _openAddModal(MealType mealType) async {
    await widget.controller.refreshAvailableDishes();
    if (!mounted) return;

    final plannedDishIds = widget.controller.selectedDayPlan
        .where((m) => m.mealType == mealType)
        .map((m) => m.dishId)
        .toSet();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MealPlanAddForm(
        mealType: mealType,
        availableDishes: widget.controller.availableDishes,
        plannedDishIds: plannedDishIds,
        onDishSelected: (dish) async {
          Navigator.pop(ctx);
          final success = await widget.controller.addDish(mealType, dish.id);
          if (!success && mounted) {
            final msg =
                widget.controller.actionErrorMessage ??
                'Món này đã có trong bữa ăn.';
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg)),
            );
          }
        },
        onClose: () => Navigator.pop(ctx),
      ),
    );
  }

  Future<void> _confirmRemove(MealType mealType, MealDish dish) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa món khỏi kế hoạch'),
        content: Text(
          'Bạn có chắc chắn muốn xóa "${dish.name}" khỏi ${mealType.title}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await widget.controller.removeDish(mealType, dish.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final date = widget.controller.selectedDate;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Kế hoạch ăn uống'),
          ),
          body: widget.controller.isLoading
              ? const Center(child: CircularProgressIndicator())
              : widget.controller.errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 56,
                          color: AppColors.danger,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.controller.errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: widget.controller.retry,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Thử lại'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(140, 44),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      // Calendar strip
                      MealPlanCalendar(
                        selectedDate: date,
                        datesWithPlans: widget.controller.datesWithPlans,
                        onDateSelected: widget.controller.selectDate,
                      ),
                      const SizedBox(height: 20),

                      // Section list
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MealPlanSection(
                              mealType: MealType.breakfast,
                              dishes: _getDishesForMealType(MealType.breakfast),
                              onAddPressed: () =>
                                  _openAddModal(MealType.breakfast),
                              onRemoveDish: (dish) => _confirmRemove(
                                MealType.breakfast,
                                dish,
                              ),
                            ),
                            MealPlanSection(
                              mealType: MealType.lunch,
                              dishes: _getDishesForMealType(MealType.lunch),
                              onAddPressed: () => _openAddModal(MealType.lunch),
                              onRemoveDish: (dish) => _confirmRemove(
                                MealType.lunch,
                                dish,
                              ),
                            ),
                            MealPlanSection(
                              mealType: MealType.dinner,
                              dishes: _getDishesForMealType(MealType.dinner),
                              onAddPressed: () =>
                                  _openAddModal(MealType.dinner),
                              onRemoveDish: (dish) => _confirmRemove(
                                MealType.dinner,
                                dish,
                              ),
                            ),
                            const SizedBox(height: 64),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
