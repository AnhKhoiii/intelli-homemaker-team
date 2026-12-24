import 'dart:async';

import 'package:flutter/material.dart';

import '../../../client.dart' show AuthClient;
import '../../assistant/data/assistant_settings_repository.dart';
import '../../auth/data/auth_repository.dart';
import '../application/settings_controller.dart';
import '../data/account_repository.dart';
import '../domain/account_profile.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/data/image_repository.dart';
import '../../../shared/utils/app_image_cache.dart';
import '../../../shared/widgets/user_avatar.dart';
import 'pages/about_screen.dart';
import 'pages/account_linking_screen.dart';
import 'pages/change_password_screen.dart';
import 'pages/delete_account_screen.dart';
import 'pages/edit_profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.accountRepository,
    required this.imageRepository,
    required this.authRepository,
    required this.authClient,
    this.settingsController,
    this.assistantSettings,
  });

  final AccountRepository accountRepository;
  final ImageRepository imageRepository;
  final AuthRepository authRepository;
  final AuthClient authClient;
  final SettingsController? settingsController;

  /// Không truyền thì ẩn mục cài đặt trợ lý AI.
  final AssistantSettingsRepository? assistantSettings;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _soundEnabled = true;
  late final AssistantSettingsRepository? _assistantSettings;
  late Future<AccountProfile> _profileFuture;
  bool _allowUnsavedMealPlan = false;
  bool _isLoadingAiSetting = false;
  bool _isSavingAiSetting = false;

  @override
  void initState() {
    super.initState();
    _assistantSettings = widget.assistantSettings;
    _profileFuture = widget.accountRepository.getProfile();
    if (_assistantSettings != null) {
      _isLoadingAiSetting = true;
      unawaited(_loadAiSettings());
    }
  }

  Future<void> _loadAiSettings() async {
    final repo = _assistantSettings;
    if (repo == null) return;
    try {
      final allow = await repo.getAllowUnsavedMealPlan();
      if (!mounted) return;
      setState(() {
        _allowUnsavedMealPlan = allow;
        _isLoadingAiSetting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingAiSetting = false;
      });
    }
  }

  Future<void> _toggleAllowUnsavedMealPlan(bool newValue) async {
    final repo = _assistantSettings;
    if (repo == null || _isLoadingAiSetting || _isSavingAiSetting) return;
    final previous = _allowUnsavedMealPlan;
    setState(() {
      _allowUnsavedMealPlan = newValue;
      _isSavingAiSetting = true;
    });
    try {
      final updated = await repo.updateAllowUnsavedMealPlan(newValue);
      if (!mounted) return;
      setState(() {
        _allowUnsavedMealPlan = updated;
        _isSavingAiSetting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _allowUnsavedMealPlan = previous;
        _isSavingAiSetting = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Không thể cập nhật cài đặt trợ lý AI. Vui lòng thử lại.',
            ),
          ),
        );
    }
  }

  void _navigateTo(Widget page) {
    Navigator.of(context)
        .push<void>(
          MaterialPageRoute<void>(builder: (_) => page),
        )
        .then((_) {
          if (mounted) setState(() {});
        });
  }

  void _confirmSignOut() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text(
          'Bạn có chắc chắn muốn đăng xuất khỏi thiết bị này không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await widget.authClient.signOutDevice();
                AppImageCache.clear();
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Không thể đăng xuất. Vui lòng thử lại.'),
                    ),
                  );
                }
              }
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cài đặt')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      children: [
        // Profile Header Card
        FutureBuilder(
          future: _profileFuture,
          builder: (context, snapshot) {
            final profile = snapshot.data;
            final ctrlProfile = widget.settingsController?.profile;
            final fullName = profile?.fullName?.trim() ?? ctrlProfile?.name;
            final userName = profile?.userName?.trim();
            final email = profile?.email?.trim();

            final displayName = (fullName != null && fullName.isNotEmpty)
                ? fullName
                : ((userName != null && userName.isNotEmpty)
                      ? userName
                      : (email?.split('@').first ?? 'Người dùng'));

            final parts = displayName
                .split(' ')
                .where((p) => p.isNotEmpty)
                .toList();
            final avatarText =
                ctrlProfile?.avatarText ??
                (parts.length >= 2
                    ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
                    : (displayName.isNotEmpty
                          ? displayName[0].toUpperCase()
                          : 'U'));

            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.lg),
                onTap: () => _navigateTo(
                  EditProfileScreen(
                    accountRepository: widget.accountRepository,
                    imageRepository: widget.imageRepository,
                    onProfileUpdated: () {
                      widget.settingsController?.load();
                      setState(() {
                        _profileFuture = widget.accountRepository.getProfile();
                      });
                    },
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      UserAvatar(
                        isCurrentUser: true,
                        radius: 28,
                        fallbackText: avatarText,
                        backgroundColor: const Color(0xFF75B82A),
                        foregroundColor: Colors.white,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              email ?? 'Tài khoản người dùng',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Đổi thông tin tên & avatar ›',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),

        // Group: Tài khoản
        _SettingsGroup(
          title: 'Tài khoản',
          children: [
            _SettingsTile(
              icon: Icons.lock_outline,
              title: 'Đổi mật khẩu',
              subtitle: 'Cập nhật mật khẩu đăng nhập an toàn',
              onTap: () => _navigateTo(
                ChangePasswordScreen(
                  accountRepository: widget.accountRepository,
                  authRepository: widget.authRepository,
                ),
              ),
            ),
            _SettingsTile(
              icon: Icons.link_outlined,
              title: 'Liên kết tài khoản',
              subtitle: 'Email, Google, Apple ID',
              onTap: () => _navigateTo(
                AccountLinkingScreen(
                  accountRepository: widget.accountRepository,
                ),
              ),
            ),
            _SettingsTile(
              icon: Icons.person_remove_outlined,
              title: 'Xóa tài khoản',
              subtitle: 'Xóa vĩnh viễn tài khoản và dữ liệu',
              titleColor: AppColors.danger,
              onTap: () => _navigateTo(
                DeleteAccountScreen(
                  accountRepository: widget.accountRepository,
                  authClient: widget.authClient,
                ),
              ),
            ),
            _SettingsTile(
              icon: Icons.logout_rounded,
              title: 'Đăng xuất',
              titleColor: AppColors.danger,
              onTap: _confirmSignOut,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Group: Trợ lý AI
        _SettingsGroup(
          title: 'Trợ lý AI',
          children: [
            SwitchListTile.adaptive(
              secondary: const Icon(Icons.auto_awesome_outlined),
              title: const Text('Cho phép AI thêm món chưa lưu vào lịch ăn'),
              subtitle: const Text(
                'Khi bật, trợ lý có thể đề xuất thêm món tự do chưa có trong công thức vào lịch bữa ăn (vẫn cần bạn xác nhận).',
              ),
              value: _allowUnsavedMealPlan,
              onChanged:
                  (_isLoadingAiSetting ||
                      _isSavingAiSetting ||
                      _assistantSettings == null)
                  ? null
                  : _toggleAllowUnsavedMealPlan,
              activeTrackColor: AppColors.primary,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Group: Âm thanh
        _SettingsGroup(
          title: 'Âm thanh',
          children: [
            SwitchListTile.adaptive(
              secondary: const Icon(Icons.volume_up_outlined),
              title: const Text('Âm thanh thao tác'),
              subtitle: const Text(
                'Bật hoặc tắt âm thanh khi thực hiện thao tác',
              ),
              value: _soundEnabled,
              onChanged: (enabled) => setState(() => _soundEnabled = enabled),
              activeTrackColor: AppColors.primary,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Group: Thông tin
        _SettingsGroup(
          title: 'Thông tin',
          children: [
            _SettingsTile(
              icon: Icons.info_outline,
              title: 'Về Intelli Homemaker',
              subtitle: 'Phiên bản 1.0.0, đồ án IT4788',
              onTap: () => _navigateTo(const AboutScreen()),
            ),
          ],
        ),
      ],
    ),
  );
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.xs,
          bottom: AppSpacing.xs,
        ),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      Card(
        child: Column(
          children: [
            for (var index = 0; index < children.length; index++) ...[
              children[index],
              if (index < children.length - 1)
                const Divider(height: 1, indent: 56),
            ],
          ],
        ),
      ),
    ],
  );
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.titleColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 56,
    leading: Icon(icon, color: titleColor ?? AppColors.textSecondary),
    title: Text(title, style: TextStyle(color: titleColor)),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}
