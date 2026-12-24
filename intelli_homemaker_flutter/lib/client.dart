import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

// When you are running the app on a physical device, you need to set the
// server URL to the IP address of your computer. You can find the IP
// address by running `ipconfig` on Windows or `ifconfig` on Mac/Linux.
//
// You can set the variable when running or building your app like this:
// E.g. `flutter run --dart-define=SERVER_URL=https://api.example.com/`.
//
// Otherwise, the server URL is fetched from the assets/config.json file or
// defaults to http://$localhost:8080/ if not found.
final serverUrl = getServerUrl();

/// Sets up a global client object that can be used to talk to the server from
/// anywhere in our app.
late final Client client;

bool _isClientInitialized = false;

/// Returns true if Serverpod [client] has been successfully initialized.
bool get isClientReady => _isClientInitialized;

/// Abstract interface (seam) for authentication operations.
abstract class AuthClient {
  bool get isAuthenticated;
  bool get isClientReady;
  Listenable get authInfoListenable;
  Future<void> login({required String email, required String password});
  Future<bool> signOutDevice();
  Future<void> retryInitialization();
}

/// Default implementation backed by Serverpod client.
class ServerpodAuthClient implements AuthClient {
  const ServerpodAuthClient();

  @override
  bool get isAuthenticated =>
      _isClientInitialized && client.auth.isAuthenticated;

  @override
  bool get isClientReady => _isClientInitialized;

  @override
  Listenable get authInfoListenable => _isClientInitialized
      ? client.auth.authInfoListenable
      : ValueNotifier<bool>(false);

  @override
  Future<void> login({required String email, required String password}) async {
    if (!_isClientInitialized) {
      await initializeClient();
    }
    final authSuccess = await client.emailIdp.login(
      email: email.trim(),
      password: password,
    );
    await client.auth.updateSignedInUser(authSuccess);
  }

  @override
  Future<bool> signOutDevice() async {
    if (!_isClientInitialized) return true;
    return await client.auth.signOutDevice();
  }

  @override
  Future<void> retryInitialization() async {
    await initializeClient();
  }
}

/// Dùng khi chưa có client (chạy với dữ liệu giả hoặc trong test).
class OfflineAuthClient implements AuthClient {
  const OfflineAuthClient();

  @override
  bool get isAuthenticated => false;

  @override
  bool get isClientReady => false;

  @override
  Listenable get authInfoListenable => ValueNotifier<bool>(false);

  @override
  Future<void> login({required String email, required String password}) async {}

  @override
  Future<bool> signOutDevice() async => true;

  @override
  Future<void> retryInitialization() async {}
}

AuthClient defaultAuthClient = const ServerpodAuthClient();

Future<void> initializeClient() async {
  try {
    final url = await serverUrl;
    // Trợ lý AI có thể mất tới 50 giây để trả lời. Giữ hằng số này lớn hơn
    // `AssistantLimits.askBudget` của server ít nhất 10 giây.
    client = Client(url, connectionTimeout: const Duration(seconds: 60))
      ..connectivityMonitor = FlutterConnectivityMonitor()
      ..authSessionManager = FlutterAuthSessionManager();
    await client.auth.initialize();
    _isClientInitialized = true;
  } catch (e) {
    _isClientInitialized = false;
    rethrow;
  }
}

@visibleForTesting
void setClientReadyForTesting(bool ready) {
  _isClientInitialized = ready;
}

@visibleForTesting
void setClientForTesting(Client testClient) {
  client = testClient;
  _isClientInitialized = true;
}
