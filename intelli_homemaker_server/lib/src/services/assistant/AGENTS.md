# Assistant AI service

## Key files

| File | Owns |
|---|---|
| `assistant_ask_service.dart` | One `ask` turn: reserve and release the quota, map unexpected errors to `aiUnavailable`, write the metrics log line |
| `assistant_conversations.dart` | Public entry: conversation storage, 6-message window, transactional writes, `revokeConsent`, retention |
| `assistant_service.dart` | Orchestrates one question: load context, call the AI at most twice, assemble the reply |
| `ai_client_factory.dart` | Picks Gemini or OpenAI from `passwords.yaml` |
| `ai_chat_client.dart` | Provider result, `AiUnavailableError`, and what every client must keep |
| `ai_http_sender.dart` | Timeout, one retry, HTTP error mapping shared by both clients; `readTokens` |
| `gemini_chat_client.dart` | Builds the Gemini request body and reads its response |
| `openai_chat_client.dart` | Builds the OpenAI / Codex Responses API body (`gpt-6-luna`, strict JSON Schema normalization) and reads its response |
| `assistant_context_loader.dart` | Reads the database only: default family context and `fetchContext` requests |
| `context/assistant_context.dart` | `AssistantContextBundle`, `IndexedMealPlan`, `IndexedFamilyTask`, `ExtraContextSection` |
| `context/context_fetch_request.dart` | Reads and checks the AI's `fetchContext` requests |
| `prompt/assistant_instructions.dart` | The instructions text, character for character |
| `prompt/assistant_context_formatter.dart` | Writes context data as text |
| `prompt/assistant_prompt_builder.dart` | Joins instructions and data blocks |
| `reply/assistant_response_schema.dart` | The two JSON schemas, action type names come from the registry |
| `reply/assistant_reply_parser.dart` | Reads the AI JSON into `ParsedReply` (dedup and the 3 action cap live here) |
| `reply/catalog_resolver.dart` | Matches ingredient names to `FoodItem` and `MeasuringUnit` |
| `actions/assistant_action_handler.dart` | Handler interface, `ActionParseContext`, shared field readers |
| `actions/meal_plan_actions.dart`, `task_actions.dart`, `recipe_actions.dart` | One handler class per action type |
| `actions/assistant_action_registry.dart` | Handlers in the order sent to the AI |
| `ask_deadline.dart` | The shared 50 s budget of one ask; every AI call gets the time left as its `timeout` |
| `../meal_plan_change_service.dart` | Confirmed meal plan changes in one transaction (move, swap, merge, remove a dish) |
| `assistant_limits.dart`, `assistant_text.dart` | Limits, and pure text and date helpers |
| `assistant_settings_service.dart` | Per-user AI preferences (`allowUnsavedMealPlan`) |
| `assistant_quota_service.dart` | Daily ask limit, quota reservation, and rollback on provider failure |
| `meal_suggestion_service.dart` | Recipe candidates (`R1..Rn`, editable markers), ranking, have and missing ingredients |
| `fridge_proposal_service.dart` | Converts AI fridge changes (add, deduct, update, delete) into an editable proposal |
| `../ai_consent_service.dart` | Server verified consent (`currentConsentVersion = 4`), tied to the recipient (`recipientId`) |
| `../fridge_change_service.dart`, `../fridge_stock_service.dart`, `../fridge_deduction.dart` | Apply confirmed fridge changes and share stock logic |
| `../../future_calls/assistant_conversation_cleanup_future_call.dart` | Daily deletion of conversations unused for 30 days |

## Conventions

* Read API keys and provider config only from `Session.passwords` (`geminiApiKey` by default; `aiProvider: 'codex'`/`'openai'` with `codexApiKey`/`openaiApiKey`, optional `codexModel`, `codexBaseUrl`, `codexReasoningEffort`).
* Never put questions, answers, names, IDs, or API keys in logs or exceptions.
* Send only fridge data needed for the current prompt.
* Use `AiUnavailableError` for provider failures and keep the public message in Vietnamese.
* `MealSuggestion.missingItems` comes only from server data: recipe ingredients, or catalog `FoodItem`s matched by normalized name. Never take ids from the model.
* `AI` `actions` (meal plan CRUD, shopping & family task CRUD, recipe CRUD) are proposals only: `AssistantReplyParser` and the action handlers validate short refs (`R`, `M`, `T`), enforce `[có quyền sửa/xóa]` before allowing `updateRecipe`/`deleteRecipe`, drops anything invalid, and nothing runs until the app confirms through normal endpoints.
* `AssistantContextLoader` masks all IDs behind short refs (`R`, `M`, `T`) and strips control tags (`[PERSONAL]`, `[DONE]`) and PII before sending prompts; `fetchContext` supports up to 2 extra read requests in turn 1 without consuming extra quota.
* Keep provider calls behind `AiChatClient`. Dependencies go through constructors (`AssistantService(clients:)`, `AssistantQuotaService(limitReader:)`); there is no mutable static in this folder.
* Keep quota reservation and failure rollback in `AssistantQuotaService`; a successful quota check is consumed only when the provider call succeeds.
* Fridge chat proposals never write stock. `FridgeChangeService` applies only confirmed lines and rejects negative stock.
* Treat new expiry values as Vietnam local dates. Do not convert them through local device timezone midnight.
* The text sent to the AI is pinned by golden files in `test/goldens/assistant/`. A deliberate change to instructions, schemas or request bodies needs `UPDATE_GOLDENS=1 dart test <file>` and a review of the diff before commit.
* Action handlers are pure: no thrown errors, no database reads. A wrong action is dropped, never the whole reply.
* Meal plan actions touch only `targetDish`. An unknown or ambiguous dish drops the proposal; `deleteMealPlan` never falls back to deleting the whole meal. The AI fills `targetDish` even when the user named no dish, so a swap in a meal with several dishes also needs `userNamedDish` (checked against the user's own messages).
* Consent is per recipient (`AiClientFactory.resolve`). A new recipient needs a new consent; `giveConsent` rejects a stale recipient with `recipientChanged`.
* Every AI call takes `timeout` from the shared `AskDeadline`. Do not add a call without it. `maxOutputTokens` is 6000, so a worst case call can use most of the 50 s budget.

## Add an action type

1. Add the value to `assistant_action_type.spy.yaml`.
2. Write one `AssistantActionHandler` and add one line to `AssistantActionRegistry.standard`. The parser and the JSON schema pick it up.
3. Add the instruction to `prompt/assistant_instructions.dart`. A new field goes into `reply/assistant_response_schema.dart`.
4. Re-capture the golden files and read the diff.
5. Add the confirmation card in Flutter.

## Tests

Run `dart test test/unit test/integration/assistant_endpoint_test.dart` from `intelli_homemaker_server`. Integration tests build the endpoint through `test/integration/support/assistant_harness.dart` (fake AI, fake limit).

_Drafted by /sync from the introducing change, worth a quick human pass._
