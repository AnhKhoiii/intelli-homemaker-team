import 'package:flutter/foundation.dart';
import '../data/family_repository.dart';
import '../data/mock_family_repository.dart';
import '../domain/family_group_member.dart';
import '../domain/family_space.dart';

class FamilySpacesController extends ChangeNotifier {
  FamilySpacesController({FamilyRepository? repository})
    : _repository = repository ?? MockFamilyRepository();

  final FamilyRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;
  List<FamilySpace> _spaces = [];
  String? _selectedId;

  bool _isLoadingMembers = false;
  String? _membersErrorMessage;
  List<FamilyGroupMember> _members = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<FamilySpace> get spaces => List.unmodifiable(_spaces);
  String? get selectedSpaceId => _selectedId;

  FamilySpace? get selectedSpace {
    if (_spaces.isEmpty) return null;
    return _spaces.firstWhere(
      (space) => space.id == _selectedId,
      orElse: () => _spaces.first,
    );
  }

  bool get isLoadingMembers => _isLoadingMembers;
  String? get membersErrorMessage => _membersErrorMessage;
  List<FamilyGroupMember> get members => List.unmodifiable(_members);

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _spaces = await _repository.listSpaces();
      _errorMessage = null;

      if (_spaces.isNotEmpty) {
        if (_selectedId == null || !_spaces.any((s) => s.id == _selectedId)) {
          _selectedId = _spaces.first.id;
        }
        await _loadMembersInternal(_selectedId!);
      } else {
        _selectedId = null;
        _members = [];
      }
    } catch (e) {
      _errorMessage = 'Không thể tải danh sách gia đình: $e';
      _spaces = [];
      _selectedId = null;
      _members = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> select(String id) async {
    if (!_spaces.any((space) => space.id == id)) return;
    _selectedId = id;
    notifyListeners();
    await loadMembers(id);
  }

  Future<FamilySpace> createSpace(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Tên gia đình không được để trống.');
    }
    try {
      final created = await _repository.createSpace(trimmed);
      _spaces = [..._spaces, created];
      _selectedId = created.id;
      notifyListeners();
      await loadMembers(created.id);
      return created;
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  // Backward compatibility alias for legacy callers
  Future<FamilySpace> add(String name) => createSpace(name);

  Future<FamilySpace> renameSpace(String id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Tên gia đình không được để trống.');
    }
    try {
      final updated = await _repository.renameSpace(id, trimmed);
      final index = _spaces.indexWhere((s) => s.id == id);
      if (index != -1) {
        final list = List<FamilySpace>.from(_spaces);
        list[index] = updated;
        _spaces = list;
        notifyListeners();
      }
      return updated;
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteSpace(String id) async {
    try {
      await _repository.deleteSpace(id);
      _spaces = _spaces.where((s) => s.id != id).toList();
      if (_selectedId == id) {
        _selectedId = _spaces.isNotEmpty ? _spaces.first.id : null;
      }
      notifyListeners();
      if (_selectedId != null) {
        await loadMembers(_selectedId!);
      } else {
        _members = [];
        notifyListeners();
      }
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<void> loadMembers(String groupId) async {
    _isLoadingMembers = true;
    _membersErrorMessage = null;
    notifyListeners();

    try {
      await _loadMembersInternal(groupId);
    } catch (e) {
      _membersErrorMessage = 'Không thể tải danh sách thành viên: $e';
      _members = [];
    } finally {
      _isLoadingMembers = false;
      notifyListeners();
    }
  }

  Future<void> _loadMembersInternal(String groupId) async {
    _members = await _repository.listMembers(groupId);
    _membersErrorMessage = null;
  }

  Future<FamilyGroupMember> addMemberByEmail(
    String groupId,
    String email,
  ) async {
    try {
      final member = await _repository.addMemberByEmail(groupId, email);
      _members = [..._members, member];
      notifyListeners();
      return member;
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }

  Future<void> removeMember(String groupId, int appUserId) async {
    try {
      await _repository.removeMember(groupId, appUserId);
      _members = _members.where((m) => m.appUserId != appUserId).toList();
      notifyListeners();
    } catch (e) {
      notifyListeners();
      rethrow;
    }
  }
}
