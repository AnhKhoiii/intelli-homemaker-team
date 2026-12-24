import '../domain/family_group_member.dart';
import '../domain/family_space.dart';
import 'family_repository.dart';

class MockFamilyRepository implements FamilyRepository {
  MockFamilyRepository({List<FamilySpace>? initialSpaces})
    : _spaces = List<FamilySpace>.from(
        initialSpaces ?? _defaultDemoSpaces,
      ) {
    for (final space in _spaces) {
      _members[space.id] = [
        FamilyGroupMember(
          id: 'member_leader_${space.id}',
          groupId: space.id,
          appUserId: 1,
          name: 'Trưởng nhóm',
          isLeader: true,
          joinedAt: DateTime.now(),
        ),
      ];
    }
  }

  static const List<FamilySpace> _defaultDemoSpaces = [
    FamilySpace(
      id: '018dc3f0-0000-7000-8000-000000000001',
      name: 'Gia đình Minh Châu',
      isLeader: true,
    ),
    FamilySpace(
      id: '018dc3f0-0000-7000-8000-000000000002',
      name: 'Nhà ông bà',
      isLeader: false,
    ),
  ];

  final List<FamilySpace> _spaces;
  final Map<String, List<FamilyGroupMember>> _members = {};
  int _nextId = 100;

  @override
  Future<List<FamilySpace>> listSpaces() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return List.unmodifiable(_spaces);
  }

  @override
  Future<FamilySpace> getSpace(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 30));
    return _spaces.firstWhere(
      (s) => s.id == id,
      orElse: () => throw Exception('Nhóm không tồn tại.'),
    );
  }

  @override
  Future<FamilySpace> createSpace(String name) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Tên nhóm không được để trống.');
    }
    final id =
        '018dc3f0-0000-7000-8000-${(_nextId++).toString().padLeft(12, '0')}';
    final space = FamilySpace(
      id: id,
      name: trimmed,
      isLeader: true,
      createdAt: DateTime.now(),
    );
    _spaces.add(space);
    _members[id] = [
      FamilyGroupMember(
        id: 'member_leader_$id',
        groupId: id,
        appUserId: 1,
        name: 'Trưởng nhóm',
        isLeader: true,
        joinedAt: DateTime.now(),
      ),
    ];
    return space;
  }

  @override
  Future<FamilySpace> renameSpace(String id, String newName) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final index = _spaces.indexWhere((s) => s.id == id);
    if (index == -1) throw Exception('Nhóm không tồn tại.');
    final updated = _spaces[index].copyWith(name: newName.trim());
    _spaces[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteSpace(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _spaces.removeWhere((s) => s.id == id);
    _members.remove(id);
  }

  @override
  Future<List<FamilyGroupMember>> listMembers(String groupId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return List.unmodifiable(_members[groupId] ?? []);
  }

  @override
  Future<FamilyGroupMember> addMemberByEmail(
    String groupId,
    String email,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final memberId = 'member_${_nextId++}';
    final member = FamilyGroupMember(
      id: memberId,
      groupId: groupId,
      appUserId: _nextId,
      name: email.split('@').first,
      isLeader: false,
      joinedAt: DateTime.now(),
    );
    _members.putIfAbsent(groupId, () => []).add(member);
    return member;
  }

  @override
  Future<void> removeMember(String groupId, int appUserId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _members[groupId]?.removeWhere((m) => m.appUserId == appUserId);
  }
}
