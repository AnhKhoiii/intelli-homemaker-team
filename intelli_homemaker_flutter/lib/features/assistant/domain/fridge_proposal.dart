import 'fridge_units.dart';

export 'fridge_units.dart';

enum FridgeLineKind { add, deduct, update, delete }

/// Vì sao một dòng chưa ghi được. [notInFridge] không chặn các dòng khác.
enum FridgeLineIssue { notInCatalog, notInFridge, missingAmount, unitMismatch }

/// Trạng thái thẻ. [applied], [dismissed] và [superseded] là trạng thái cuối.
enum FridgeProposalStatus { editing, sending, applied, dismissed, superseded }

/// Một món trong danh mục tìm được cho dòng chưa khớp.
typedef FridgeFood = ({String id, String name});

/// Một dòng tủ có thể chọn để trừ, với số lượng lúc tạo thẻ.
class FridgeStockRow {
  const FridgeStockRow({
    required this.id,
    required this.quantity,
    required this.unitId,
    required this.unitName,
    this.expiry,
  });

  final String id;
  final double quantity;
  final String unitId;
  final String unitName;
  final DateTime? expiry;
}

/// Một dòng "Thêm", "Trừ", "Sửa" hoặc "Xóa" trên thẻ cập nhật tủ.
class FridgeProposalLine {
  FridgeProposalLine({
    this.kind = FridgeLineKind.add,
    required this.name,
    this.foodItemId,
    this.quantity,
    this.unitId,
    this.unitName,
    this.expiry,
    this.stockRows = const [],
    this.fridgeItemId,
  });

  final FridgeLineKind kind;

  // Người dùng sửa được ngay trên thẻ.

  /// Tên theo danh mục, hoặc tên AI ghi khi chưa khớp.
  String name;
  String? foodItemId;
  double? quantity;
  String? unitId;
  String? unitName;
  DateTime? expiry;

  /// Các dòng tủ cùng món, hạn sớm trước. Chỉ dòng trừ.
  final List<FridgeStockRow> stockRows;

  /// Dòng tủ mục tiêu (bắt đầu trừ với [FridgeLineKind.deduct], hoặc dòng sửa/xóa).
  String? fridgeItemId;

  FridgeStockRow? get selectedRow {
    for (final row in stockRows) {
      if (row.id == fridgeItemId) return row;
    }
    return null;
  }
}

/// Số sẽ trừ ở một dòng tủ, theo đơn vị của dòng đó.
typedef FridgeTake = ({FridgeStockRow row, double amount});

/// Số liệu server trả sau khi ghi.
class FridgeApplyResult {
  const FridgeApplyResult({
    this.addedCount = 0,
    this.deductedCount = 0,
    this.removedCount = 0,
    this.updatedCount = 0,
  });

  final int addedCount;
  final int deductedCount;
  final int removedCount;
  final int updatedCount;
}

/// Lỗi khi xác nhận, kèm câu tiếng Việt để hiện.
class FridgeApplyFailure implements Exception {
  const FridgeApplyFailure([
    this.message = retryMessage,
    this.lineIndexes = const [],
  ]);

  static const String retryMessage = 'Chưa cập nhật được tủ. Thử lại';

  final String message;

  /// Số thứ tự các dòng lỗi trong [FridgeProposal.sendableLines].
  final List<int> lineIndexes;
}

/// Bản xem trước người dùng đang sửa. Không lưu ở đâu ngoài màn chat.
class FridgeProposal {
  FridgeProposal({
    required this.familyGroupId,
    required this.applyKey,
    required List<FridgeProposalLine> lines,
    this.units = const FridgeUnits({}),
    this.recipeName,
    this.missingFromFridge = const [],
  }) : lines = List.of(lines);

  final FridgeUnits units;

  /// Công thức người dùng nói đã nấu.
  final String? recipeName;

  /// Nguyên liệu của công thức mà tủ không có.
  final List<String> missingFromFridge;

