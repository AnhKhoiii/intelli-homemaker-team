import '../domain/family_group_member.dart';
import '../domain/family_space.dart';

abstract interface class FamilyRepository {
  Future<List<FamilySpace>> listSpaces();
  Future<FamilySpace> getSpace(String id);
  Future<FamilySpace> createSpace(String name);
  Future<FamilySpace> renameSpace(String id, String newName);
  Future<void> deleteSpace(String id);
  Future<List<FamilyGroupMember>> listMembers(String groupId);
  Future<FamilyGroupMember> addMemberByEmail(String groupId, String email);
  Future<void> removeMember(String groupId, int appUserId);
}
