import 'dart:io';

import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:serverpod_cloud_storage/serverpod_cloud_storage.dart';

import 'src/cache_busting.dart';
import 'src/future_calls/assistant_conversation_cleanup_future_call.dart';
import 'src/generated/serverpod.dart';
import 'src/web/routes/app_config_route.dart';

import 'package:intelli_homemaker_server/src/services/app_user_service.dart';

/// Tài khoản Admin tạm thời dùng chung trong môi trường development.
const _defaultAdminEmail = 'admintest@gmail.com';
const _defaultAdminPassword = 'adminpass';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // Initialize Serverpod. The generated Serverpod class is already connected
  // with your project's generated code.
  final pod = Serverpod(args);

  // Initialize authentication services for the server.
  // Token managers will be used to validate and issue authentication keys,
  // and the identity providers will be the authentication options available for users.
  pod.initializeAuthServices(
    tokenManagerBuilders: [
      // Use JWT for authentication keys towards the server.
      JwtConfigFromPasswords(),
    ],
    identityProviderBuilders: [
      // Configure the email identity provider for email/password authentication.
      // The default setup works with Serverpod Cloud without configuration. In
      // development the verification codes are logged to the console, and in
      // staging and production they are sent through the Serverpod Cloud email
      // service. If you want to use a custom provider for sending emails, use
      // `EmailIdpConfigFromPasswords`.
      ServerpodCloudEmailIdpConfig(
        appDisplayName: 'intelli_homemaker',
      ),
    ],
  );

  // Serve all files in the web/static relative directory under /web.
  // These are used by the default web page.
  pod.webServer.addRoute(
    StaticRoute.withCacheBusting(cacheBustingConfig),
    cacheBustingConfig.mountPrefix,
  );

  // Setup the app config route.
  // We build this configuration based on the servers api url and serve it to
  // the flutter app.
  pod.webServer.addRoute(
    AppConfigRoute(apiConfig: pod.config.apiServer),
    '/assets/assets/config.json',
  );

  // Checks if the flutter web app has been built and serves it if it has.
  final appDir = Directory(Uri(path: 'web/app').toFilePath());
  if (appDir.existsSync()) {
    // Serve the flutter web app under /.
    pod.webServer.addRoute(
      FlutterRoute(
        appDir,
        // If building the Flutter app with WASM, set the below parameter to
        // true and add the --wasm flag to the flutter build command.
        enableWasmHeaders: false,
      ),
      '/',
    );
  } else {
    // If the flutter web app has not been built, serve the build app page.
    final defaultRoute = StaticRoute.file(
      File(
        Uri(path: 'web/pages/build_flutter_app.html').toFilePath(),
      ),
    );

    pod.webServer.addMiddleware(
      FallbackMiddleware(
        fallback: defaultRoute,
        on: (response) => response.statusCode == 404,
      ).call,
      '/',
    );

    pod.webServer.addRoute(
      defaultRoute,
      '/**',
    );
  }

  // Configure cloud storage.
  // This setup works with Serverpod Cloud without extra configuration.
  // If you want to use a custom provider for cloud storage, replace these
  // with your preferred provider.
  pod.addCloudStorage(
    await ServerpodCloudProvider.private(
      fallback: () => DatabaseCloudStorage('private'),
    ),
  );
  pod.addCloudStorage(
    await ServerpodCloudProvider.public(
      fallback: () => DatabaseCloudStorage('public'),
    ),
  );

  // Storage lưu ảnh nghiệp vụ (FoodItem, Category, avatar) trong database.
  // Id phải khớp `ImageService.storageId`.
  pod.addCloudStorage(DatabaseCloudStorage('datacloud'));

  // Start the server.
  await pod.start();

  // Lập lịch dọn cuộc trò chuyện trợ lý quá hạn 30 ngày mỗi ngày một lần.
  // Hủy lịch cũ trước để khởi động lại server không tạo lịch trùng.
  await pod.futureCalls.cancel(
    AssistantConversationCleanupFutureCall.scheduleIdentifier,
  );
  await pod.futureCalls
      .callRecurring(
        identifier: AssistantConversationCleanupFutureCall.scheduleIdentifier,
      )
      .every(
        AssistantConversationCleanupFutureCall.interval,
        start: DateTime.now().toUtc(),
      )
      .assistantConversationCleanup
      .cleanup();

  // Khởi tạo tài khoản Admin và đơn vị đo mặc định khi chạy môi trường development.
  if (pod.runMode == ServerpodRunMode.development) {
    await _seedDefaultAdmin(pod);
    await _seedDefaultMeasuringUnits(pod);
  }
}

Future<void> _seedDefaultAdmin(Serverpod pod) async {
  final session = await pod.createSession();
  try {
    final normalizedEmail = _defaultAdminEmail.trim().toLowerCase();
    final emailAdmin = AuthServices.instance.emailIdp.admin;
    final appUsers = AppUserService();

    final existingAccount = await EmailAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(normalizedEmail),
    );

    final UuidValue authUserId;
    if (existingAccount == null) {
      final createdAuthUser = await AuthServices.instance.authUsers.create(
        session,
        scopes: {Scope.admin},
      );
      authUserId = createdAuthUser.id;

      await emailAdmin.createEmailAuthentication(
        session,
        authUserId: authUserId,
        email: normalizedEmail,
        password: _defaultAdminPassword,
      );
    } else {
      authUserId = existingAccount.authUserId;
      final authUser = await AuthServices.instance.authUsers.get(
        session,
        authUserId: authUserId,
      );
      await AuthServices.instance.authUsers.update(
        session,
        authUserId: authUserId,
        scopes: {...authUser.scopes, Scope.admin},
        blocked: false,
      );
      await emailAdmin.setPassword(
        session,
        email: normalizedEmail,
        password: _defaultAdminPassword,
      );
    }

    await appUsers.getOrCreateByAuthUserId(session, authUserId);
    session.log(
      'Admin: $_defaultAdminEmail / $_defaultAdminPassword',
    );
  } catch (e, stackTrace) {
    session.log(
      'Không thể khởi tạo tài khoản Admin mặc định: $e',
      level: LogLevel.error,
      stackTrace: stackTrace,
    );
  } finally {
    await session.close();
  }
}

const _defaultMeasuringUnitNames = [
  'phần',
  'kg',
  'g',
  'quả',
  'hộp',
  'bó',
  'chai',
  'lít',
];

Future<void> _seedDefaultMeasuringUnits(Serverpod pod) async {
  final session = await pod.createSession();
  try {
    final existing = await MeasuringUnit.db.find(session);
    final existingNames = existing
        .map((u) => u.name.trim().toLowerCase())
        .toSet();

    for (final name in _defaultMeasuringUnitNames) {
      if (existingNames.contains(name.toLowerCase())) continue;
      final id = const Uuid().v7obj();
      await MeasuringUnit.db.insertRow(
        session,
        MeasuringUnit(
          id: id,
          name: name,
          baseUnitId: id,
          scaleFactor: 1,
        ),
      );
      existingNames.add(name.toLowerCase());
    }
  } catch (e, stackTrace) {
    session.log(
      'Không thể khởi tạo đơn vị đo lường mặc định: $e',
      level: LogLevel.error,
      stackTrace: stackTrace,
    );
  } finally {
    await session.close();
  }
}
