import 'package:flutter/material.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    show UuidValue;

import '../application/admin_categories_controller.dart';
import '../application/admin_foods_controller.dart';
import '../application/admin_image_service.dart';
import '../domain/admin_item.dart';
import '../domain/admin_section.dart';
import 'admin_feedback.dart';
import 'admin_form_dialog.dart';
import 'admin_listing_view.dart';
import 'admin_section_info.dart';

/// Đơn vị gợi ý khi server chưa trả về đơn vị đo nào.
const _fallbackUnitNames = [
  'kg',
  'g',
  'quả',
  'hộp',
  'bó',
  'chai',
  'lít',
  'phần',
];

class FoodsPage extends StatelessWidget {
  const FoodsPage({
    super.key,
    required this.controller,
    required this.categories,
    required this.images,
  });

  final AdminFoodsController controller;

  /// Chỉ để lấy danh sách danh mục cho ô chọn.
  final AdminCategoriesController categories;
  final AdminImageService images;

  Future<void> _save(BuildContext context, {AdminItem? item}) async {
    final categoryOptions = <({String key, String label})>[
      (key: '', label: 'Chưa phân loại'),
      for (final c in categories.items)
        if (c.id != null) (key: c.id!.uuid, label: c.name),
    ];
    final knownCategory =
        item?.categoryId != null &&
        categoryOptions.any((o) => o.key == item!.categoryId!.uuid);

    final units = controller.unitNames.isNotEmpty
        ? controller.unitNames
        : _fallbackUnitNames;
    final currentUnit = item?.unitName?.trim() ?? '';
    final unitOptions = <({String key, String label})>[
      (key: '', label: 'Chưa chọn đơn vị'),
      for (final u in <String>{
        ...units,
        if (currentUnit.isNotEmpty) currentUnit,
      })
        (key: u, label: u),
    ];

    final id = item?.id;
    final result = await showAdminForm(
      context,
      title:
          '${item == null ? 'Thêm' : 'Chỉnh sửa'} ${AdminSection.foods.title.toLowerCase()}',
      fields: [
        AdminTextField('Tên thực phẩm', initial: item?.name ?? ''),
        AdminChoiceField(
          'Danh mục',
          options: categoryOptions,
          initialKey: knownCategory ? item!.categoryId!.uuid : '',
        ),
        AdminChoiceField(
          'Đơn vị',
          options: unitOptions,
          initialKey: currentUnit,
        ),
        AdminTextField(
          'Mô tả (tùy chọn)',
          initial: item?.description ?? '',
          required: false,
        ),
      ],
      withImage: true,
      existingImage: id == null ? null : images.load(AdminImageKind.food, id),
    );
    if (result == null) return;

    final categoryKey = result.values[1];
    final unit = result.values[2];
    final draft = FoodDraft(
      name: result.values[0],
      categoryId: categoryKey.isEmpty
          ? null
          : UuidValue.fromString(categoryKey),
      unitName: unit.isEmpty ? null : unit,
      description: result.values[3],
      imageBytes: result.image,
      removeImage: result.removeImage,
    );
    if (item == null) {
      await controller.add(draft);
    } else {
      await controller.update(item, draft);
    }
    if (context.mounted) {
      showAdminSuccess(context, controller, 'Đã lưu thay đổi.');
    }
  }

  @override
  Widget build(BuildContext context) => AdminListingView(
    section: AdminSection.foods,
    controller: controller,
    onAdd: () => _save(context),
    onEdit: (item) => _save(context, item: item),
    thumbnailLoader: (item) => images.load(AdminImageKind.food, item.id!),
  );
}
