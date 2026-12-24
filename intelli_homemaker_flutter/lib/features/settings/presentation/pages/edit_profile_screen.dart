import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../client.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../../../shared/utils/app_image_cache.dart';
import '../../../../shared/utils/app_image_picker.dart';
import '../../../../shared/widgets/app_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, this.onProfileUpdated});

  final VoidCallback? onProfileUpdated;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _userNameController = TextEditingController();
  final _emailController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  String? _successMessage;

  Uint8List? _avatarBytes;
  bool _avatarChanged = false;
  bool _avatarRemoved = false;

  final Color _avatarBgColor = const Color(0xFF75B82A);

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _userNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    if (!isClientReady) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final profile = await client.userProfile.get();
      Uint8List? avatarBytes;
      try {
        final byteData = await client.image.getMyAvatar();
        if (byteData != null) {
          avatarBytes = byteData.buffer.asUint8List(
            byteData.offsetInBytes,
            byteData.lengthInBytes,
          );
          AppImageCache.setMyAvatar(avatarBytes);
        }
      } catch (_) {}

      if (mounted) {
        setState(() {
          _fullNameController.text = profile.fullName ?? '';
          _userNameController.text = profile.userName ?? '';
          _emailController.text = profile.email ?? '';
          _avatarBytes = avatarBytes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Không thể tải thông tin cá nhân. Vui lòng thử lại.';
        });
      }
    }
  }

  String _getAvatarLetters() {
    final fn = _fullNameController.text.trim();
    final un = _userNameController.text.trim();
    final email = _emailController.text.trim();

    final source = fn.isNotEmpty
        ? fn
        : (un.isNotEmpty ? un : (email.isNotEmpty ? email : 'ND'));

    final parts = source.split(' ').where((w) => w.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return source.substring(0, source.length >= 2 ? 2 : 1).toUpperCase();
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSaving) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _successMessage = null;
    });

    final newFullName = _fullNameController.text.trim();
    final newUserName = _userNameController.text.trim();

    try {
      await client.userProfile.changeFullName(
        newFullName.isNotEmpty ? newFullName : null,
      );
      await client.userProfile.changeUserName(
        newUserName.isNotEmpty ? newUserName : null,
      );

      if (_avatarRemoved) {
        try {
          await client.image.deleteUserAvatar();
          AppImageCache.setMyAvatar(null);
        } catch (_) {}
      } else if (_avatarChanged && _avatarBytes != null) {
        try {
          final data = ByteData.view(
            _avatarBytes!.buffer,
            _avatarBytes!.offsetInBytes,
            _avatarBytes!.lengthInBytes,
          );
          await client.image.createUserAvatar(data);
          AppImageCache.setMyAvatar(_avatarBytes);
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Lưu ảnh đại diện thất bại: $e')),
            );
          }
        }
      }

      widget.onProfileUpdated?.call();

      if (mounted) {
        setState(() {
          _isSaving = false;
          _avatarChanged = false;
          _avatarRemoved = false;
          _successMessage = 'Thông tin cá nhân đã được lưu thành công!';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã cập nhật thông tin cá nhân.')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorMessage = 'Không thể lưu thay đổi. Vui lòng thử lại sau.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông tin cá nhân'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Avatar Section
                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 48,
                            backgroundColor: _avatarBgColor,
                            backgroundImage: _avatarBytes != null
                                ? MemoryImage(_avatarBytes!)
                                : null,
                            child: _avatarBytes == null
                                ? Text(
                                    _getAvatarLetters(),
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: AppSpacing.sm,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final bytes = await showImagePickerDialog(
                                    context,
                                    title: 'Chọn ảnh đại diện',
                                  );
                                  if (bytes != null && mounted) {
                                    setState(() {
                                      _avatarBytes = bytes;
                                      _avatarChanged = true;
                                      _avatarRemoved = false;
                                    });
                                  }
                                },
                                icon: const Icon(
                                  Icons.photo_camera_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  _avatarBytes != null
                                      ? 'Đổi ảnh'
                                      : 'Tải ảnh đại diện',
                                ),
                              ),
                              if (_avatarBytes != null)
                                TextButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _avatarBytes = null;
                                      _avatarChanged = true;
                                      _avatarRemoved = true;
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: AppColors.danger,
                                  ),
                                  label: const Text(
                                    'Gỡ ảnh',
                                    style: TextStyle(color: AppColors.danger),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    if (_successMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.successContainer,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          border: Border.all(color: AppColors.success),
                        ),
                        child: Text(
                          _successMessage!,
                          style: const TextStyle(
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],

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
                          style: const TextStyle(color: AppColors.danger),
                        ),
                      ),
                    ],

                    // Input fields
                    TextFormField(
                      controller: _fullNameController,
                      enabled: !_isSaving,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Họ và tên',
                        hintText: 'Nhập họ và tên của bạn',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    TextFormField(
                      controller: _userNameController,
                      enabled: !_isSaving,
                      decoration: const InputDecoration(
                        labelText: 'Tên hiển thị / Biệt danh',
                        hintText: 'Tên xuất hiện trong gia đình',
                        prefixIcon: Icon(Icons.person_outline),
                        helperText:
                            'Tên này giúp các thành viên gia đình dễ nhận ra bạn',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    TextFormField(
                      controller: _emailController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Email tài khoản (không thể đổi)',
                        prefixIcon: Icon(Icons.email_outlined),
                        helperText: 'Email gắn với phiên đăng nhập hệ thống',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    AppButton(
                      label: 'Lưu thay đổi',
                      onPressed: _isSaving ? null : _saveProfile,
                      isLoading: _isSaving,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
