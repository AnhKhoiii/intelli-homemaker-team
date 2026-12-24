import '../data/admin_repositories.dart';
import '../domain/admin_item.dart';
import 'admin_image_service.dart';
import 'admin_list_controller.dart';

class AdminCategoriesController extends AdminListController {
  AdminCategoriesController({
    required this.repository,
    required this.images,
    this.onCategoriesChanged,
  });

  final AdminCategoryRepository repository;
  final AdminImageService images;

  /// Gọi sau khi sửa hoặc xóa danh mục, vì tên danh mục hiện ở danh sách
  /// thực phẩm. Do nơi nối phụ thuộc truyền vào.
  Future<void> Function()? onCategoriesChanged;

  @override
  Future<List<AdminItem>> fetch() => repository.list();

  Future<void> add(CategoryDraft draft) => runGuarded(() async {
    final id = await repository.create(draft);
    try {
      await images.save(AdminImageKind.category, id, draft.imageBytes);
    } finally {
      images.invalidate(AdminImageKind.category, id);
      await refresh();
    }
  });

  Future<void> update(AdminItem item, CategoryDraft draft) {
    final id = item.id;
    if (id == null) return Future.value();
    return runGuarded(() async {
      await repository.update(id, draft);
      try {
        if (draft.removeImage) {
          await images.remove(AdminImageKind.category, id);
        }
        await images.save(AdminImageKind.category, id, draft.imageBytes);
      } finally {
        images.invalidate(AdminImageKind.category, id);
        await refresh();
        await onCategoriesChanged?.call();
      }
    });
  }

  @override
  Future<void> remove(AdminItem item) {
    final id = item.id;
    if (id == null) return Future.value();
    return runGuarded(() async {
      await repository.delete(id);
      images.invalidate(AdminImageKind.category, id);
      await refresh();
      await onCategoriesChanged?.call();
    });
  }
}
