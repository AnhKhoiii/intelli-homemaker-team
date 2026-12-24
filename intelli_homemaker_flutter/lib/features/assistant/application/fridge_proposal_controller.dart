import 'package:flutter/foundation.dart';

import '../data/assistant_fridge_repository.dart';
import '../domain/fridge_proposal.dart';

/// Trạng thái các thẻ cập nhật tủ lạnh trong một màn chat. Chỉ controller này
/// được sửa `FridgeProposal.status`.
class FridgeProposalController extends ChangeNotifier {
  FridgeProposalController({
    required this._fridge,
    required this._hasNewerProposal,
    this.onFridgeChanged,
  });

  /// Gọi sau khi tủ của gia đình đó đã được ghi, kể cả khi đã rời màn chat.
  final void Function(String familyGroupId)? onFridgeChanged;

  final AssistantFridgeRepository _fridge;

  /// Do `AssistantController` cấp vì chỉ nó biết thứ tự tin nhắn. Thẻ không
  /// còn trong danh sách thì trả `false`.
  final bool Function(FridgeProposal proposal) _hasNewerProposal;

  bool _isDisposed = false;

  void removeProposalLine(FridgeProposal proposal, FridgeProposalLine line) {
    if (!proposal.isEditing) return;
    proposal
      ..lines.remove(line)
      ..failedLines.remove(line)
      ..error = null;
    _notify();
  }

  /// Áp [change] lên một dòng của thẻ còn sửa được.
  void editLine(
    FridgeProposal proposal,
    FridgeProposalLine line,
    VoidCallback change,
  ) {
    if (!proposal.isEditing) return;
    change();
    proposal
      ..failedLines.remove(line)
      ..error = null;
    _notify();
  }

  Future<List<FridgeFood>> searchFoods(String query) =>
      _fridge.searchFoods(query);

  /// Đổi dòng tủ bắt đầu trừ.
  void selectStockRow(
    FridgeProposal proposal,
    FridgeProposalLine line,
    String rowId,
  ) => editLine(proposal, line, () => line.fridgeItemId = rowId);

  void dismissProposal(FridgeProposal proposal) {
    if (!proposal.isEditing) return;
    proposal.status = FridgeProposalStatus.dismissed;
    _notify();
  }

  /// Ghi vào tủ. Trạng thái `sending` chặn việc bấm hai lần.
  Future<void> confirmProposal(FridgeProposal proposal) async {
    if (!proposal.canConfirm) return;
    final sent = proposal.sendableLines;
    proposal
      ..failedLines.clear()
      ..status = FridgeProposalStatus.sending
      ..error = null;
    _notify();
    try {
      proposal.result = await _fridge.applyFridgeChanges(proposal);
      proposal.status = FridgeProposalStatus.applied;
      onFridgeChanged?.call(proposal.familyGroupId);
    } on FridgeApplyFailure catch (failure) {
      proposal
        ..failedLines.addAll([
          for (final index in failure.lineIndexes)
            if (index >= 0 && index < sent.length) sent[index],
        ])
        ..status = _statusAfterFailure(proposal)
        ..error = failure.message;
    } catch (_) {
      proposal
        ..status = _statusAfterFailure(proposal)
        ..error = FridgeApplyFailure.retryMessage;
    }
    _notify();
  }

  /// Trong lúc chờ server mà đã có thẻ mới hơn thì thẻ này không mở lại.
  FridgeProposalStatus _statusAfterFailure(FridgeProposal proposal) =>
      _hasNewerProposal(proposal)
      ? FridgeProposalStatus.superseded
      : FridgeProposalStatus.editing;

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
