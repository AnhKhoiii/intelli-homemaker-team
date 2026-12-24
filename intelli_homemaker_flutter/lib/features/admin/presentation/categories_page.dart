import 'package:flutter/material.dart';

import '../application/admin_categories_controller.dart';
import '../application/admin_image_service.dart';
import '../domain/admin_item.dart';
import '../domain/admin_section.dart';
import 'admin_feedback.dart';
import 'admin_form_dialog.dart';
import 'admin_listing_view.dart';
import 'admin_section_info.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({
    super.key,
    required this.controller,
    required this.images,
  });

  final AdminCategoriesController controller;
  final AdminImageService images;

  Future<void> _save(BuildContext context, {AdminItem? item}) async {
    final id = item?.id;
    final result = await showAdminForm(
      context,
      title:
          '${item == null ? 'Thêm' : 'Chỉnh sửa'} ${AdminSection.categories.title.toLowerCase()}',
      fields: [
        AdminTextField('Tên danh mục', initial: item?.name ?? ''),
        // Mô tả của danh mục không bắt buộc.
        AdminTextField('Mô tả', initial: item?.detail ?? '', required: false),
      ],
      withImage: true,
      existingImage: id == null
          ? null
          : images.load(AdminImageKind.category, id),
    );
    if (result == null) return;
    final description = result.values[1];
    final draft = CategoryDraft(
      name: result.values[0],
      description: description.isEmpty ? null : description,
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
    section: AdminSection.categories,
    controller: controller,
    onAdd: () => _save(context),
    onEdit: (item) => _save(context, item: item),
    thumbnailLoader: (item) => images.load(AdminImageKind.category, item.id!),
  );
}
