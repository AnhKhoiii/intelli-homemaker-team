import 'package:flutter_test/flutter_test.dart';
import 'package:intelli_homemaker_flutter/features/settings/application/settings_controller.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/mock_settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/data/settings_repository.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/family_member.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/family_member_draft.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/profile.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/recipe.dart';
import 'package:intelli_homemaker_flutter/features/settings/domain/recipe_draft.dart';

class FailingSettingsRepository implements SettingsRepository {
  bool shouldFailLoad = false;
  bool shouldFailMutation = false;
  final MockSettingsRepository delegate = MockSettingsRepository();

  @override
  Future<Profile> getProfile() async {
    if (shouldFailLoad) throw Exception('Profile load failed');
    return delegate.getProfile();
  }

  @override
  Future<List<FamilyMember>> getFamilyMembers() async {
    if (shouldFailLoad) throw Exception('Family load failed');
    return delegate.getFamilyMembers();
  }

  @override
  Future<FamilyMember> addFamilyMember(FamilyMemberDraft draft) async {
    if (shouldFailMutation) throw Exception('Add member failed');
    return delegate.addFamilyMember(draft);
  }

  @override
  Future<FamilyMember> updateFamilyMember(FamilyMember member) async {
    if (shouldFailMutation) throw Exception('Update member failed');
    return delegate.updateFamilyMember(member);
  }

  @override
  Future<void> removeFamilyMember(String memberId) async {
    if (shouldFailMutation) throw Exception('Remove member failed');
    return delegate.removeFamilyMember(memberId);
  }

  @override
  Future<List<Recipe>> getRecipes() => delegate.getRecipes();

  @override
  Future<Recipe> getRecipe(String recipeId) => delegate.getRecipe(recipeId);

  @override
  Future<Recipe> addRecipe(RecipeDraft draft) => delegate.addRecipe(draft);

  @override
  Future<Recipe> updateRecipe(Recipe recipe) => delegate.updateRecipe(recipe);

  @override
  Future<void> removeRecipe(String recipeId) => delegate.removeRecipe(recipeId);
}

void main() {
  group('SettingsController and Family Member management', () {
    late MockSettingsRepository repository;
    late SettingsController controller;

    setUp(() {
      repository = MockSettingsRepository();
      controller = SettingsController(repository: repository);
    });

    tearDown(() {
      controller.dispose();
    });

    test(
      'initial load loads profile and family members including current user',
      () async {
        await controller.load();

        expect(controller.isLoading, isFalse);
        expect(controller.errorMessage, isNull);
        expect(controller.profile, isNotNull);
        expect(controller.familyMembers.length, greaterThanOrEqualTo(2));
        expect(controller.familyMembers.any((m) => m.isCurrentUser), isTrue);
        expect(controller.currentUser?.name, controller.profile?.name);
      },
    );

    test('add family member validates non-empty username', () async {
      await controller.load();
      final initialCount = controller.familyMembers.length;

      expect(
        () => controller.addMember(
          const FamilyMemberDraft(
            username: '   ',
            familyRole: 'Son',
            systemRole: 'Member',
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(controller.familyMembers.length, initialCount);
    });

    test('add family member adds new member to controller state', () async {
      await controller.load();
      final initialCount = controller.familyMembers.length;

      final added = await controller.addMember(
        const FamilyMemberDraft(
          username: 'thanh_tung',
          familyRole: 'Father',
          systemRole: 'Member',
        ),
      );

      expect(added.name, 'thanh_tung');
      expect(added.familyRole, 'Father');
      expect(added.systemRole, 'Member');
      expect(added.isCurrentUser, isFalse);
      expect(controller.familyMembers.length, initialCount + 1);
    });

    test('update family member saves updated roles', () async {
      await controller.load();
      final other = controller.familyMembers.firstWhere(
        (m) => !m.isCurrentUser,
      );

      final updated = other.copyWith(
        familyRole: 'Grandparent',
        systemRole: 'Admin',
      );

      await controller.updateMember(updated);
      final saved = controller.familyMembers.firstWhere(
        (m) => m.id == other.id,
      );
      expect(saved.familyRole, 'Grandparent');
      expect(saved.systemRole, 'Admin');
    });

    test('remove family member removes other member', () async {
      await controller.load();
      final other = controller.familyMembers.firstWhere(
        (m) => !m.isCurrentUser,
      );

      await controller.removeMember(other.id);
      expect(controller.familyMembers.any((m) => m.id == other.id), isFalse);
    });

    test(
      'cannot remove current user: throws ArgumentError and preserves member',
      () async {
        await controller.load();
        final current = controller.currentUser!;

        expect(
          () => controller.removeMember(current.id),
          throwsA(isA<ArgumentError>()),
        );
        expect(controller.familyMembers.any((m) => m.id == current.id), isTrue);
      },
    );

    test('load failure sets error message and supports retry', () async {
      final failingRepo = FailingSettingsRepository()..shouldFailLoad = true;
      final errorController = SettingsController(repository: failingRepo);

      await errorController.load();
      expect(errorController.errorMessage, isNotNull);
      expect(errorController.profile, isNull);

      failingRepo.shouldFailLoad = false;
      await errorController.retry();
      expect(errorController.errorMessage, isNull);
      expect(errorController.profile, isNotNull);

      errorController.dispose();
    });

    test('mutation failure preserves existing family members', () async {
      final failingRepo = FailingSettingsRepository();
      final errorController = SettingsController(repository: failingRepo);
      await errorController.load();

      final initialMembers = List.of(errorController.familyMembers);
      final other = initialMembers.firstWhere((m) => !m.isCurrentUser);

      failingRepo.shouldFailMutation = true;
      await expectLater(
        errorController.removeMember(other.id),
        throwsException,
      );
      expect(errorController.familyMembers.length, initialMembers.length);

      errorController.dispose();
    });
  });
}
