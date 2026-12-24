import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_colors.dart';
import '../../../../fridge/domain/food_catalog_item.dart';

/// Hộp chọn một thực phẩm từ danh mục, có ô tìm kiếm.
Future<FoodCatalogItem?> showCatalogFoodPicker(
  BuildContext context,
  List<FoodCatalogItem> foods,
) {
  var searchQuery = '';
  return showModalBottomSheet<FoodCatalogItem>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) => StatefulBuilder(
      builder: (sheetCtx, setSheetState) {
        final q = searchQuery.trim().toLowerCase();
        final matches = foods.where((f) {
          return q.isEmpty ||
              f.name.toLowerCase().contains(q) ||
              f.categoryName.toLowerCase().contains(q);
        }).toList();
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Chọn nguyên liệu từ danh mục',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetCtx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  autofocus: true,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Tìm thực phẩm (vd: Trứng, Cà chua)...',
                  ),
                  onChanged: (val) => setSheetState(() => searchQuery = val),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(sheetCtx).size.height * 0.45,
                  ),
                  child: matches.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: Text(
                              'Không tìm thấy thực phẩm phù hợp.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: matches.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 6),
                          itemBuilder: (_, index) {
                            final food = matches[index];
                            return ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(
                                  color: AppColors.outline,
                                ),
                              ),
                              title: Text(
                                food.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${food.categoryName}${food.unitName != null ? ' · ${food.unitName}' : ''}',
                              ),
                              trailing: const Icon(
                                Icons.add_circle_outline,
                                color: AppColors.primary,
                              ),
                              onTap: () => Navigator.pop(sheetCtx, food),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
