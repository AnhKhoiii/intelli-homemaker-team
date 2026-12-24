import 'package:intelli_homemaker_client/intelli_homemaker_client.dart'
    as protocol;

import '../../domain/fridge_proposal.dart';
import '../assistant_fridge_repository.dart';
import 'assistant_call_guard.dart';
import 'fridge_proposal_mapper.dart';

/// Ghi thay đổi tủ lạnh do trợ lý đề xuất, qua `FridgeItemEndpoint`.
class ServerpodAssistantFridgeRepository implements AssistantFridgeRepository {
  const ServerpodAssistantFridgeRepository({required this.client});

  final protocol.Client client;

  @override
  Future<List<FridgeFood>> searchFoods(String query) => guardAssistantCall(
    () async => [
      for (final food in await client.foodItem.search(query: query, limit: 8))
        (id: food.id!.uuid, name: food.name),
    ],
  );

  /// Lỗi của máy chủ thành [FridgeApplyFailure], không phải `AssistantFailure`.
  @override
  Future<FridgeApplyResult> applyFridgeChanges(FridgeProposal proposal) async {
    try {
      final result = await client.fridgeItem.applyChanges(
        protocol.UuidValue.fromString(proposal.familyGroupId),
        protocol.UuidValue.fromString(proposal.applyKey),
        fridgeChangeInputs(proposal),
      );
      return FridgeApplyResult(
        addedCount: result.addedCount,
        deductedCount: result.deductedCount,
        removedCount: result.removedCount,
        updatedCount: result.updatedCount,
      );
    } on protocol.FridgeChangeException catch (e) {
      throw FridgeApplyFailure(e.message, e.lineIndexes);
    } catch (_) {
      throw const FridgeApplyFailure();
    }
  }
}
