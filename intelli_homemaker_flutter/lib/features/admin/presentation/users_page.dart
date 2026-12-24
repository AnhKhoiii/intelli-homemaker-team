import 'package:flutter/material.dart';

import '../application/admin_users_controller.dart';
import '../domain/admin_item.dart';
import '../domain/admin_section.dart';
import 'admin_feedback.dart';
import 'admin_form_dialog.dart';
import 'admin_listing_view.dart';
import 'admin_section_info.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key, required this.controller});

  final AdminUsersController controller;

  List<AdminFormField> _fields({AdminItem? item}) => [
    AdminTextField('Họ và tên', initial: item?.name ?? ''),
    AdminTextField('Email', initial: item?.detail ?? ''),
    AdminTextField('Vai trò', initial: item?.extra ?? ''),
  ];

  Future<void> _add(BuildContext context) async {
    final result = await showAdminForm(
      context,
      title: 'Thêm ${AdminSection.users.title.toLowerCase()}',
      fields: _fields(),
    );
    if (result == null) return;
    await controller.add(
      UserDraft(
        name: result.values[0],
        email: result.values[1],
        isAdmin: wantsAdminRole(result.values[2]),
      ),
    );
    if (context.mounted) {
      showAdminSuccess(context, controller, 'Đã lưu thay đổi.');
    }
  }

  Future<void> _edit(BuildContext context, AdminItem item) async {
    final result = await showAdminForm(
      context,
      title: 'Chỉnh sửa ${AdminSection.users.title.toLowerCase()}',
      fields: _fields(item: item),
    );
    if (result == null) return;
    await controller.updateRole(
      item,
      isAdmin: wantsAdminRole(result.values[2]),
    );
    if (context.mounted) {
      showAdminSuccess(context, controller, 'Đã lưu thay đổi.');
    }
  }

  @override
  Widget build(BuildContext context) => AdminListingView(
    section: AdminSection.users,
    controller: controller,
    onAdd: () => _add(context),
    onEdit: (item) => _edit(context, item),
  );
}
