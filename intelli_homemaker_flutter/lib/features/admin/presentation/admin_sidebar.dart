import 'package:flutter/material.dart';

import '../../../shared/theme/app_theme.dart';
import '../domain/admin_section.dart';
import 'admin_section_info.dart';

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    super.key,
    required this.section,
    required this.onSelect,
  });

  final AdminSection section;
  final ValueChanged<AdminSection> onSelect;

  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 30, 20, 32),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.spa_outlined, color: Colors.white),
                ),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Intelli',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    Text(
                      'HOMEMAKER',
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.5,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'QUẢN LÝ',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final s in AdminSection.values)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              child: Material(
                color: section == s
                    ? AppColors.primaryContainer
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: ListTile(
                  selected: section == s,
                  selectedColor: AppColors.primary,
                  leading: Icon(s.icon),
                  title: Text(
                    s.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () => onSelect(s),
                ),
              ),
            ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'QUẢN TRỊ HỆ THỐNG',
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class AdminTopBar extends StatelessWidget {
  const AdminTopBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Container(
    height: 76,
    padding: const EdgeInsets.symmetric(horizontal: 32),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: AppColors.outline)),
    ),
    child: Row(
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        const Spacer(),
        const CircleAvatar(
          radius: 19,
          backgroundColor: AppColors.primaryContainer,
          child: Icon(Icons.person_outline, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quản trị viên',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              'Tài khoản demo',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ],
    ),
  );
}
