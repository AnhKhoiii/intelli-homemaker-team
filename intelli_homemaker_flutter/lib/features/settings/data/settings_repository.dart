import '../domain/family_member.dart';
import '../domain/family_member_draft.dart';
import '../domain/profile.dart';
import '../domain/recipe.dart';
import '../domain/recipe_draft.dart';

abstract interface class SettingsRepository {
  Future<Profile> getProfile();
  Future<List<FamilyMember>> getFamilyMembers();
  Future<FamilyMember> addFamilyMember(FamilyMemberDraft draft);
  Future<FamilyMember> updateFamilyMember(FamilyMember member);
  Future<void> removeFamilyMember(String memberId);
  Future<List<Recipe>> getRecipes();
  Future<Recipe> getRecipe(String recipeId);
  Future<Recipe> addRecipe(RecipeDraft draft);
  Future<Recipe> updateRecipe(Recipe recipe);
  Future<void> removeRecipe(String recipeId);
}
