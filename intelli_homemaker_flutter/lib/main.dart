import 'package:flutter/material.dart';
import 'app/app_theme.dart';
import 'app/app_wiring.dart';
import 'client.dart';
import 'features/assistant/presentation/widgets/assistant_launcher.dart';
import 'features/auth/presentation/sign_in_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await initializeClient();
  } catch (e, st) {
    debugPrint('Serverpod client initialization failed: $e\n$st');
  }
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AppWiring _wiring = AppWiring();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Intelli Homemaker',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => AssistantLauncher(
        action: _wiring.assistantAction,
        child: child ?? const SizedBox.shrink(),
      ),
      home: SignInScreen(
        signedInBuilder: _wiring.buildSignedInApp,
        authRepository: _wiring.authRepository,
        authClient: _wiring.authClient,
      ),
    );
  }
}
