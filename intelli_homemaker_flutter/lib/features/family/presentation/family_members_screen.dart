import 'package:flutter/material.dart';

import '../../settings/application/settings_controller.dart';
import '../../settings/domain/family_member.dart';
import '../../settings/presentation/widgets/family_member_form.dart';
import '../../settings/presentation/widgets/family_member_list.dart';
import '../application/family_spaces_controller.dart';
import '../domain/family_group_member.dart';
import '../../../screens/component/share_delete_dialog.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/widgets/user_avatar.dart';

class FamilyMembersScreen extends StatelessWidget {
  const FamilyMembersScreen({
    super.key,
    required this.settingsController,
    this.familySpacesController,
  });

  final SettingsController settingsController;
  final FamilySpacesController? familySpacesController;

  void _openAddMember(BuildContext context) {
    final spacesCtrl = familySpacesController;
    if (spacesCtrl != null && spacesCtrl.selectedSpace != null) {
      _openAddMemberByEmail(context, spacesCtrl, spacesCtrl.selectedSpace!.id);
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => FamilyMemberForm(
        onClose: () => Navigator.pop(sheetContext),
        onSave: (draft) async {
          await settingsController.addMember(draft);
          if (sheetContext.mounted) Navigator.pop(sheetContext);
        },
      ),
    );
  }

  void _openAddMemberByEmail(
    BuildContext context,
    FamilySpacesController spacesCtrl,
    String groupId,
  ) {
    final emailController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Thêm thành viên vào nhóm'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Nhập email của người dùng để thêm vào không gian gia đình hiện tại.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailController,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email thành viên',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Vui lòng nhập email.';
                  }
                  if (!val.contains('@') || !val.contains('.')) {
                    return 'Email không hợp lệ.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final email = emailController.text.trim();
              Navigator.pop(dialogContext);
              try {
                await spacesCtrl.addMemberByEmail(groupId, email);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Đã thêm $email vào nhóm.')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Không thể thêm thành viên: $e')),
                  );
                }
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteServerMember(
    BuildContext context,
    FamilySpacesController spacesCtrl,
    String groupId,
    FamilyGroupMember member,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => DeleteConfirmDialog(
        itemName: member.displayName,
        message:
            'Bạn có chắc chắn muốn xóa "${member.displayName}" khỏi nhóm gia đình không?',
        onCancel: () => Navigator.pop(dialogContext),
        onConfirm: () async {
          Navigator.pop(dialogContext);
          try {
            await spacesCtrl.removeMember(groupId, member.appUserId);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã xóa thành viên khỏi nhóm.')),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Không thể xóa thành viên: $e')),
              );
            }
          }
        },
      ),
    );
  }

  void _openMemberSettings(BuildContext context, FamilyMember member) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => FamilyMemberForm(
        initialMember: member,
        onClose: () => Navigator.pop(sheetContext),
        onSave: (draft) async {
          await settingsController.updateMember(
            member.copyWith(
              familyRole: draft.familyRole,
              systemRole: draft.systemRole,
            ),
          );
          if (sheetContext.mounted) Navigator.pop(sheetContext);
        },
        onDelete: member.isCurrentUser
            ? null
            : () {
                Navigator.pop(sheetContext);
                _confirmDelete(context, member);
              },
      ),
    );
  }

  void _confirmDelete(BuildContext context, FamilyMember member) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => DeleteConfirmDialog(
        itemName: member.name,
        message:
            'Bạn có chắc chắn muốn xóa "${member.name}" khỏi gia đình không?',
        onCancel: () => Navigator.pop(dialogContext),
        onConfirm: () async {
          Navigator.pop(dialogContext);
          try {
            await settingsController.removeMember(member.id);
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Không thể xóa thành viên.')),
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spacesCtrl = familySpacesController;
    if (spacesCtrl != null && spacesCtrl.selectedSpace != null) {
      return _buildServerMembersScaffold(context, spacesCtrl);
    }
    return _buildMockMembersScaffold(context);
  }

  Widget _buildServerMembersScaffold(
    BuildContext context,
    FamilySpacesController spacesCtrl,
  ) {
    final space = spacesCtrl.selectedSpace!;
    return Scaffold(
      appBar: AppBar(
        title: Text('Thành viên: ${space.name}'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddMember(context),
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text('Thêm thành viên'),
      ),
      body: ListenableBuilder(
        listenable: spacesCtrl,
        builder: (context, _) {
          if (spacesCtrl.isLoadingMembers && spacesCtrl.members.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (spacesCtrl.membersErrorMessage != null &&
              spacesCtrl.members.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.danger),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      spacesCtrl.membersErrorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: () => spacesCtrl.loadMembers(space.id),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            );
          }

          final members = spacesCtrl.members;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                '${members.length} thành viên',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (members.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(
                    child: Text(
                      'Chưa có thành viên nào trong nhóm.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                for (final member in members)
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ListTile(
                      leading: UserAvatar(
                        appUserId: member.appUserId,
                        radius: 20,
                        backgroundColor: member.isLeader
                            ? AppColors.primaryContainer
                            : AppColors.outline.withAlpha(50),
                        foregroundColor: member.isLeader
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fallbackIcon: member.isLeader
                            ? Icons.star_border_rounded
                            : Icons.person_outline,
                      ),
                      title: Text(member.displayName),
                      subtitle: Text(
                        member.isLeader ? 'Trưởng nhóm' : 'Thành viên',
                        style: TextStyle(
                          color: member.isLeader
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: member.isLeader
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Xóa khỏi nhóm',
                        icon: const Icon(
                          Icons.remove_circle_outline,
                          color: AppColors.danger,
                        ),
                        onPressed: () => _confirmDeleteServerMember(
                          context,
                          spacesCtrl,
                          space.id,
                          member,
                        ),
                      ),
                    ),
                  ),
              const SizedBox(height: 88),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMockMembersScaffold(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thành viên gia đình')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddMember(context),
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text('Thêm thành viên'),
      ),
      body: ListenableBuilder(
        listenable: settingsController,
        builder: (context, _) {
          if (settingsController.isLoading &&
              settingsController.familyMembers.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (settingsController.errorMessage != null &&
              settingsController.familyMembers.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.danger),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      settingsController.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: settingsController.retry,
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                '${settingsController.familyMembers.length} thành viên',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              FamilyMemberList(
                members: settingsController.familyMembers,
                onSettingsTap: (member) => _openMemberSettings(context, member),
              ),
              const SizedBox(height: 88),
            ],
          );
        },
      ),
    );
  }
}
