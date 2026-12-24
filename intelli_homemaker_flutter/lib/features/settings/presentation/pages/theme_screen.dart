import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';

class ThemeScreen extends StatefulWidget {
  const ThemeScreen({super.key});

  @override
  State<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends State<ThemeScreen> {
  String _selectedTheme = 'system';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Giao diện ứng dụng'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.brightness_auto_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text('Theo hệ thống'),
                  subtitle: const Text('Tự động khớp theo cài đặt thiết bị'),
                  trailing: _selectedTheme == 'system'
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    setState(() => _selectedTheme = 'system');
                  },
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(
                    Icons.light_mode_outlined,
                    color: Colors.amber,
                  ),
                  title: const Text('Chế độ sáng (Light)'),
                  subtitle: const Text('Giao diện nền sáng tối ưu ban ngày'),
                  trailing: _selectedTheme == 'light'
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    setState(() => _selectedTheme = 'light');
                  },
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(
                    Icons.dark_mode_outlined,
                    color: Colors.indigo,
                  ),
                  title: const Text('Chế độ tối (Dark)'),
                  subtitle: const Text('Giao diện nền tối dịu mắt ban đêm'),
                  trailing: _selectedTheme == 'dark'
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    setState(() => _selectedTheme = 'dark');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
