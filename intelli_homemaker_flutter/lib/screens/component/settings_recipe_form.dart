import 'package:flutter/material.dart';
import '../../shared/theme/app_colors.dart';

class RecipeFormBottomSheet extends StatefulWidget {
  final VoidCallback onClose;
  final Function(String name, String mealType, String instructions) onSave;

  const RecipeFormBottomSheet({
    super.key,
    required this.onClose,
    required this.onSave,
  });

  @override
  State<RecipeFormBottomSheet> createState() => _RecipeFormBottomSheetState();
}

class _RecipeFormBottomSheetState extends State<RecipeFormBottomSheet> {
  final _nameController = TextEditingController();
  final _instructionsController = TextEditingController();
  String _mealType = 'Dinner';

  @override
  void dispose() {
    _nameController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Add Recipe',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.close, size: 20),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            const Text(
              'Name',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'e.g. Lemon risotto'),
            ),
            const SizedBox(height: 16),

            const Text(
              'Image',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                /* FE xử lý Image picker */
              },
              child: Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.5),
                    width: 1.5,
                    style: BorderStyle.solid,
                  ),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      color: AppColors.primary,
                      size: 28,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Upload image',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'Meal type',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _mealType,
              items: [
                'Breakfast',
                'Lunch',
                'Dinner',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _mealType = val);
              },
            ),
            const SizedBox(height: 16),

            const Text(
              'Instructions',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _instructionsController,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'One step per line'),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () {
                if (_nameController.text.trim().isEmpty) return;
                widget.onSave(
                  _nameController.text.trim(),
                  _mealType,
                  _instructionsController.text.trim(),
                );
              },
              child: const Text('Save recipe'),
            ),
          ],
        ),
      ),
    );
  }
}
