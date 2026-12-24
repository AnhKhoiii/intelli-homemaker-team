import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../domain/family_member.dart';
import '../../domain/family_member_draft.dart';

class FamilyMemberForm extends StatefulWidget {
  const FamilyMemberForm({
    super.key,
    this.initialMember,
    required this.onClose,
    required this.onSave,
    this.onDelete,
  });

  final FamilyMember? initialMember;
  final VoidCallback onClose;
  final Future<void> Function(FamilyMemberDraft draft) onSave;
  final VoidCallback? onDelete;

  @override
  State<FamilyMemberForm> createState() => _FamilyMemberFormState();
}

class _FamilyMemberFormState extends State<FamilyMemberForm> {
  late TextEditingController _usernameController;
  late String _familyRole;
  late String _systemRole;
  bool _isSubmitting = false;
  String? _errorMessage;

  final List<String> _familyRoles = [
    'Mother',
    'Father',
    'Son',
    'Daughter',
    'Grandparent',
    'Mẹ',
    'Bố',
    'Con trai',
    'Con gái',
    'Ông bà',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final member = widget.initialMember;
    _usernameController = TextEditingController(text: member?.name ?? '');
    _familyRole = member?.familyRole ?? 'Son';
    if (!_familyRoles.contains(_familyRole)) {
      _familyRoles.insert(0, _familyRole);
    }
    _systemRole = member?.systemRole ?? 'Member';
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final username = _usernameController.text.trim();
    if (username.isEmpty) {
      setState(() => _errorMessage = 'Vui lòng nhập tên người dùng');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final draft = FamilyMemberDraft(
        username: username,
        familyRole: _familyRole,
        systemRole: _systemRole,
      );
      await widget.onSave(draft);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = 'Không thể lưu thành viên: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.initialMember == null;
    final isCurrentUser = widget.initialMember?.isCurrentUser ?? false;
    final canDelete = !isNew && !isCurrentUser && widget.onDelete != null;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isNew ? 'Add Family Member' : 'Update Member',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceVariant,
                    ),
                  ),
                ],
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.dangerContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 18,
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const Text(
                'Tên người dùng',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _usernameController,
                enabled: isNew,
                decoration: InputDecoration(
                  hintText: 'Nhập tên hoặc username',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: isNew
                      ? AppColors.surface
                      : AppColors.surfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Vai trò gia đình',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _familyRole,
                items: _familyRoles
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _familyRole = val);
                  }
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Vai trò hệ thống',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: ['Member', 'Admin'].map((role) {
                    final isActive = _systemRole == role;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _systemRole = role),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.surface
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: isActive
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 2,
                                    ),
                                  ]
                                : [],
                          ),
                          child: Text(
                            role,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isActive
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : Text(isNew ? 'Thêm thành viên' : 'Lưu thay đổi'),
                ),
              ),
              if (canDelete) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: widget.onDelete,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: BorderSide.none,
                      backgroundColor: AppColors.dangerContainer.withValues(
                        alpha: 0.5,
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Remove member'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
