import 'package:flutter/material.dart';

import '../../../client.dart' show AuthClient;
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/utils/app_image_cache.dart';
import '../../../shared/widgets/app_button.dart';
import '../application/auth_flow_controller.dart';
import '../data/auth_repository.dart';
import '../domain/auth_page.dart';
import 'onboarding_screen.dart';

/// Auth gate and entry point for the email identity provider.
class SignInScreen extends StatefulWidget {
  final WidgetBuilder signedInBuilder;
  final AuthClient authClient;
  final AuthRepository authRepository;

  const SignInScreen({
    super.key,
    required this.signedInBuilder,
    required this.authRepository,
    required this.authClient,
  });

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _isSignedIn = false;
  bool _showOnboarding = true;
  bool _isRetrying = false;
  AuthPage _initialPage = AuthPage.signIn;

  AuthClient get _auth => widget.authClient;

  @override
  void initState() {
    super.initState();
    if (_auth.isClientReady) {
      _auth.authInfoListenable.addListener(_updateSignedInState);
      _isSignedIn = _auth.isAuthenticated;
    }
  }

  @override
  void didUpdateWidget(SignInScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldAuth = oldWidget.authClient;
    final currentAuth = _auth;
    if (oldAuth != currentAuth) {
      oldAuth.authInfoListenable.removeListener(_updateSignedInState);
      if (currentAuth.isClientReady) {
        currentAuth.authInfoListenable.addListener(_updateSignedInState);
        _isSignedIn = currentAuth.isAuthenticated;
      }
    }
  }

  @override
  void dispose() {
    _auth.authInfoListenable.removeListener(_updateSignedInState);
    super.dispose();
  }

  void _updateSignedInState() {
    if (!mounted) return;
    final authenticated = _auth.isAuthenticated;
    if (_isSignedIn && !authenticated) {
      AppImageCache.clear();
    }
    setState(() {
      _isSignedIn = authenticated;
    });
  }

  Future<void> _handleRetry() async {
    setState(() => _isRetrying = true);
    try {
      await _auth.retryInitialization();
      if (_auth.isClientReady && mounted) {
        _auth.authInfoListenable.addListener(_updateSignedInState);
        setState(() {
          _isSignedIn = _auth.isAuthenticated;
        });
      }
    } catch (_) {
      // Retrying failed; stay on uninitialized screen
    } finally {
      if (mounted) setState(() => _isRetrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_auth.isClientReady) {
      return _buildUninitializedView(context);
    }

    if (_isSignedIn) {
      return widget.signedInBuilder(context);
    }

    if (_showOnboarding) {
      return OnboardingScreen(
        onLogin: () => _openAuth(AuthPage.signIn),
        onRegister: () => _openAuth(AuthPage.register),
      );
    }
    return _AuthFlow(
      key: ValueKey(_initialPage),
      page: _initialPage,
      authClient: _auth,
      authRepository: widget.authRepository,
      onBackToSignIn: () => setState(() => _initialPage = AuthPage.signIn),
    );
  }

  Widget _buildUninitializedView(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 64,
                    color: AppColors.danger,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Không thể kết nối đến máy chủ',
                    style: textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Vui lòng kiểm tra kết nối mạng hoặc đảm bảo máy chủ Serverpod đang hoạt động.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: 'Thử lại',
                    onPressed: _isRetrying ? null : _handleRetry,
                    isLoading: _isRetrying,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openAuth(AuthPage page) {
    setState(() {
      _showOnboarding = false;
      _initialPage = page;
    });
  }
}

class _AuthFlow extends StatefulWidget {
  const _AuthFlow({
    this.page = AuthPage.signIn,
    this.email = '',
    required this.authClient,
    required this.authRepository,
    this.onBackToSignIn,
    super.key,
  });

  final AuthPage page;
  final String email;
  final AuthClient authClient;
  final AuthRepository authRepository;
  final VoidCallback? onBackToSignIn;

  @override
  State<_AuthFlow> createState() => _AuthFlowState();
}

class _AuthFlowState extends State<_AuthFlow> {
  late final AuthPage _page;
  late final AuthFlowController _flow;
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _code = TextEditingController();
  final _fullName = TextEditingController();
  final _userName = TextEditingController();
  final _passwordFocusNode = FocusNode();
  bool _showPassword = false;

  bool get _loading => _flow.loading;
  String? get _error => _flow.error;
  String? get _success => _flow.success;
  int get _step => _flow.step;

  @override
  void dispose() {
    _flow.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _code.dispose();
    _fullName.dispose();
    _userName.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _page = widget.page;
    _email.text = widget.email;
    _flow = AuthFlowController(
      page: _page,
      authClient: widget.authClient,
      repository: widget.authRepository,
    );
  }

  Future<void> _openPage(AuthPage page) async {
    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => _AuthFlow(
          page: page,
          email: _email.text.trim(),
          authClient: widget.authClient,
          authRepository: widget.authRepository,
        ),
      ),
    );
    if (completed == true && mounted && page == AuthPage.reset) {
      _flow.showSuccess(
        'Đặt lại mật khẩu thành công. Hãy đăng nhập bằng mật khẩu mới.',
      );
    }
  }

