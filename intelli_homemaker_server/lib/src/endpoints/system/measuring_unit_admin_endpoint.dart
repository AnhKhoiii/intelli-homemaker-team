import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/services/system/measuring_unit.dart';
import 'package:serverpod/serverpod.dart';

/// API quản trị đơn vị đo lường: thêm, sửa, xóa.
/// Chỉ người dùng có scope [Scope.admin] mới gọi được.
class MeasuringUnitAdminEndpoint extends Endpoint {
  final MeasuringUnitService _units = MeasuringUnitService();

  @override
  Set<Scope> get requiredScopes => {Scope.admin};

  Future<MeasuringUnit> create(
    Session session,
    String name, {
    UuidValue? baseUnitId,
    double? scaleFactor,
  }) {
    final id = const Uuid().v7obj();
    final isBase = baseUnitId == null;
    return _units.create(
      session,
      MeasuringUnit(
        id: id,
        name: name,
        baseUnitId: baseUnitId ?? id,
        scaleFactor: isBase ? 1 : scaleFactor,
      ),
    );
  }

  Future<MeasuringUnit> update(
    Session session,
    UuidValue id,
    String name, {
    required UuidValue baseUnitId,
    double? scaleFactor,
  }) {
    return _units.update(
      session,
      MeasuringUnit(
        id: id,
        name: name,
        baseUnitId: baseUnitId,
        scaleFactor: scaleFactor,
      ),
    );
  }

  Future<void> delete(Session session, UuidValue id) async {
    await _units.delete(session, id);
  }
}
