import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';

class FoodFilterBar extends StatelessWidget {
  const FoodFilterBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.onAddFoodPressed,
  });

  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onCategorySelected;
  final VoidCallback onAddFoodPressed;

  @override
  Widget build(BuildContext context) {
    final allCategories = ['Tất cả', ...categories];

    return SizedBox(
      height: 52,
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: allCategories.map((category) {
                  final isAll = category == 'Tất cả';
                  final isActive = isAll
                      ? selectedCategory == null || selectedCategory == 'Tất cả'
                      : selectedCategory == category;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Semantics(
                      selected: isActive,
                      button: true,
                      label: category,
                      child: Material(
                        color: isActive ? AppColors.primary : AppColors.surface,
                        shape: StadiumBorder(
                          side: isActive
                              ? BorderSide.none
                              : const BorderSide(color: AppColors.outline),
                        ),
                        child: InkWell(
                          onTap: () => onCategorySelected(
                            isAll ? null : category,
                          ),
                          customBorder: const StadiumBorder(),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 44),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            child: Text(
                              category,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isActive
                                    ? AppColors.onPrimary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: onAddFoodPressed,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(64, 44),
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'Thêm',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
