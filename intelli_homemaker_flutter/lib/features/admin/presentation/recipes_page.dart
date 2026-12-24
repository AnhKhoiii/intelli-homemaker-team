import 'package:flutter/material.dart';

import '../application/admin_recipes_controller.dart';
import '../domain/admin_item.dart';
import '../domain/admin_section.dart';
import 'admin_feedback.dart';
import 'admin_form_dialog.dart';
import 'admin_listing_view.dart';
import 'admin_section_info.dart';

class RecipesPage extends StatelessWidget {
  const RecipesPage({super.key, required this.controller});

  final AdminRecipesController controller;

  List<AdminFormField> _fields({AdminItem? item}) => [
    AdminTextField('Tên công thức', initial: item?.name ?? ''),
    AdminTextField('Loại món', initial: item?.detail ?? ''),
    AdminTextField('Thời gian', initial: item?.extra ?? ''),
  ];

  RecipeDraft _draft(AdminFormResult r) =>
      RecipeDraft(name: r.values[0], detail: r.values[1], extra: r.values[2]);

  Future<void> _save(BuildContext context, {AdminItem? item}) async {
    final result = await showAdminForm(
      context,
      title:
          '${item == null ? 'Thêm' : 'Chỉnh sửa'} ${AdminSection.recipes.title.toLowerCase()}',
      fields: _fields(item: item),
    );
    if (result == null) return;
    if (item == null) {
      await controller.add(_draft(result));
    } else {
      await controller.update(item, _draft(result));
    }
    if (context.mounted) {
      showAdminSuccess(context, controller, 'Đã lưu thay đổi.');
    }
  }

  @override
  Widget build(BuildContext context) => AdminListingView(
    section: AdminSection.recipes,
    controller: controller,
    onAdd: () => _save(context),
    onEdit: (item) => _save(context, item: item),
  );
}
