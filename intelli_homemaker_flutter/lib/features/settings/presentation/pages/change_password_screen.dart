import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

import '../../../auth/data/auth_repository.dart';
import '../../data/account_repository.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../../shared/widgets/app_button.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({
    super.key,
    required this.accountRepository,
    required this.authRepository,
  });

  final AccountRepository accountRepository;
  final AuthRepository authRepository;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  int _step = 0; // 0: request OTP, 1: verify & set new password
  bool _isLoading = false;
  bool _obscurePass = true;
  String? _error;
  String? _success;
  UuidValue? _requestId;

  @override
  void initState() {
    super.initState();
    _fetchUserEmail();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchUserEmail() async {
    try {
      final profile = await widget.accountRepository.getProfile();
      if (mounted && profile.email != null) {
        setState(() {
          _emailCtrl.text = profile.email!;
        });
      }
    } catch (_) {}
  }

  Future<void> _handleRequestOtp() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Vui lòng nhập địa chỉ email hợp lệ.');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _success = null;
    });

    try {
      final req = await widget.authRepository.startPasswordReset(email: email);
      if (mounted) {
        setState(() {
          _requestId = req;
          _step = 1;
          _isLoading = false;
          _success = 'Mã xác minh 6 số đã được gửi tới email của bạn.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Không thể gửi mã xác nhận. Vui lòng kiểm tra lại email.';
        });
      }
    }
  }

  Future<void> _handleConfirmNewPassword() async {
    final code = _codeCtrl.text.trim();
    final newPass = _newPassCtrl.text;
    final confirmPass = _confirmPassCtrl.text;

    if (code.isEmpty) {
      setState(() => _error = 'Vui lòng nhập mã xác minh.');
      return;
    }
    if (newPass.length < 8) {
      setState(() => _error = 'Mật khẩu mới phải có ít nhất 8 ký tự.');
      return;
    }
    if (newPass != confirmPass) {
      setState(() => _error = 'Mật khẩu xác nhận không khớp.');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _success = null;
    });

    try {
      final token = await widget.authRepository.verifyPasswordResetCode(
        requestId: _requestId!,
        code: code,
      );
      await widget.authRepository.finishPasswordReset(
        token: token,
        newPassword: newPass,
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
          _success =
              'Đổi mật khẩu thành công! Bạn có thể sử dụng mật khẩu mới.';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đổi mật khẩu thành công!')),
        );
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted) Navigator.pop(context);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Mã xác minh không chính xác hoặc đã hết hạn.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đổi mật khẩu'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shield_outlined,
                        color: AppColors.primary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _step == 0
                                ? 'Bước 1: Nhận mã OTP'
                                : 'Bước 2: Đặt mật khẩu mới',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _step == 0
                                ? 'Mã xác nhận bảo mật sẽ được gửi về hộp thư email của bạn.'
                                : 'Nhập mã 6 số từ email và thiết lập mật khẩu mới.',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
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

            if (_success != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.successContainer,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: AppColors.success),
                ),
                child: Text(
                  _success!,
                  style: const TextStyle(color: AppColors.onPrimaryContainer),
                ),
              ),
            ],

            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.dangerContainer,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: AppColors.danger),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
            ],

            if (_step == 0) ...[
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                enabled: !_isLoading,
                decoration: const InputDecoration(
                  labelText: 'Email tài khoản',
                  hintText: 'ten@email.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Gửi mã xác nhận OTP',
                onPressed: _isLoading ? null : _handleRequestOtp,
                isLoading: _isLoading,
              ),
            ] else ...[
              TextField(
                controller: _codeCtrl,
                keyboardType: TextInputType.number,
                enabled: !_isLoading,
                decoration: const InputDecoration(
                  labelText: 'Mã xác minh (OTP)',
                  hintText: 'Nhập mã 6 số',
                  prefixIcon: Icon(Icons.verified_user_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _newPassCtrl,
                obscureText: _obscurePass,
                enabled: !_isLoading,
                decoration: InputDecoration(
                  labelText: 'Mật khẩu mới (tối thiểu 8 ký tự)',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePass ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePass = !_obscurePass),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _confirmPassCtrl,
                obscureText: _obscurePass,
                enabled: !_isLoading,
                decoration: const InputDecoration(
                  labelText: 'Xác nhận mật khẩu mới',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Cập nhật mật khẩu',
                onPressed: _isLoading ? null : _handleConfirmNewPassword,
                isLoading: _isLoading,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () => setState(() {
                        _step = 0;
                        _error = null;
                      }),
                child: const Text('Gửi lại mã xác minh'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
