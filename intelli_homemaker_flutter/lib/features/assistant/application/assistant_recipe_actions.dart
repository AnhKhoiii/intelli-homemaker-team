import '../../recipes/domain/recipe_draft.dart';
import '../domain/recipe_proposal_submit.dart';

/// Ghi công thức theo đề xuất của trợ lý sau khi người dùng xác nhận. Bản thật
/// là `AssistantRecipeGateway` trong `lib/app/`.
abstract interface class AssistantRecipeActions {
  Future<void> create(RecipeDraft draft);

  /// Nguyên liệu hoặc các bước trống thì giữ bản cũ.
  Future<void> update(String recipeId, RecipeProposalSubmit changes);

  Future<void> delete(String recipeId);
}
