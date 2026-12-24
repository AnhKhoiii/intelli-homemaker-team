import 'package:intelli_homemaker_server/src/generated/protocol.dart'
    as protocol;

import 'package:serverpod/serverpod.dart' as serverpod;

import 'package:intelli_homemaker_server/src/helpers/string_helper.dart';

class MeasuringUnitService {
  Future<protocol.MeasuringUnit> create(
    serverpod.Session session,
    protocol.MeasuringUnit unit,
  ) {
    return protocol.MeasuringUnit.db.insertRow(session, unit);
  }

  Future<protocol.MeasuringUnit?> getById(
    serverpod.Session session,
    serverpod.UuidValue id,
  ) {
    return protocol.MeasuringUnit.db.findById(session, id);
  }

  /// Danh sách đơn vị đo, sắp xếp theo tên.
  ///
  /// [nameQuery] so khớp không phân biệt hoa thường và không phân biệt dấu
  /// tiếng Việt. Database không có hàm bỏ dấu nên khi có [nameQuery] việc lọc
  /// theo tên và phân trang được làm trong bộ nhớ; bảng đơn vị đo nhỏ nên chấp
  /// nhận được. Khi không có [nameQuery], phân trang do database thực hiện.
  Future<List<protocol.MeasuringUnit>> getAll(
    serverpod.Session session, {
    String? nameQuery,
    serverpod.UuidValue? baseUnitId,
    int? limit = 10,
    int? offset,
  }) async {
    final query = nameQuery?.trim() ?? '';
    final base = baseUnitId;
    final filterInMemory = query.isNotEmpty;

    final rows = await protocol.MeasuringUnit.db.find(
      session,
      where: base == null ? null : (t) => t.baseUnitId.equals(base),
      orderBy: (t) => t.name,
      limit: filterInMemory ? null : limit,
      offset: filterInMemory ? null : offset,
    );
    if (!filterInMemory) return rows;

    final matched = rows
        .where((u) => StringHelper.containsNormalized(u.name, query))
        .skip((offset ?? 0) < 0 ? 0 : (offset ?? 0));
    return (limit == null ? matched : matched.take(limit < 0 ? 0 : limit))
        .toList();
  }

  Future<protocol.MeasuringUnit> update(
    serverpod.Session session,
    protocol.MeasuringUnit unit,
  ) {
    // Đơn vị cơ sở của chính nó thì hệ số quy đổi phải là 1.
    if (unit.baseUnitId == unit.id && (unit.scaleFactor ?? 1) != 1) {
      throw Exception('Invalid Value');
    }
    return protocol.MeasuringUnit.db.updateRow(session, unit);
  }

  Future<bool> delete(
    serverpod.Session session,
    serverpod.UuidValue id,
  ) async {
    final deleted = await protocol.MeasuringUnit.db.deleteWhere(
      session,
      where: (table) => table.id.equals(id),
    );
    return deleted.isNotEmpty;
  }
}