  void _handleBack() {
    if (_page == AuthPage.register && _step == 3) {
      Navigator.of(context).pop(true);
      return;
    }
    if (_step > 0) {
      _flow.stepBack();
    } else if (_page != AuthPage.signIn) {
      if (widget.onBackToSignIn != null) {
        widget.onBackToSignIn!();
      } else {
        Navigator.of(context).maybePop();
      }
    }
  }

  Future<void> _submit() async {
    if (_loading || !(_formKey.currentState?.validate() ?? false)) return;
    final result = await _flow.submit(
      AuthFormInput(
        email: _email.text,
        password: _password.text,
        code: _code.text,
        fullName: _fullName.text,
        userName: _userName.text,
      ),
    );
    if (!mounted) return;
    if (_flow.credentialsRejected) {
      _passwordFocusNode.requestFocus();
      _password.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _password.text.length,
      );
    }
    if (result == AuthSubmitResult.completed) {
      Navigator.of(context).pop(true);
    }
  }

  String get _title => switch (_page) {
    AuthPage.signIn => 'Chào mừng trở lại',
    AuthPage.register => _step == 3 ? 'Thông tin cá nhân' : 'Tạo tài khoản',
    AuthPage.reset => 'Quên mật khẩu',
  };

  String get _subtitle => switch (_page) {
    AuthPage.signIn => 'Đăng nhập để tiếp tục quản lý tổ ấm của bạn.',
    AuthPage.register =>
      _step == 3
          ? 'Thiết lập họ tên và tên hiển thị để các thành viên dễ nhận diện bạn.'
          : 'Xác minh email để tạo tài khoản Intelli Homemaker.',
    AuthPage.reset => 'Làm theo các bước để đặt lại mật khẩu an toàn.',
  };

  String get _buttonLabel => switch (_page) {
    AuthPage.signIn => 'Đăng nhập',
    AuthPage.register => [
      'Gửi mã xác minh',
      'Xác minh mã',
      'Tạo tài khoản',
      'Hoàn tất',
    ][_step],
    AuthPage.reset => [
      'Gửi hướng dẫn',
      'Xác minh mã',
      'Đặt lại mật khẩu',
    ][_step],
  };

  String get _heroAsset => switch (_page) {
    AuthPage.signIn => 'assets/images/meal_plan/pasta.jpg',
    AuthPage.register => 'assets/images/meal_plan/pancakes.jpg',
    AuthPage.reset => 'assets/images/meal_plan/power_bowl.jpg',
  };

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: _flow, builder: _buildPage);

  Widget _buildPage(BuildContext context, Widget? _) {
    final textTheme = Theme.of(context).textTheme;
    final showEmail = _step == 0;
    final showCode = _page != AuthPage.signIn && _step == 1;
    final showPassword =
        _page == AuthPage.signIn || (_page != AuthPage.signIn && _step == 2);
    final showProfile = _page == AuthPage.register && _step == 3;

    return PopScope<bool>(
      canPop:
          widget.onBackToSignIn == null &&
          (_page == AuthPage.signIn || _step == 0),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && (_step > 0 || _page != AuthPage.signIn)) {
          _handleBack();
        }
      },
      child: Scaffold(
        appBar: _page == AuthPage.signIn
            ? null
            : AppBar(
                leading: IconButton(
                  tooltip: 'Quay lại',
                  onPressed: _handleBack,
                  icon: const Icon(Icons.arrow_back),
                ),
                title: Text(_title),
              ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadii.sheet),
                          child: SizedBox(
                            height: 116,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(_heroAsset, fit: BoxFit.cover),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        AppColors.primary.withValues(
                                          alpha: 0.08,
                                        ),
                                        AppColors.textPrimary.withValues(
                                          alpha: 0.58,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: AppSpacing.md,
                                  bottom: AppSpacing.sm,
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.home_rounded,
                                        color: Colors.white,
                                        size: 21,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Text(
                                        'Intelli Homemaker',
                                        style: textTheme.titleMedium?.copyWith(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          _title,
                          textAlign: TextAlign.center,
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _subtitle,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (_page != AuthPage.signIn) ...[
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Bước ${_step + 1} / ${_page == AuthPage.register ? 4 : 3}',
                            textAlign: TextAlign.center,
                            style: textTheme.labelLarge?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                            child: LinearProgressIndicator(
                              value:
                                  (_step + 1) /
                                  (_page == AuthPage.register ? 4 : 3),
                              minHeight: 5,
                              backgroundColor: AppColors.primaryContainer,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_success != null)
                                  _MessageBanner(
                                    message: _success!,
                                    success: true,
                                  ),
                                if (_error != null) ...[
                                  _MessageBanner(
                                    message: _error!,
                                    success: false,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                ],
                                if (showEmail) ...[
                                  TextFormField(
                                    controller: _email,
                                    enabled: !_loading,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: showPassword
                                        ? TextInputAction.next
                                        : TextInputAction.done,
                                    autofillHints: const [AutofillHints.email],
                                    onChanged: (_) {
                                      _flow.clearError();
                                    },
                                    decoration: const InputDecoration(
                                      labelText: 'Email',
                                      hintText: 'ten@email.com',
                                      prefixIcon: Icon(Icons.email_outlined),
                                    ),
                                    validator: validateAuthEmail,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                ],
                                if (showCode) ...[
                                  TextFormField(
                                    controller: _code,
                                    enabled: !_loading,
                                    keyboardType: TextInputType.number,
                                    textInputAction: TextInputAction.done,
                                    onChanged: (_) {
                                      _flow.clearError();
                                    },
                                    decoration: const InputDecoration(
                                      labelText: 'Mã xác minh',
                                      prefixIcon: Icon(
                                        Icons.verified_user_outlined,
                                      ),
                                    ),
                                    validator: validateVerificationCode,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                ],
                                if (showPassword) ...[
                                  TextFormField(
                                    controller: _password,
                                    focusNode: _passwordFocusNode,
                                    enabled: !_loading,
                                    obscureText: !_showPassword,
                                    autofillHints: _page == AuthPage.signIn
                                        ? const [AutofillHints.password]
                                        : const [AutofillHints.newPassword],
                                    textInputAction: _page == AuthPage.signIn
                                        ? TextInputAction.done
                                        : TextInputAction.next,
                                    onChanged: (_) {
                                      _flow.clearError();
                                    },
                                    decoration: InputDecoration(
                                      labelText: _page == AuthPage.signIn
                                          ? 'Mật khẩu'
                                          : 'Mật khẩu mới',
                                      prefixIcon: const Icon(
                                        Icons.lock_outline,
                                      ),
                                      suffixIcon: IconButton(
                                        tooltip: _showPassword
                                            ? 'Ẩn mật khẩu'
                                            : 'Hiện mật khẩu',
                                        onPressed: () => setState(
                                          () => _showPassword = !_showPassword,
                                        ),
                                        icon: Icon(
                                          _showPassword
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                        ),
                                      ),
                                    ),
                                    validator: _page == AuthPage.signIn
                                        ? validateRequiredPassword
                                        : validateNewPassword,
                                  ),
                                  if (_page != AuthPage.signIn) ...[
                                    const SizedBox(height: AppSpacing.md),
                                    TextFormField(
                                      controller: _confirmPassword,
                                      enabled: !_loading,
                                      obscureText: !_showPassword,
                                      textInputAction: TextInputAction.done,
                                      decoration: const InputDecoration(
                                        labelText: 'Xác nhận mật khẩu',
                                        prefixIcon: Icon(Icons.lock_outline),
                                      ),
                                      validator: (value) =>
                                          value != _password.text
                                          ? 'Mật khẩu xác nhận chưa khớp.'
                                          : null,
                                    ),
                                  ],
                                  const SizedBox(height: AppSpacing.md),
                                ],
                                if (showProfile) ...[
                                  TextFormField(
                                    controller: _fullName,
                                    enabled: !_loading,
                                    textInputAction: TextInputAction.next,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: const InputDecoration(
                                      labelText: 'Họ và tên',
                                      hintText: 'Ví dụ: Nguyễn Văn An',
                                      prefixIcon: Icon(Icons.badge_outlined),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  TextFormField(
                                    controller: _userName,
                                    enabled: !_loading,
                                    textInputAction: TextInputAction.done,
                                    decoration: const InputDecoration(
                                      labelText: 'Tên hiển thị / Biệt danh',
                                      hintText: 'Ví dụ: an_nguyen',
                                      prefixIcon: Icon(Icons.person_outline),
                                      helperText:
                                          'Tên hiển thị trong nhóm gia đình',
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                ],
                                AppButton(
                                  label: _buttonLabel,
                                  onPressed: _loading ? null : _submit,
                                  isLoading: _loading,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                if (_page == AuthPage.register &&
                                    _step == 3) ...[
                                  TextButton(
                                    onPressed: _loading
                                        ? null
                                        : () {
                                            if (mounted) {
                                              Navigator.of(context).pop(true);
                                            }
                                          },
                                    child: const Text(
                                      'Bỏ qua bước này, để sau',
                                    ),
                                  ),
                                ] else if (_page == AuthPage.signIn) ...[
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: _loading
                                          ? null
                                          : () => _openPage(AuthPage.reset),
                                      child: const Text('Quên mật khẩu?'),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _loading
                                        ? null
                                        : () => _openPage(AuthPage.register),
                                    child: const Text(
                                      'Chưa có tài khoản? Đăng ký',
                                    ),
                                  ),
                                ] else ...[
                                  if (_step > 0 &&
                                      !(_page == AuthPage.register &&
                                          _step == 3))
                                    TextButton(
                                      onPressed: _loading
                                          ? null
                                          : _flow.stepBack,
                                      child: const Text('Quay lại bước trước'),
                                    ),
                                  if ((_page == AuthPage.register ||
                                          _page == AuthPage.reset) &&
                                      _step == 0)
                                    TextButton(
                                      onPressed: _loading ? null : _handleBack,
                                      child: const Text('Quay lại đăng nhập'),
                                    ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageBanner extends StatelessWidget {
  const _MessageBanner({required this.message, required this.success});
  final String message;
  final bool success;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: AppSpacing.md),
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: success ? AppColors.successContainer : AppColors.dangerContainer,
      borderRadius: BorderRadius.circular(AppRadii.md),
      border: Border.all(color: success ? AppColors.success : AppColors.danger),
    ),
    child: Text(
      message,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: success ? AppColors.onPrimaryContainer : AppColors.danger,
      ),
    ),
  );
}
