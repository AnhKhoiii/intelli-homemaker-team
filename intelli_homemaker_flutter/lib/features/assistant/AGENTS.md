# Assistant chat

## Key files

| File | Owns |
|---|---|
| `application/assistant_controller.dart` | Consent, open/startNew conversation, sending, retry, and chat state |
| `application/fridge_proposal_controller.dart` | State of the fridge change card (newest pending only) |
| `application/action_proposal_controller.dart` | `run` (working, done, failed, family check), `addToMealPlan`, `markDone`, `markFailed` |
| `application/assistant_task_actions.dart`, `assistant_recipe_actions.dart` | Write interfaces for tasks and recipes; implemented by `lib/app/assistant_task_gateway.dart` and `assistant_recipe_gateway.dart` |
| `presentation/actions/` | One `ActionProposalHandler` per proposal kind (`meal_plan_`, `task_`, `recipe_proposals.dart`) and `ActionProposalRegistry.standard` |
| `presentation/assistant_conversations_screen.dart` | Conversation list: reopen, new, swipe to delete |
| `domain/consent_status.dart` | `ConsentStatus` and the AI recipient the consent card names |
| `data/assistant_*_repository.dart` | Six small contracts (consent, chat, conversation, fridge, meal plan, settings) and the `AssistantRepositories` bundle |
| `data/serverpod/` | Six Serverpod classes, `assistant_call_guard.dart`, and pure mappers and rules |
| `data/mock_assistant_repository.dart` | Mock that implements all six interfaces; `asRepositories` bundles it. Same contract as the Serverpod classes |
| `presentation/assistant_chat_screen.dart` | Builds the three controllers, picks the body by state, opens child screens |
| `presentation/widgets/assistant_chat_app_bar.dart`, `revoke_consent_dialog.dart` | Title, history button, menu; revoke consent dialog |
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

* Keep AI data access behind the six small interfaces. A screen takes only the one it needs; `AssistantRepositories` stops at `AppShell`.
* The server owns conversation history. The controller keeps only `conversationId`; it never sends history.
* `open`, `startNew`, `revokeConsent` and `_ask` share one generation counter (`_conversationSeq`); a late reply or load from an older generation is dropped.
* `MyApp` never disposes the app-lifetime launcher notifier; `AppShell` clears it only while it still holds its own callback.
* Show consent as server verified state; do not infer consent in the UI. Consent is per recipient: `giveConsent(recipientId)` sends the recipient the card showed, and `recipientChanged` refreshes the card. After consent, call `resumeAfterConsent`, not `open`, so a question rejected with `consentRequired` can still be sent again.
* Meal plan proposals work on one dish (`AssistantActionView.targetDish`, `newDish`, `keptDishes`). The server merges in one transaction (`changeMeal`, `removeDish`); the app never reads then writes an entry itself. Call `onMealPlanChanged` before checking `mounted`, so the meal plan reloads even when the chat is closed.
* Map `AssistantException` codes to `AssistantFailure` only in `data/serverpod/` (`guardAssistantCall`).
* Refresh quota from the server after asking, and lock the composer when `QuotaStatus.isExhausted`.
* `AssistantLauncher` sits in `MaterialApp.builder`. It shows only while `AppShell` sets its `ValueNotifier<VoidCallback?>` (only on the Family tab when chat is closed); `null` hides it.
* The chat is bound to one family: `AssistantController.familyGroupId` is read once from `activeFamilyId` when the screen opens. `open`, `_ask` and chat actions refuse when the active family changed; `AppShell` closes the chat on a family change.
* AI action proposals run only after user confirmation: each kind is one `ActionProposalHandler` in the registry: meal plan CRUD through `ActionProposalController.run`, shopping via `ShoppingTaskSheet`, family task creation via `FamilyTaskSheet`, recipe create/update via `RecipeProposalSheet`, and delete actions (`deleteMealPlan`, `deleteTask`, `deleteRecipe`) via red button + `AlertDialog`. Proposals are not saved with the conversation.
* The assistant never writes data directly. Mutations go through `AppShell` callbacks to `TasksController`, `RecipesController`, `MealPlanEntry` and `FridgeItem` endpoints, always guarded by `isFamilyCurrent`.
* Accessibility floor for this feature: 48 dp targets (`AppTouchTarget.min`), labels on icon-only controls, a visible alternative to every drag or swipe (long-press on the launcher, a delete button on conversation rows), and `MediaQuery.disableAnimationsOf` respected.
* UI text stays in Vietnamese.
* Fridge proposals show only the newest pending card (supporting add, deduct, update, delete) and require explicit apply before stock changes.
* Shared expiry dates use `vietnamDate` helpers instead of local midnight parsing.

## Add a data function

Add it to the one small interface that owns it, then to both the Serverpod class and the Mock. `test/features/assistant_repositories_contract_test.dart` runs the shared contract table on both; add a row there when the function has a rule.

## Add a proposal kind

1. Add the value to `AssistantActionKind` and a branch in `data/serverpod/assistant_action_mapper.dart`.
2. Write an `ActionProposalHandler` in `presentation/actions/` and add one line to `ActionProposalRegistry.standard`.
3. Do not touch `ActionProposalCard`, `ChatMessageList` or the chat screen. `test/features/action_proposal_registry_test.dart` fails if a kind has no handler.

## Tests

Run `flutter test test/features/assistant_repositories_contract_test.dart test/features/assistant_controller_test.dart test/features/assistant_launcher_test.dart test/features/assistant_shopping_test.dart test/features/assistant_actions_crud_test.dart test/features/assistant_recipe_crud_test.dart test/features/assistant_settings_test.dart test/features/assistant_conversations_screen_test.dart test/features/assistant_fridge_proposal_test.dart test/features/assistant_meal_plan_actions_test.dart test/features/assistant_quota_test.dart test/features/assistant_suggestions_test.dart test/features/fridge_proposal_card_test.dart` from `intelli_homemaker_flutter`.

_Drafted by /sync from the introducing change, worth a quick human pass._
