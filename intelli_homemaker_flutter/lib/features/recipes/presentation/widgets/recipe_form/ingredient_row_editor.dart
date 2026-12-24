import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../shared/theme/app_colors.dart';
import 'ingredient_row_controller.dart';

/// Một dòng nguyên liệu: thực phẩm, số lượng và đơn vị.
class IngredientRowEditor extends StatelessWidget {
  const IngredientRowEditor({
    super.key,
    required this.row,
    required this.availableUnits,
    required this.canPickCatalog,
    required this.onPickFood,
    required this.onRemove,
    required this.onUnitChanged,
  });

  final IngredientRowController row;
  final List<String> availableUnits;
  final bool canPickCatalog;
  final VoidCallback onPickFood;
  final VoidCallback onRemove;
  final ValueChanged<String?> onUnitChanged;

  @override
  Widget build(BuildContext context) {
    final currentUnit = row.unitName?.trim() ?? '';
    final unitOptions = <String>[
      '',
      ...{
        ...availableUnits,
        if (currentUnit.isNotEmpty) currentUnit,
      },
    ];
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: canPickCatalog
                    ? InkWell(
                        onTap: () => onPickFood(),
                        borderRadius: BorderRadius.circular(10),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Thực phẩm',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            suffixIcon: Icon(Icons.search, size: 18),
                          ),
                          child: Text(
                            row.nameController.text.trim().isEmpty
                                ? 'Chọn thực phẩm'
                                : row.nameController.text.trim(),
                            style: TextStyle(
                              fontSize: 14,
                              color: row.nameController.text.trim().isEmpty
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      )
                    : TextFormField(
                        controller: row.nameController,
                        decoration: const InputDecoration(
                          labelText: 'Thực phẩm',
                          hintText: 'Ví dụ: Trứng gà',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: 'Xóa nguyên liệu',
                onPressed: onRemove,
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.danger,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 110,
                child: TextFormField(
                  controller: row.quantityController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Số lượng',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: currentUnit,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Đơn vị',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                  ),
                  items: unitOptions
                      .map(
                        (u) => DropdownMenuItem<String>(
                          value: u,
                          child: Text(
                            u.isEmpty ? 'Không chọn' : u,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: onUnitChanged,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
