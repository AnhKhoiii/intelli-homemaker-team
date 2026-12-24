import 'package:flutter/material.dart';

import '../application/admin_list_controller.dart';
import '../application/admin_workspace.dart';
import '../domain/admin_section.dart';
import 'admin_overview.dart';
import 'admin_section_info.dart';
import 'admin_sidebar.dart';
import 'categories_page.dart';
import 'foods_page.dart';
import 'recipes_page.dart';
import 'users_page.dart';

/// Khung trang quản trị: thanh bên, thanh trên và chuyển mảng. Mỗi mảng có
/// trang và controller riêng.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.createWorkspace});

  /// Được gọi một lần khi màn hình mở; màn hình tự hủy workspace khi đóng.
  final AdminWorkspace Function() createWorkspace;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late final AdminWorkspace _workspace;
  final _errorListeners = <AdminListController, VoidCallback>{};
  AdminSection _section = AdminSection.overview;

  @override
  void initState() {
    super.initState();
    _workspace = widget.createWorkspace();
    for (final controller in _workspace.controllers) {
      void listener() => _showError(controller);
      _errorListeners[controller] = listener;
      controller.addListener(listener);
    }
    _workspace.loadAll();
  }

  @override
  void dispose() {
    _errorListeners.forEach((c, l) => c.removeListener(l));
    _workspace.dispose();
    super.dispose();
  }

  /// Báo lỗi gọi API (kể cả lỗi tải ảnh lên) để admin biết thao tác chưa xong.
  void _showError(AdminListController controller) {
    final message = controller.errorMessage;
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _navigate(AdminSection value) => setState(() => _section = value);

  Widget _page() => switch (_section) {
    AdminSection.overview => AdminOverview(
      workspace: _workspace,
      onNavigate: _navigate,
    ),
    AdminSection.users => UsersPage(
      key: const ValueKey('users'),
      controller: _workspace.users,
    ),
    AdminSection.foods => FoodsPage(
      key: const ValueKey('foods'),
      controller: _workspace.foods,
      categories: _workspace.categories,
      images: _workspace.imageService,
    ),
    AdminSection.categories => CategoriesPage(
      key: const ValueKey('categories'),
      controller: _workspace.categories,
      images: _workspace.imageService,
    ),
    AdminSection.recipes => RecipesPage(
      key: const ValueKey('recipes'),
      controller: _workspace.recipes,
    ),
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 800;
      final sidebar = AdminSidebar(
        section: _section,
        onSelect: (value) {
          if (!wide) Navigator.pop(context);
          _navigate(value);
        },
      );
      return Scaffold(
        drawer: wide ? null : Drawer(child: sidebar),
        appBar: wide ? null : AppBar(title: const Text('Intelli Admin')),
        body: Row(
          children: [
            if (wide) SizedBox(width: 248, child: sidebar),
            Expanded(
              child: Column(
                children: [
                  if (wide) AdminTopBar(title: _section.title),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(wide ? 32 : 18),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1280),
                          child: _page(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
