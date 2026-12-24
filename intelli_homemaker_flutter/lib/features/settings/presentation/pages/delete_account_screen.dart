import 'package:flutter/material.dart';

import '../../../../client.dart' show AuthClient;
import '../../data/account_repository.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../../shared/widgets/app_button.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({
    super.key,
    required this.accountRepository,
    required this.authClient,
  });

  final AccountRepository accountRepository;

  final AuthClient authClient;

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _confirmTextCtrl = TextEditingController();
  bool _isAcknowledged = false;
  bool _isDeleting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _confirmTextCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleDeleteAccount() async {
    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });

    try {
      await widget.accountRepository.deleteAccount();
      await widget.authClient.signOutDevice();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tài khoản của bạn đã được xóa vĩnh viễn.'),
          ),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDeleting = false;
          final msg = e.toString().toLowerCase();
          if (msg.contains('trưởng nhóm') ||
              msg.contains('conflict') ||
              msg.contains('owner') ||
              msg.contains('gia đình')) {
            _errorMessage =
                'Không thể xóa tài khoản vì bạn đang là trưởng nhóm của một gia đình. Vui lòng chuyển quyền trưởng nhóm hoặc giải tán nhóm trước khi tiếp tục.';
          } else {
            _errorMessage =
                'Không thể xóa tài khoản lúc này. Vui lòng thử lại sau.';
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Xóa tài khoản'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Danger icon & title
            Center(
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: const BoxDecoration(
                  color: AppColors.dangerContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.danger,
                  size: 56,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Cảnh báo xóa tài khoản vĩnh viễn',
              style: textTheme.titleLarge?.copyWith(
                color: AppColors.danger,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Hành động này sẽ xóa toàn bộ dữ liệu cá nhân, liên kết thành viên và lịch sử hoạt động của bạn. Dữ liệu sau khi xóa sẽ KHÔNG THỂ KHÔI PHỤC.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),

            // Warning points
            Card(
              color: AppColors.dangerContainer.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.md),
                side: const BorderSide(color: AppColors.danger, width: 0.8),
              ),
              child: const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Những điều cần lưu ý:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.danger,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Text(
                      '• Hồ sơ cá nhân và email đăng nhập sẽ bị xóa hoàn toàn.',
                    ),
                    SizedBox(height: 4),
                    Text(
                      '• Bạn sẽ tự động rời khỏi tất cả các không gian gia đình hiện tại.',
                    ),
                    SizedBox(height: 4),
                    Text(
                      '• Nếu bạn đang là TRƯỞNG NHÓM của gia đình, bạn phải chuyển quyền trưởng nhóm hoặc xóa gia đình trước, nếu không hệ thống sẽ từ chối xóa tài khoản.',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.dangerContainer,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: AppColors.danger),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: AppColors.danger, height: 1.3),
                ),
              ),
            ],

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'Tôi hiểu rằng hành động này là vĩnh viễn và không thể đảo ngược.',
                style: TextStyle(fontSize: 13),
              ),
              value: _isAcknowledged,
              onChanged: _isDeleting
                  ? null
                  : (val) => setState(() => _isAcknowledged = val ?? false),
            ),
            const SizedBox(height: AppSpacing.lg),

            AppButton(
              label: 'Xác nhận xóa tài khoản vĩnh viễn',
              backgroundColor: AppColors.danger,
              onPressed: (_isAcknowledged && !_isDeleting)
                  ? _handleDeleteAccount
                  : null,
              isLoading: _isDeleting,
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton(
              onPressed: _isDeleting ? null : () => Navigator.pop(context),
              child: const Text('Hủy bỏ, giữ lại tài khoản'),
            ),
          ],
        ),
      ),
    );
  }
}
