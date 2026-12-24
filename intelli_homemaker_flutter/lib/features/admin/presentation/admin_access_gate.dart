import 'package:flutter/material.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../domain/admin_access.dart';

/// Chỉ cho vào trang quản trị khi tài khoản có scope admin; người khác thấy
/// màn "Không có quyền quản trị".
class AdminAccessGate extends StatelessWidget {
  const AdminAccessGate({
    super.key,
    required this.authChanges,
    required this.readScopes,
    required this.onSignOut,
    required this.adminBuilder,
  });

  /// Báo khi thông tin đăng nhập đổi (đăng nhập, đăng xuất, đổi quyền).
  final Listenable authChanges;
  final Set<String>? Function() readScopes;
  final VoidCallback onSignOut;
  final WidgetBuilder adminBuilder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: authChanges,
    builder: (context, _) {
      if (hasAdminScope(readScopes())) return adminBuilder(context);
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.lock_person_outlined,
                    size: 64,
                    color: AppColors.danger,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Không có quyền quản trị',
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tài khoản của bạn không đủ quyền hạn để truy cập trang quản trị hệ thống.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  AppButton(label: 'Quay lại', onPressed: onSignOut),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
