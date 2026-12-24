import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/system/food_item_service.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:serverpod/serverpod.dart';

/// API danh mục thực phẩm. Người dùng chỉ được đọc; không có method ghi.
class FoodItemEndpoint extends Endpoint {
  static const int _maxQueryLength = 100;

  final FoodItemService _foods = FoodItemService();

  @override
  bool get requireLogin => true;

  Future<FoodItem> getById(Session session, UuidValue id) async {
    final food = await _foods.getById(session, id);
    if (food == null) {
      throw const NotFoundException('Thực phẩm không tồn tại.');
    }
    return food;
  }

  /// Tìm thực phẩm theo tên. [limit] mặc định 20, tối đa 100.
  Future<List<FoodItem>> search(
    Session session, {
    String? query,
    int? limit,
    int? offset,
  }) async {
    if (query != null && query.length > _maxQueryLength) {
      throw const ValidationException(
        'Từ khóa tìm kiếm tối đa $_maxQueryLength ký tự.',
      );
    }
    return _foods.search(
      session,
      nameQuery: query,
      limit: limit,
      offset: offset,
    );
  }
}
