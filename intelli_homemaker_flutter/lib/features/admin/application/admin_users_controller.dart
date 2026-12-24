import '../data/admin_repositories.dart';
import '../domain/admin_item.dart';
import 'admin_list_controller.dart';

class AdminUsersController extends AdminListController {
  AdminUsersController({required this.repository});

  final AdminUserRepository repository;

  int get activeCount => items.where((item) => item.active).length;

  @override
  Future<List<AdminItem>> fetch() => repository.list();

  Future<void> add(UserDraft draft) => runGuarded(() async {
    await repository.add(draft);
    await refresh();
  });

  /// Chỉ vai trò đổi được; tên và email do tài khoản tự quản.
  Future<void> updateRole(AdminItem item, {required bool isAdmin}) {
    final id = item.id;
    if (id == null) return Future.value();
    return runGuarded(() async {
      await repository.setAdmin(id, isAdmin);
      await refresh();
    });
  }

  @override
  Future<void> remove(AdminItem item) {
    final id = item.id;
    if (id == null) return Future.value();
    return runGuarded(() async {
      await repository.delete(id);
      await refresh();
    });
  }

  /// Khóa hoặc mở khóa tài khoản.
  @override
  Future<void> toggle(AdminItem item) {
    final id = item.id;
    if (id == null) return super.toggle(item);
    return runGuarded(() async {
      await repository.setBlocked(id, item.active);
      await refresh();
    });
  }
}
