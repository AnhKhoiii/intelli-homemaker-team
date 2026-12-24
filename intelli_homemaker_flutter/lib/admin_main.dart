import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'features/admin/admin_wiring.dart';
import 'features/admin/presentation/admin_access_gate.dart';
import 'features/admin/presentation/admin_screen.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/sign_in_screen.dart';
import 'shared/theme/app_theme.dart';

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
        ? SignInScreen(
            signedInBuilder: (_) => AdminAccessGate(
              authChanges: defaultAuthClient.authInfoListenable,
              readScopes: () =>
                  client.auth.authInfoListenable.value?.scopeNames,
              onSignOut: () => client.auth.signOutDevice(),
              adminBuilder: (_) => AdminScreen(
                createWorkspace: () => createServerpodAdminWorkspace(client),
              ),
            ),
            authClient: defaultAuthClient,
            authRepository: ServerpodAuthRepository(
              clientProvider: () => client,
            ),
          )
        : const AdminScreen(createWorkspace: createDemoAdminWorkspace),
  );
}
