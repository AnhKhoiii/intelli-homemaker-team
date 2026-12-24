import '../data/admin_repositories.dart';
import '../domain/admin_item.dart';
import 'admin_image_service.dart';
import 'admin_list_controller.dart';

class AdminFoodsController extends AdminListController {
  AdminFoodsController({
    required this.repository,
    required this.units,
    required this.images,
  });

  final AdminFoodRepository repository;
  final AdminUnitRepository units;
  final AdminImageService images;

  /// Tên đơn vị đo để chọn đơn vị mặc định; rỗng nếu chưa tải hoặc chưa có.
  List<String> unitNames = const [];

  @override
  Future<List<AdminItem>> fetch() => repository.list();

  @override
  Future<void> load() => runGuarded(() async {
    final results = await Future.wait([fetch(), units.listNames()]);
    unitNames = results[1] as List<String>;
    replaceItems(results[0] as List<AdminItem>);
  });

  Future<void> add(FoodDraft draft) => runGuarded(() async {
    // 1) Tạo thực phẩm (kèm danh mục), 2) đẩy ảnh.
    final id = await repository.create(draft);
    try {
      await images.save(AdminImageKind.food, id, draft.imageBytes);
    } finally {
      images.invalidate(AdminImageKind.food, id);
      await refresh();
    }
  });

  Future<void> update(AdminItem item, FoodDraft draft) {
    final id = item.id;
    if (id == null) return Future.value();
    return runGuarded(() async {
      await repository.update(
        id,
        draft,
        previousCategoryId: item.categoryId,
      );
      try {
        if (draft.removeImage) await images.remove(AdminImageKind.food, id);
        // Chọn ảnh mới khi sửa là thêm một version mới (server giữ 5 bản).
        await images.save(AdminImageKind.food, id, draft.imageBytes);
      } finally {
        images.invalidate(AdminImageKind.food, id);
        await refresh();
      }
    });
  }

  /// Server tự xóa mọi version ảnh của thực phẩm.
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
