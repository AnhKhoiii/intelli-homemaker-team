import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../domain/fridge_proposal.dart';

/// Các đơn vị đi kèm một đề xuất, cộng thêm [extra] (các đơn vị tải về) để
/// chọn và quy đổi trên thẻ.
FridgeUnits fridgeUnitsFor(
  protocol.FridgeChangeProposal proposal, {
  List<protocol.MeasuringUnit> extra = const [],
}) {
  final known = [
    for (final line in proposal.lines) ...[
      ?line.measuringUnit,
      for (final option in line.stockOptions) option.measuringUnit,
    ],
    ...extra,
  ];
  return FridgeUnits({
    for (final unit in known)
      unit.id!.uuid: FridgeUnit(
        baseUnitId: unit.baseUnitId.uuid,
        scaleFactor: unit.scaleFactor,
        name: unit.name,
      ),
  });
}

/// Đổi đề xuất của máy chủ sang thẻ của app. `applyKey` được tạo một lần ở
/// đây và giữ nguyên khi thử lại, để không ghi trùng vào tủ.
FridgeProposal fridgeProposalView(
  protocol.FridgeChangeProposal proposal,
  FridgeUnits units,
) => FridgeProposal(
  units: units,
  familyGroupId: proposal.familyGroupId.uuid,
  applyKey: const protocol.Uuid().v4(),
  recipeName: proposal.recipeName,
  missingFromFridge: proposal.missingFromFridge,
  lines: [
    for (final line in proposal.lines)
      FridgeProposalLine(
        kind: switch (line.kind) {
          protocol.FridgeChangeKind.add => FridgeLineKind.add,
          protocol.FridgeChangeKind.deduct => FridgeLineKind.deduct,
          protocol.FridgeChangeKind.update => FridgeLineKind.update,
          protocol.FridgeChangeKind.delete => FridgeLineKind.delete,
        },
        fridgeItemId: line.fridgeItemId?.uuid,
        stockRows: [
          for (final option in line.stockOptions)
            FridgeStockRow(
              id: option.fridgeItemId.uuid,
              quantity: option.quantity,
              unitId: option.measuringUnit.id!.uuid,
              unitName: option.measuringUnit.name,
              expiry: option.expiry,
            ),
        ],
        name: line.foodItem?.name ?? line.rawName,
        foodItemId: line.foodItem?.id?.uuid,
        quantity: line.quantity,
        unitId: line.measuringUnit?.id?.uuid,
        unitName: line.measuringUnit?.name ?? line.rawUnit,
        expiry: line.expiry,
      ),
  ],
);

/// Các dòng của thẻ sẽ gửi lên máy chủ.
List<protocol.FridgeChangeInput> fridgeChangeInputs(FridgeProposal proposal) =>
    [
      for (final line in proposal.sendableLines)
        protocol.FridgeChangeInput(
          kind: switch (line.kind) {
            FridgeLineKind.add => protocol.FridgeChangeKind.add,
            FridgeLineKind.deduct => protocol.FridgeChangeKind.deduct,
            FridgeLineKind.update => protocol.FridgeChangeKind.update,
            FridgeLineKind.delete => protocol.FridgeChangeKind.delete,
          },
          fridgeItemId: line.kind == FridgeLineKind.add
              ? null
              : protocol.UuidValue.fromString(line.fridgeItemId!),
          foodItemId: protocol.UuidValue.fromString(line.foodItemId!),
          quantity: line.kind == FridgeLineKind.delete
              ? (line.quantity ?? 0)
              : line.quantity!,
          measuringUnitId: protocol.UuidValue.fromString(
            line.unitId ??
                proposal.units.byId.keys.firstOrNull ??
                '00000000-0000-0000-0000-000000000000',
          ),
          expiry: line.expiry,
        ),
    ];
