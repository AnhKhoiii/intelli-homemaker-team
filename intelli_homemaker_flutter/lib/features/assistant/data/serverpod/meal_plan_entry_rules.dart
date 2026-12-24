import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../../meal_plan/domain/meal_type.dart';

/// Luật tìm bữa và ghép món của lịch ăn. Toàn hàm thuần, chỉ tính từ tham số.
///
/// Mỗi (ngày, bữa) là một `MealPlanEntry` với `description` là tên bữa và giờ
/// là 12:00, giữ đúng quy ước của màn Lịch ăn.

/// Bản ghi đầu tiên cùng [day] (theo giờ máy) và cùng [mealType], hoặc `null`.
protocol.MealPlanEntry? findMealSlot(
  Iterable<protocol.MealPlanEntry> entries,
  DateTime day,
  MealType mealType,
) {
  final target = DateTime(day.year, day.month, day.day);
  for (final entry in entries) {
    final scheduledAt = entry.scheduledAt;
    if (scheduledAt == null) continue;
    final local = scheduledAt.toLocal();
    if (DateTime(local.year, local.month, local.day) == target &&
        MealType.fromDescription(entry.description) == mealType) {
      return entry;
    }
  }
  return null;
}

/// Bữa đã có món này chưa. Món có công thức so theo mã, món tự do so theo tên
/// và bỏ qua hoa thường.
bool isDishPlanned(
  List<protocol.MealRecipe> meals, {
  required String? recipeId,
  required String recipeName,
}) {
  if (recipeId != null) return meals.any((m) => m.id?.uuid == recipeId);
  final name = recipeName.trim().toLowerCase();
  return meals.any((m) => m.id == null && m.name.trim().toLowerCase() == name);
}

/// Món để ghép vào bữa: công thức, hoặc món tự do khi [recipeId] là `null`.
protocol.MealRecipe plannedDish({
  required String? recipeId,
  required String name,
}) => protocol.MealRecipe(
  id: recipeId == null ? null : protocol.UuidValue.fromString(recipeId),
  name: name,
  ingredients: const [],
  step: const [],
);

/// Giờ của bữa: 12:00 giờ máy của ngày [date].
DateTime mealSlotTime(DateTime date) =>
    DateTime(date.year, date.month, date.day, 12);
