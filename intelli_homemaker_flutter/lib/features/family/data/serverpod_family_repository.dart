import 'package:intelli_homemaker_client/intelli_homemaker_client.dart';
import '../../../client.dart' as app_client;
import '../domain/family_group_member.dart';
import '../domain/family_space.dart';
import 'family_repository.dart';

class ServerpodFamilyRepository implements FamilyRepository {
  ServerpodFamilyRepository({this.client});

  final Client? client;
  Client get _client => client ?? app_client.client;

  @override
  Future<List<FamilySpace>> listSpaces() async {
    final groups = await _client.familyGroup.listMine();
    return groups.map(_mapSpace).toList();
  }

  @override
  Future<FamilySpace> getSpace(String id) async {
    final group = await _client.familyGroup.getById(UuidValue.fromString(id));
    return _mapSpace(group);
  }

  @override
  Future<FamilySpace> createSpace(String name) async {
    final group = await _client.familyGroup.create(name.trim());
    return _mapSpace(group);
  }

  @override
  Future<FamilySpace> renameSpace(String id, String newName) async {
    final group = await _client.familyGroup.rename(
      UuidValue.fromString(id),
      newName.trim(),
    );
    return _mapSpace(group);
  }

  @override
  Future<void> deleteSpace(String id) async {
    await _client.familyGroup.delete(UuidValue.fromString(id));
  }

  @override
  Future<List<FamilyGroupMember>> listMembers(String groupId) async {
    final group = await _client.familyGroup.getById(
      UuidValue.fromString(groupId),
    );
    final members = await _client.familyGroup.listMembers(
      UuidValue.fromString(groupId),
    );
    return members
        .map((m) => _mapMember(m, leaderId: group.createById))
        .toList();
  }

  @override
  Future<FamilyGroupMember> addMemberByEmail(
    String groupId,
    String email,
  ) async {
    final group = await _client.familyGroup.getById(
      UuidValue.fromString(groupId),
    );
    final member = await _client.familyGroup.addMemberByEmail(
      UuidValue.fromString(groupId),
      email.trim(),
    );
    return _mapMember(member, leaderId: group.createById);
  }

  @override
  Future<void> removeMember(String groupId, int appUserId) async {
    await _client.familyGroup.removeMember(
      UuidValue.fromString(groupId),
      appUserId,
    );
  }

  FamilySpace _mapSpace(FamilyGroup group) {
    return FamilySpace(
      id: group.id!.uuid,
      name: group.name ?? '',
      createById: group.createById,
      createdAt: group.createdAt,
    );
  }

  FamilyGroupMember _mapMember(FamilyGroupAppUser member, {int? leaderId}) {
    final isLeader = leaderId != null && member.appUserId == leaderId;
    return FamilyGroupMember(
      id: member.id?.uuid ?? member.appUserId.toString(),
      groupId: member.familyGroupId.uuid,
      appUserId: member.appUserId,
      name: member.displayName ?? member.userName,
      email: member.email,
      isLeader: isLeader,
      joinedAt: member.createdAt,
    );
  }
}
