import '../domain/family_member.dart';
import '../domain/family_member_draft.dart';
import '../domain/profile.dart';

abstract interface class SettingsRepository {
  Future<Profile> getProfile();
  Future<List<FamilyMember>> getFamilyMembers();
  Future<FamilyMember> addFamilyMember(FamilyMemberDraft draft);
  Future<FamilyMember> updateFamilyMember(FamilyMember member);
  Future<void> removeFamilyMember(String memberId);
}
