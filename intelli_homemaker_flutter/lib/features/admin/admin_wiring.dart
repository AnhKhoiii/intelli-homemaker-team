import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    show Client;

import 'application/admin_workspace.dart';
import 'data/mock_admin_repositories.dart';
import 'data/serverpod_admin_repositories.dart';

/// Nơi nối phụ thuộc của trang quản trị: chọn bản thật hay bản minh họa.
AdminWorkspace createServerpodAdminWorkspace(Client client) => AdminWorkspace(
  users: ServerpodAdminUserRepository(client: client),
  foods: ServerpodAdminFoodRepository(client: client),
  categories: ServerpodAdminCategoryRepository(client: client),
  units: ServerpodAdminUnitRepository(client: client),
  recipes: ServerpodAdminRecipeRepository(client: client),
  images: ServerpodAdminImageRepository(client: client),
);

/// Dữ liệu minh họa khi chưa kết nối được server.
AdminWorkspace createDemoAdminWorkspace() {
  final data = MockAdminData();
  return AdminWorkspace(
    users: MockAdminUserRepository(data),
    foods: MockAdminFoodRepository(data),
    categories: MockAdminCategoryRepository(data),
    units: const MockAdminUnitRepository(),
    recipes: MockAdminRecipeRepository(data),
    images: const OfflineAdminImageRepository(),
  );
}
