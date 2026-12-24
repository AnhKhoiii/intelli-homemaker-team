import '../domain/fridge_proposal.dart';

/// Ghi thay đổi tủ lạnh do trợ lý đề xuất.
abstract interface class AssistantFridgeRepository {
  /// Tìm món trong danh mục cho dòng chưa khớp.
  Future<List<FridgeFood>> searchFoods(String query);

  /// Ghi các dòng của [proposal] vào tủ. Ném [FridgeApplyFailure] khi lỗi.
  Future<FridgeApplyResult> applyFridgeChanges(FridgeProposal proposal);
}
