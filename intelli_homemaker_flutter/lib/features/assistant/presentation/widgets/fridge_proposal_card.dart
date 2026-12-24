import 'package:flutter/material.dart';

import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../../domain/fridge_proposal.dart';
import 'fridge_line_editor.dart';

/// Thẻ xem trước thay đổi tủ, nằm dưới bong bóng trả lời.
class FridgeProposalCard extends StatelessWidget {
  const FridgeProposalCard({
    super.key,
    required this.proposal,
    required this.onRemoveLine,
    required this.onSelectRow,
    required this.onConfirm,
    required this.onDismiss,
    this.onEdit,
    this.searchFoods,
    this.onOpenFridge,
  });

  /// Áp thay đổi lên một dòng. `null` thì thẻ không có ô sửa.
  final void Function(FridgeProposalLine line, VoidCallback change)? onEdit;
  final Future<List<FridgeFood>> Function(String query)? searchFoods;
  final VoidCallback? onOpenFridge;

  final FridgeProposal proposal;
  final ValueChanged<FridgeProposalLine> onRemoveLine;
  final void Function(FridgeProposalLine line, String rowId) onSelectRow;
  final VoidCallback onConfirm;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Cập nhật tủ lạnh',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (proposal.recipeName case final recipe?)
              _note('Từ công thức: $recipe'),
            for (final line in proposal.lines) _line(line),
            if (proposal.missingFromFridge.isNotEmpty)
              _note('Tủ không có: ${proposal.missingFromFridge.join(', ')}'),
            const SizedBox(height: AppSpacing.xs),
            ..._footer(),
          ],
        ),
      ),
    );
  }

  Widget _line(FridgeProposalLine line) {
    final quantity = line.quantity;
    final amount = [
      if (quantity != null) formatFridgeNumber(quantity),
      ?line.unitName,
    ].join(' ');
    final expiry = line.expiry;
    final issue = proposal.issueOf(line);
    final isDeduct = line.kind == FridgeLineKind.deduct;
    final isDelete = line.kind == FridgeLineKind.delete;
    final kindLabel = switch (line.kind) {
      FridgeLineKind.add => 'Thêm',
      FridgeLineKind.deduct => 'Trừ',
      FridgeLineKind.update => 'Sửa',
      FridgeLineKind.delete => 'Xóa',
    };
    final warning = switch (issue) {
      FridgeLineIssue.notInCatalog => 'Chưa có trong danh mục: ${line.name}',
      FridgeLineIssue.missingAmount => 'Thiếu số lượng hoặc đơn vị',
      FridgeLineIssue.unitMismatch =>
        'Không đổi được ${line.unitName} sang ${line.selectedRow?.unitName}',
      FridgeLineIssue.notInFridge || null => null,
    };
    final skipped = issue == FridgeLineIssue.notInFridge;
    const muted = TextStyle(color: AppColors.textSecondary);
    final edit = onEdit;
    return Row(
      // Giữ ô đang gõ đi theo đúng dòng khi một dòng khác bị bỏ.
      key: ObjectKey(line),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$kindLabel ${line.name}'
                  '${amount.isEmpty ? '' : ': $amount'}',
                  style: TextStyle(
                    color: skipped
                        ? AppColors.textSecondary
                        : proposal.failedLines.contains(line) || isDelete
                        ? AppColors.danger
                        : null,
                  ),
                ),
                if (expiry != null)
                  Text('Hạn ${formatFridgeDate(expiry)}', style: muted),
                if (skipped)
                  const Text('Tủ không có món này', style: muted)
                else if (isDeduct)
                  ..._stock(line),
                if (warning != null)
                  Text(
                    warning,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                if (edit != null && proposal.isEditing && !skipped && !isDelete)
                  FridgeLineEditor(
                    line: line,
                    units: proposal.units,
                    onEdit: (change) => edit(line, change),
                    searchFoods: searchFoods,
                  ),
              ],
            ),
          ),
        ),
        if (proposal.isEditing)
          IconButton(
            tooltip: 'Bỏ dòng ${line.name}',
            icon: const Icon(Icons.close),
            constraints: const BoxConstraints(
              minWidth: AppTouchTarget.min,
              minHeight: AppTouchTarget.min,
            ),
            onPressed: () => onRemoveLine(line),
          ),
      ],
    );
  }

  /// Dòng tủ sẽ bị trừ, phép quy đổi, phần chia và cảnh báo không đủ.
  List<Widget> _stock(FridgeProposalLine line) {
    final selected = line.selectedRow;
    if (selected == null) return const [];
    const muted = TextStyle(color: AppColors.textSecondary);
    final plan = proposal.planFor(line);
    final quantity = line.quantity;
    final unitId = line.unitId;
    final converted =
        quantity == null || unitId == null || unitId == selected.unitId
        ? null
        : proposal.units.convert(quantity, unitId, selected.unitId);
    return [
      if (proposal.isEditing && line.stockRows.length > 1)
        DropdownButton<String>(
          isExpanded: true,
          value: selected.id,
          items: [
            for (final row in line.stockRows)
              DropdownMenuItem(
                value: row.id,
                child: Text('Từ dòng ${_rowLabel(row)}'),
              ),
          ],
          onChanged: (rowId) {
            if (rowId != null) onSelectRow(line, rowId);
          },
        )
      else
        Text('Từ dòng ${_rowLabel(selected)}', style: muted),
      if (converted != null)
        Text(
          '${formatFridgeNumber(quantity!)} ${line.unitName} = '
          '${formatFridgeNumber(converted)} ${selected.unitName}',
          style: muted,
        ),
      if (plan.takes.length > 1 ||
          plan.takes.any((take) => take.row.id != selected.id))
        Text(
          'Trừ ${plan.takes.map(_takeLabel).join(', ')}',
          style: muted,
        ),
      if (plan.shortfall > 0)
        Text(
          'Tủ chỉ còn ${formatFridgeNumber(quantity! - plan.shortfall)} ${line.unitName}, '
          'sẽ trừ ${formatFridgeNumber(quantity - plan.shortfall)}',
          style: const TextStyle(color: AppColors.danger),
        ),
    ];
  }

  static String _rowLabel(FridgeStockRow row) {
    final expiry = row.expiry;
    return '${formatFridgeNumber(row.quantity)} ${row.unitName}, '
        '${expiry == null ? 'không ghi hạn' : 'hạn ${formatFridgeDate(expiry)}'}';
  }

  static String _takeLabel(FridgeTake take) {
    final expiry = take.row.expiry;
    return '${formatFridgeNumber(take.amount)} ${take.row.unitName} từ dòng '
        '${expiry == null ? 'không ghi hạn' : 'hạn ${formatFridgeDate(expiry)}'}';
  }

  List<Widget> _footer() {
    switch (proposal.status) {
      case FridgeProposalStatus.applied:
        return [
          _note(_appliedText(proposal.result!)),
          if (onOpenFridge != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onOpenFridge,
                child: const Text('Xem tủ lạnh'),
              ),
            ),
        ];
      case FridgeProposalStatus.superseded:
        return [
          if (proposal.error case final error?)
            Text(error, style: const TextStyle(color: AppColors.danger)),
          _note('Đã thay bằng đề xuất mới'),
        ];
      case FridgeProposalStatus.dismissed:
        return [_note('Đã bỏ qua')];
      case FridgeProposalStatus.editing:
      case FridgeProposalStatus.sending:
        final error = proposal.error;
        return [
          if (error != null)
            Text(error, style: const TextStyle(color: AppColors.danger)),
          // `Wrap` để hai nút không tràn ngang khi chữ to.
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.xs,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, AppTouchTarget.min),
                ),
                onPressed: proposal.isEditing ? onDismiss : null,
                child: const Text('Bỏ qua'),
              ),
              FilledButton(
                // `minimumSize` mặc định của theme đòi hết chiều ngang.
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, AppTouchTarget.min),
                ),
                onPressed: proposal.canConfirm ? onConfirm : null,
                child: Text(proposal.isEditing ? 'Xác nhận' : 'Đang ghi...'),
              ),
            ],
          ),
        ];
    }
  }

  Widget _note(String text) =>
      Text(text, style: const TextStyle(color: AppColors.textSecondary));

  static String _appliedText(FridgeApplyResult result) {
    final parts = <String>[
      if (result.addedCount > 0 ||
          (result.updatedCount == 0 && result.removedCount == 0))
        'thêm ${result.addedCount}',
      if (result.deductedCount > 0 ||
          (result.updatedCount == 0 && result.removedCount == 0))
        'trừ ${result.deductedCount}',
      if (result.updatedCount > 0) 'sửa ${result.updatedCount}',
      if (result.removedCount > 0) 'xóa ${result.removedCount}',
    ];
    return 'Đã cập nhật tủ: ${parts.join(', ')}';
  }
}
