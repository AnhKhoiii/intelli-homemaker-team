import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../domain/family_member.dart';

class FamilyMemberList extends StatelessWidget {
  const FamilyMemberList({
    super.key,
    required this.members,
    required this.onSettingsTap,
  });

  final List<FamilyMember> members;
  final ValueChanged<FamilyMember> onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < members.length; i++) ...[
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primary,
                child: Text(
                  members[i].avatarText,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              title: Row(
                children: [
                  Text(
                    members[i].name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (members[i].isCurrentUser)
                    const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Text(
                        '(you)',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
              subtitle: Text(
                '${members[i].familyRole} · ${members[i].systemRole}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              trailing: Semantics(
                button: true,
                label: 'Cài đặt thành viên ${members[i].name}',
                child: IconButton(
                  onPressed: () => onSettingsTap(members[i]),
                  tooltip: 'Cài đặt thành viên',
                  icon: const Icon(Icons.settings_outlined, size: 20),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: AppColors.background,
                    foregroundColor: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            if (i < members.length - 1)
              const Divider(height: 1, color: AppColors.outline),
          ],
        ],
      ),
    );
  }
}
