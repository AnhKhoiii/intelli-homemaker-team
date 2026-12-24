import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'features/admin/admin_screen.dart';
import 'screens/sign_in_screen.dart';
import 'shared/theme/app_theme.dart';
import 'shared/widgets/app_button.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await initializeClient();
  } catch (_) {
    debugPrint('Serverpod client initialization failed.');
  }
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Intelli Homemaker Admin',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.lightTheme,
    home: isClientReady
        ? SignInScreen(signedInBuilder: (_) => const _AdminAccessGate())
        : const AdminScreen(),
  );
}

class _AdminAccessGate extends StatelessWidget {
  const _AdminAccessGate();

  bool _hasAdminScope(Set<String>? scopes) {
    if (scopes == null) return false;
    return scopes.contains('serverpod.admin') || scopes.contains('admin');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: defaultAuthClient.authInfoListenable,
      builder: (context, _) {
        final scopes = isClientReady
            ? client.auth.authInfoListenable.value?.scopeNames
            : null;
        if (_hasAdminScope(scopes)) {
          return const AdminScreen();
        }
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
                    AppButton(
                      label: 'Quay lại',
                      onPressed: () => client.auth.signOutDevice(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
