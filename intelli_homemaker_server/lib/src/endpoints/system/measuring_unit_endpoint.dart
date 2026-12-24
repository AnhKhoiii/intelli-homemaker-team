import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/service_exceptions.dart';
import 'package:intelli_homemaker_server/src/services/system/measuring_unit.dart';
import 'package:serverpod/serverpod.dart';

/// API đơn vị đo lường. Người dùng thường chỉ được đọc.
class MeasuringUnitEndpoint extends Endpoint {
  static const int _maxQueryLength = 100;

  final MeasuringUnitService _units = MeasuringUnitService();

  @override
  bool get requireLogin => true;

  Future<MeasuringUnit> getById(Session session, UuidValue id) async {
    final unit = await _units.getById(session, id);
    if (unit == null) {
      throw const NotFoundException('Đơn vị đo không tồn tại.');
    }
    return unit;
  }

  /// Tìm đơn vị đo theo tên hoặc theo đơn vị gốc.
  Future<List<MeasuringUnit>> list(
    Session session, {
    String? query,
    UuidValue? baseUnitId,
    int? limit,
    int? offset,
  }) async {
    if (query != null && query.length > _maxQueryLength) {
      throw const ValidationException(
        'Từ khóa tìm kiếm tối đa $_maxQueryLength ký tự.',
      );
    }
    return _units.getAll(
      session,
      nameQuery: query,
      baseUnitId: baseUnitId,
      limit: limit,
      offset: offset,
    );
  }
}
