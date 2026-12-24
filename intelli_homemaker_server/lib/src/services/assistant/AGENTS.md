# Assistant AI service

## Key files

| File | Owns |
|---|---|
| `ai_chat_client.dart` | Provider result and client contract |
| `assistant_context_loader.dart` | Loads default family context and handles 2-turn `fetchContext` requests without PII/UUIDs |
| `assistant_conversations.dart` | Public entry: conversation storage, 6-message window, transactional writes, retention |
| `assistant_service.dart` | Prompt builder, AI call, 10-action & `RecipeDraftProposal` parsing (internal to `AssistantConversations`) |
| `assistant_settings_service.dart` | Per-user AI preferences (`allowUnsavedMealPlan`) |
| `../../future_calls/assistant_conversation_cleanup_future_call.dart` | Daily deletion of conversations unused for 30 days |
| `meal_suggestion_service.dart` | Recipe candidates (`R1..Rn`, editable markers), ranking, have and missing ingredients |
| `gemini_chat_client.dart` | Gemini HTTP adapter, timeout, retry, and response parsing |
| `openai_chat_client.dart` | OpenAI / Codex Responses API adapter (`gpt-6-luna`), strict JSON Schema normalization, timeout, retry |
| `assistant_quota_service.dart` | Daily ask limit, quota reservation, and rollback on provider failure |
| `../ai_consent_service.dart` | Server verified consent (`currentConsentVersion = 4`) for sending family data to Gemini |
| `fridge_proposal_service.dart` | Converts AI fridge changes (add, deduct, update, delete) into an editable proposal |
| `../fridge_change_service.dart` | Applies confirmed fridge changes with duplicate protection |
| `../fridge_stock_service.dart` | Shares stock transaction logic for fridge writes |
| `../fridge_deduction.dart` | Splits stock deductions across fridge units |
| `../../helpers/unit_conversion_helper.dart` | Converts stock quantities between units |
| `../../helpers/vietnam_date_helper.dart` | Keeps expiry dates on Vietnam calendar dates |

## Conventions

* Read API keys and provider config only from `Session.passwords` (`geminiApiKey` by default; `aiProvider: 'codex'`/`'openai'` with `codexApiKey`/`openaiApiKey`, optional `codexModel`, `codexBaseUrl`, `codexReasoningEffort`).
* Never put questions, answers, names, IDs, or API keys in logs or exceptions.
* Send only fridge data needed for the current prompt.
* Use `AiUnavailableError` for provider failures and keep the public message in Vietnamese.
* `MealSuggestion.missingItems` comes only from server data: recipe ingredients, or catalog `FoodItem`s matched by normalized name. Never take ids from the model.
* `AI` `actions` (meal plan CRUD, shopping & family task CRUD, recipe CRUD) are proposals only: `parseReply` validates short refs (`R`, `M`, `T`), enforces `[có quyền sửa/xóa]` before allowing `updateRecipe`/`deleteRecipe`, drops anything invalid, and nothing runs until the app confirms through normal endpoints.
* `AssistantContextLoader` masks all IDs behind short refs (`R`, `M`, `T`) and strips control tags (`[PERSONAL]`, `[DONE]`) and PII before sending prompts; `fetchContext` supports up to 2 extra read requests in turn 1 without consuming extra quota.
* Keep provider calls behind `AiChatClient`; tests replace `AssistantService.clientFactory`.
* Keep quota reservation and failure rollback in `AssistantQuotaService`; a successful quota check is consumed only when the provider call succeeds.
* Fridge chat proposals never write stock. `FridgeChangeService` applies only confirmed lines and rejects negative stock.
* Treat new expiry values as Vietnam local dates. Do not convert them through local device timezone midnight.

## Tests

Run `dart test test/unit test/integration/assistant_endpoint_test.dart` from `intelli_homemaker_server`.

_Drafted by /sync from the introducing change, worth a quick human pass._