  /// Các dòng server vừa từ chối, để tô đỏ.
  final Set<FridgeProposalLine> failedLines = {};

  /// Gia đình của lượt hỏi, không phải gia đình đang chọn lúc bấm.
  final String familyGroupId;

  /// Khóa chống ghi trùng, giữ nguyên khi thử lại.
  final String applyKey;
  final List<FridgeProposalLine> lines;

  FridgeProposalStatus status = FridgeProposalStatus.editing;
  String? error;
  FridgeApplyResult? result;

  bool get isEditing => status == FridgeProposalStatus.editing;

  FridgeLineIssue? issueOf(FridgeProposalLine line) {
    final isDeduct = line.kind == FridgeLineKind.deduct;
    if (isDeduct && line.stockRows.isEmpty) return FridgeLineIssue.notInFridge;
    if ((line.kind == FridgeLineKind.update ||
            line.kind == FridgeLineKind.delete) &&
        line.fridgeItemId == null) {
      return FridgeLineIssue.notInFridge;
    }
    if (line.foodItemId == null) return FridgeLineIssue.notInCatalog;
    if (line.kind == FridgeLineKind.delete) return null;

    final quantity = line.quantity;
    final unitId = line.unitId;
    if (quantity == null ||
        !quantity.isFinite ||
        quantity <= 0 ||
        unitId == null) {
      return FridgeLineIssue.missingAmount;
    }
    final row = line.selectedRow;
    if (isDeduct &&
        (row == null || units.convert(quantity, unitId, row.unitId) == null)) {
      return FridgeLineIssue.unitMismatch;
    }
    return null;
  }

  /// Các dòng sẽ gửi lên server.
  List<FridgeProposalLine> get sendableLines => [
    for (final line in lines)
      if (issueOf(line) != FridgeLineIssue.notInFridge) line,
  ];

  bool get canConfirm {
    final sendable = sendableLines;
    return isEditing &&
        sendable.isNotEmpty &&
        sendable.every((line) => issueOf(line) == null);
  }

  /// Cách server sẽ chia một dòng trừ, tính theo số lúc tạo thẻ: bắt đầu từ
  /// dòng đã chọn rồi tới các dòng còn lại. Server trừ lần lượt theo thứ tự
  /// dòng, nên các dòng đứng trước đã lấy mất phần của chúng. [shortfall] là
  /// phần tủ không đủ, theo đơn vị của [line].
  ({List<FridgeTake> takes, double shortfall}) planFor(
    FridgeProposalLine line,
  ) {
    final remaining = <String, double>{};
    for (final other in lines) {
      if (identical(other, line)) return _take(other, remaining);
      if (other.kind == FridgeLineKind.deduct) _take(other, remaining);
    }
    return (takes: const [], shortfall: 0);
  }

  /// Chia một dòng và trừ luôn vào [remaining] (số còn lại theo id dòng tủ).
  ({List<FridgeTake> takes, double shortfall}) _take(
    FridgeProposalLine line,
    Map<String, double> remaining,
  ) {
    const epsilon = 1e-9;
    final chosen = line.selectedRow;
    final takes = <FridgeTake>[];
    if (chosen == null || issueOf(line) != null) {
      return (takes: takes, shortfall: 0);
    }
    var needed = line.quantity!;
    for (final row in [
      chosen,
      ...line.stockRows.where((r) => r.id != chosen.id),
    ]) {
      if (needed <= epsilon) break;
      final available = remaining[row.id] ?? row.quantity;
      final wanted = units.convert(needed, line.unitId!, row.unitId);
      if (wanted == null || wanted <= epsilon || available <= epsilon) {
        continue;
      }
      final amount = available < wanted ? available : wanted;
      needed = available >= wanted - epsilon
          ? 0
          : needed - needed * available / wanted;
      remaining[row.id] = available - amount;
      takes.add((row: row, amount: amount));
    }
    return (takes: takes, shortfall: needed <= epsilon ? 0 : needed);
  }
}
