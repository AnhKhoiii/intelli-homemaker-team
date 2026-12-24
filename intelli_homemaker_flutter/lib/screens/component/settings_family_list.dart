import 'package:flutter/material.dart';
import '../../shared/theme/app_colors.dart';

class FamilyMemberData {
  final String id;
  final String name;
  final String avatarText;
  final String familyRole;
  final String systemRole;
  final bool isMe;

  FamilyMemberData({
    required this.id,
    required this.name,
    required this.avatarText,
    required this.familyRole,
    required this.systemRole,
    this.isMe = false,
  });
}

class FamilyMemberList extends StatelessWidget {
  final List<FamilyMemberData> members;
  final Function(FamilyMemberData) onSettingsTap;

  const FamilyMemberList({
    super.key,
    required this.members,
    required this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withOpacity(0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: members.length,
        separatorBuilder: (context, index) =>
            const Divider(height: 1, color: AppColors.outline),
        itemBuilder: (context, index) {
          final member = members[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primary,
              child: Text(
                member.avatarText,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            title: Row(
              children: [
                Text(
                  member.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (member.isMe)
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
              '${member.familyRole} · ${member.systemRole}',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            trailing: IconButton(
              onPressed: () => onSettingsTap(member),
              icon: const Icon(Icons.settings_outlined, size: 20),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.background,
                foregroundColor: AppColors.textSecondary,
              ),
            ),
          );
        },
      ),
    );
  }
}
