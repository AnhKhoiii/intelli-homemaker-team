import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Về Intelli Homemaker'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.home_rounded,
                    color: AppColors.primary,
                    size: 64,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Intelli Homemaker',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Phiên bản 1.0.0 (Build 20261124)',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sứ mệnh & Mục tiêu',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Intelli Homemaker là nền tảng quản lý gia đình thông minh đa nền tảng, giúp các gia đình hiện đại quản lý thực phẩm tủ lạnh, lập kế hoạch bữa ăn dinh dưỡng, phân chia công việc nhà và kết nối các thành viên một cách khoa học, tiết kiệm.',
                    style: TextStyle(
                      height: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(
                    Icons.school_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text('Đồ án môn học'),
                  subtitle: Text('IT4788 - Phát triển ứng dụng đa nền tảng'),
                ),
                Divider(height: 1, indent: 56),
                ListTile(
                  leading: Icon(Icons.code_outlined, color: AppColors.primary),
                  title: Text('Công nghệ nền tảng'),
                  subtitle: Text('Flutter Client & Serverpod Backend'),
                ),
                Divider(height: 1, indent: 56),
                ListTile(
                  leading: Icon(
                    Icons.security_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text('Bảo mật dữ liệu'),
                  subtitle: Text('Serverpod Auth Core & Token Bearer'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: Text(
              '© 2026 Intelli Homemaker Team. All rights reserved.',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
