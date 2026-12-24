import 'package:flutter/material.dart';
import '../../shared/theme/app_colors.dart';
import 'settings_family_list.dart';

class MemberForm extends StatefulWidget {
  final FamilyMemberData? initialMember;
  final bool isAdmin;
  final VoidCallback onClose;
  final Function(String username, String familyRole, String systemRole) onSave;
  final VoidCallback? onDelete;

  const MemberForm({
    super.key,
    this.initialMember,
    required this.isAdmin,
    required this.onClose,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<MemberForm> createState() => _MemberFormState();
}

class _MemberFormState extends State<MemberForm> {
  late TextEditingController _usernameController;
  late String _familyRole;
  late String _systemRole;

  final List<String> _familyRoles = [
    'Mother',
    'Father',
    'Son',
    'Daughter',
    'Grandparent',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(
      text: widget.initialMember != null ? 'mock_username' : '',
    );
    _familyRole = widget.initialMember?.familyRole ?? 'Son';
    _systemRole = widget.initialMember?.systemRole ?? 'Member';
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.initialMember == null;
    final canDelete =
        widget.isAdmin && !isNew && !(widget.initialMember?.isMe ?? false);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
            const SizedBox(height: 20),

            const Text(
              'Username',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _usernameController,
              enabled: isNew, // Chỉ cho sửa username khi tạo mới
              decoration: InputDecoration(
                hintText: 'Search by username',
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                filled: true,
                fillColor: isNew ? AppColors.surface : AppColors.surfaceVariant,
              ),
            ),
            const SizedBox(height: 16),

            const Text(
              'Family role',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _familyRole,
              items: _familyRoles
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _familyRole = val);
              },
            ),
            const SizedBox(height: 16),

            const Text(
              'System role',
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
                                    color: Colors.black.withOpacity(0.05),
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

            ElevatedButton(
              onPressed: () {
                if (_usernameController.text.trim().isEmpty) return;
                widget.onSave(
                  _usernameController.text.trim(),
                  _familyRole,
                  _systemRole,
                );
              },
              child: Text(isNew ? 'Add member' : 'Save changes'),
            ),
            if (canDelete) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: widget.onDelete,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: BorderSide.none, // Ghost button
                  backgroundColor: AppColors.dangerContainer.withOpacity(0.5),
                ),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Remove member'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
