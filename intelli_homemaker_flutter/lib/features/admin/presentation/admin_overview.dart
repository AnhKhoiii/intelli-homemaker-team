import 'package:flutter/material.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../application/admin_workspace.dart';
import '../domain/admin_section.dart';
import 'admin_section_info.dart';

class AdminOverview extends StatelessWidget {
  const AdminOverview({
    super.key,
    required this.workspace,
    required this.onNavigate,
  });

  final AdminWorkspace workspace;
  final ValueChanged<AdminSection> onNavigate;

  static const _shortcuts = [
    AdminSection.users,
    AdminSection.foods,
    AdminSection.categories,
    AdminSection.recipes,
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: workspace.changes,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _hero(),
        const SizedBox(height: 28),
        const Text(
          'Tổng quan hệ thống',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        const Text(
          'Dữ liệu minh họa trong phiên làm việc',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        _stats(),
        const SizedBox(height: 28),
        _shortcutCard(),
      ],
    ),
  );

  Widget _hero() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: AppColors.primaryContainer,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 24,
      runSpacing: 20,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'KHÔNG GIAN QUẢN TRỊ',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                fontSize: 11,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Xin chào, quản trị viên!',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Theo dõi và chăm sóc cộng đồng Intelli Homemaker.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
        AppButton(
          label: 'Xem thực phẩm',
          icon: const Icon(Icons.arrow_forward, size: 18),
          isFullWidth: false,
          onPressed: () => onNavigate(AdminSection.foods),
        ),
      ],
    ),
  );

  Widget _stats() => LayoutBuilder(
    builder: (context, c) {
      final columns = c.maxWidth >= 900
          ? 4
          : c.maxWidth >= 500
          ? 2
          : 1;
      final width = (c.maxWidth - (columns - 1) * 16) / columns;
      final visible = [
        ...workspace.foods.items,
        ...workspace.recipes.items,
      ].where((e) => e.active).length;
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _StatCard(
            width: width,
            icon: Icons.people_outline,
            label: 'Người dùng',
            value: '${workspace.users.items.length}',
            note: '${workspace.users.activeCount} đang hoạt động',
          ),
          _StatCard(
            width: width,
            icon: Icons.kitchen_outlined,
            label: 'Thực phẩm',
            value: '${workspace.foods.items.length}',
            note: 'Trong danh mục',
          ),
          _StatCard(
            width: width,
            icon: Icons.menu_book_outlined,
            label: 'Công thức',
            value: '${workspace.recipes.items.length}',
            note: 'Trong thư viện',
          ),
          _StatCard(
            width: width,
            icon: Icons.check_circle_outline,
            label: 'Đang hiển thị',
            value: '$visible',
            note: 'Nội dung hoạt động',
          ),
        ],
      );
    },
  );

  Widget _shortcutCard() => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Truy cập nhanh',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Quản lý dữ liệu và nội dung của ứng dụng.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          for (final s in _shortcuts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryContainer,
                child: Icon(s.icon, color: AppColors.primary),
              ),
              title: Text(
                s.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(s.shortcutNote),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onNavigate(s),
            ),
        ],
      ),
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
    required this.note,
  });

  final double width;
  final IconData icon;
  final String label, value, note;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primaryContainer,
                  child: Icon(icon, color: AppColors.primary, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              value,
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              note,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
