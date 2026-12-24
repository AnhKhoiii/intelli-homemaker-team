import 'package:intelli_homemaker_flutter/features/recipes/domain/recipe.dart';

/// Ba công thức mẫu dùng chung cho test công thức.
final List<Recipe> seedRecipes = [
  Recipe(
    id: 'recipe_1',
    name: 'Lemon Risotto',
    mealType: 'Bữa tối',
    prepTimeMinutes: 25,
    lastUsed: '3 ngày trước',
    authorName: 'Minh Châu',
    ingredients: [
      'Gạo arborio',
      'Chanh vàng',
      'Phô mai parmesan',
      'Nước dùng rau củ',
    ],
    instructions: [
      'Đảo đều gạo với một chút dầu ô liu trên lửa vừa',
      'Thêm nước dùng ấm từng muỗng và khuấy đều tay',
      'Tắt bếp, trộn đều nước cốt chanh tươi và phô mai parmesan bào mịn',
    ],
  ),
  Recipe(
    id: 'recipe_2',
    name: 'Berry Yogurt Bowl',
    mealType: 'Bữa sáng',
    prepTimeMinutes: 5,
    lastUsed: 'Hôm qua',
    authorName: 'Lan Chi',
    ingredients: [
      'Sữa chua Hy Lạp',
      'Việt quất & dâu tây',
      'Mật ong nguyên chất',
      'Ngũ cốc granola',
    ],
    instructions: [
      'Múc sữa chua Hy Lạp mát lạnh ra bát tô',
      'Xếp việt quất và dâu tây tươi cắt lát lên bề mặt',
      'Rưới mật ong và rắc một lớp granola giòn rụm',
    ],
  ),
  Recipe(
    id: 'recipe_3',
    name: 'Bánh mì nướng bơ trứng',
    mealType: 'Bữa sáng',
    prepTimeMinutes: 10,
    lastUsed: '5 ngày trước',
    authorName: 'Hoàng Nam',
    ingredients: [
      'Bánh mì sandwich',
      'Quả bơ chín',
      'Trứng gà',
      'Muối hồng & tiêu đen',
    ],
    instructions: [
      'Nướng hai lát bánh mì vàng thơm hai mặt',
      'Nghiền nhuyễn bơ với chút muối tiêu rồi phết đều lên bánh',
      'Đặt trứng ốp la lòng đào lên trên và thưởng thức',
    ],
  ),
];
