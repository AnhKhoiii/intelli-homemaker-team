import '../domain/family_member.dart';
import '../domain/family_member_draft.dart';
import '../domain/profile.dart';
import 'settings_repository.dart';

class MockSettingsRepository implements SettingsRepository {
  MockSettingsRepository({
    Profile? profile,
    List<FamilyMember>? initialMembers,
  }) {
    _profile =
        profile ??
        const Profile(
          name: 'Minh Châu',
          avatarText: 'MC',
          familyRole: 'Mẹ',
          systemRole: 'Admin',
        );

    _members =
        initialMembers ??
        [
          const FamilyMember(
            id: 'member_1',
            name: 'Minh Châu',
            avatarText: 'MC',
            familyRole: 'Mẹ',
            systemRole: 'Admin',
            isCurrentUser: true,
          ),
          const FamilyMember(
            id: 'member_2',
            name: 'Lan Chi',
            avatarText: 'LC',
            familyRole: 'Con gái',
            systemRole: 'Thành viên',
            isCurrentUser: false,
          ),
          const FamilyMember(
            id: 'member_3',
            name: 'Hoàng Nam',
            avatarText: 'HN',
            familyRole: 'Con trai',
            systemRole: 'Thành viên',
            isCurrentUser: false,
          ),
        ];
  }

  late Profile _profile;
  late final List<FamilyMember> _members;
  int _memberCounter = 100;

  @override
  Future<Profile> getProfile() async => _profile;

  @override
  Future<List<FamilyMember>> getFamilyMembers() async =>
      List.unmodifiable(_members);

  @override
  Future<FamilyMember> addFamilyMember(FamilyMemberDraft draft) async {
    final normalized = draft.normalized();
    final initials = normalized.username.trim().isNotEmpty
        ? (normalized.username.trim().length >= 2
              ? normalized.username.trim().substring(0, 2).toUpperCase()
              : normalized.username.trim().toUpperCase())
        : 'MB';

    final member = FamilyMember(
      id: 'member_${_memberCounter++}',
      name: normalized.username,
      avatarText: initials,
      familyRole: normalized.familyRole,
      systemRole: normalized.systemRole,
      isCurrentUser: false,
    );
    _members.add(member);
    return member;
  }

  @override
  Future<FamilyMember> updateFamilyMember(FamilyMember member) async {
    final index = _members.indexWhere((m) => m.id == member.id);
    if (index == -1) {
      throw StateError('Family member with id ${member.id} not found');
    }
    _members[index] = member;
    return member;
  }

  @override
  Future<void> removeFamilyMember(String memberId) async {
    final index = _members.indexWhere((m) => m.id == memberId);
    if (index == -1) {
      throw StateError('Family member with id $memberId not found');
    }
    if (_members[index].isCurrentUser) {
      throw StateError('Cannot remove current user');
    }
    _members.removeAt(index);
  }
}
