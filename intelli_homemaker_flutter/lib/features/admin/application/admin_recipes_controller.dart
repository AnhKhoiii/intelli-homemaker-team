import '../data/admin_repositories.dart';
import '../domain/admin_item.dart';
import 'admin_list_controller.dart';

class AdminRecipesController extends AdminListController {
  AdminRecipesController({required this.repository});

  final AdminRecipeRepository repository;

  @override
  Future<List<AdminItem>> fetch() => repository.list();

  Future<void> add(RecipeDraft draft) => runGuarded(() async {
    await repository.add(draft);
    await refresh();
  });

  Future<void> update(AdminItem item, RecipeDraft draft) {
    final id = item.id;
    if (id == null) return Future.value();
    return runGuarded(() async {
      await repository.update(id, draft);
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
}
