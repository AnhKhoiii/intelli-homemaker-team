# Assistant chat

## Key files

| File | Owns |
|---|---|
| `application/assistant_controller.dart` | Consent, open/startNew conversation, sending, retry, and chat state |
| `presentation/assistant_conversations_screen.dart` | Conversation list: reopen, new, swipe to delete |
| `data/assistant_repository.dart` | Assistant repository contract |
| `data/serverpod_assistant_repository.dart` | Serverpod endpoint adapter |
| `data/mock_assistant_repository.dart` | Local mock repository |
| `presentation/assistant_chat_screen.dart` | Chat UI, consent card, and retry UI |
| `presentation/widgets/meal_suggestion_card.dart` | Meal suggestion card with shopping, meal plan, open recipe, and "Lưu công thức" (for `recipeId == null`) |
| `presentation/widgets/assistant_launcher.dart` | Floating draggable button over every route, and `snapToEdge` |
| `presentation/widgets/shopping_task_sheet.dart` | Sheet that confirms a shopping task |
| `presentation/widgets/family_task_sheet.dart` | Sheet that confirms/edits a family task (`createFamilyTask`) |
| `presentation/widgets/recipe_proposal_sheet.dart` | Sheet to preview/edit `AssistantRecipeDraft` for `createRecipe` / `updateRecipe` |
| `domain/shopping_task.dart` | `shoppingTaskFrom`: suggestion to `TaskDraft` |
| `domain/quota_status.dart` | Daily quota text and exhausted state |
| `presentation/widgets/add_to_meal_plan_sheet.dart` | Date and meal picker for "Thêm vào lịch ăn" (supports unsaved meals & `MealType.snack`) |
| `presentation/widgets/day_choice_chips.dart` | Today, tomorrow, or other day chips and `dayPhrase` |
| `presentation/widgets/action_proposal_card.dart` | AI action proposal (meal plan, tasks, recipes) with confirm/sheet/danger dialog, progress, done, retry |
| `../../app/open_suggested_recipe.dart` | Open a suggested recipe through the app shell |
| `domain/fridge_proposal.dart` | Fridge change proposal data for chat |
| `domain/fridge_units.dart` | Fridge change units and stock lookup |
| `presentation/widgets/fridge_proposal_card.dart` | Review and apply proposed fridge changes |
| `presentation/widgets/fridge_line_editor.dart` | Edit each proposed fridge change line |
| `../../../shared/utils/vietnam_date.dart` | Vietnam date helpers for shared expiry dates |
| `../../../shared/widgets/vietnam_date_hint.dart` | Vietnam timezone hint in expiry UI |

## Conventions

* Keep AI data access behind `AssistantRepository`.
* The server owns conversation history. The controller keeps only `conversationId`; it never sends history.
* `open`, `startNew`, `revokeConsent` and `_ask` share one generation counter (`_conversationSeq`); a late reply or load from an older generation is dropped.
* `MyApp` never disposes the app-lifetime launcher notifier; `AppShell` clears it only while it still holds its own callback.
* Show consent as server verified state; do not infer consent in the UI.
* Map `AssistantException` codes to `AssistantFailure` only in the Serverpod repository.
* Refresh quota from the server after asking, and lock the composer when `QuotaStatus.isExhausted`.
* `AssistantLauncher` sits in `MaterialApp.builder`. It shows only while `AppShell` sets its `ValueNotifier<VoidCallback?>` (only on the Family tab when chat is closed); `null` hides it.
* The chat is bound to one family: `AssistantController.familyGroupId` is read once from `activeFamilyId` when the screen opens. `open`, `_ask` and chat actions refuse when the active family changed; `AppShell` closes the chat on a family change.
* AI action proposals run only after user confirmation: meal plan CRUD through `confirmMealPlanAction`, shopping via `ShoppingTaskSheet`, family task creation via `FamilyTaskSheet`, recipe create/update via `RecipeProposalSheet`, and delete actions (`deleteMealPlan`, `deleteTask`, `deleteRecipe`) via red button + `AlertDialog`. Proposals are not saved with the conversation.
* The assistant never writes data directly. Mutations go through `AppShell` callbacks to `TasksController`, `RecipesController`, `MealPlanEntry` and `FridgeItem` endpoints, always guarded by `isFamilyCurrent`.
* Accessibility floor for this feature: 48 dp targets (`AppTouchTarget.min`), labels on icon-only controls, a visible alternative to every drag or swipe (long-press on the launcher, a delete button on conversation rows), and `MediaQuery.disableAnimationsOf` respected.
* UI text stays in Vietnamese.
* Fridge proposals show only the newest pending card (supporting add, deduct, update, delete) and require explicit apply before stock changes.
* Shared expiry dates use `vietnamDate` helpers instead of local midnight parsing.

## Tests

Run `flutter test test/features/assistant_controller_test.dart test/features/assistant_launcher_test.dart test/features/assistant_shopping_test.dart test/features/assistant_actions_crud_test.dart test/features/assistant_recipe_crud_test.dart test/features/assistant_settings_test.dart` from `intelli_homemaker_flutter`.

_Drafted by /sync from the introducing change, worth a quick human pass._
