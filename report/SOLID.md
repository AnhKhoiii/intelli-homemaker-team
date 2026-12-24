# Áp dụng SOLID vào Intelli Homemaker

Tài liệu này dùng cho báo cáo môn học. Mỗi nguyên tắc có một ví dụ trước và sau lấy từ code thật của dự án, kèm đường dẫn file và lý do. Cuối tài liệu có sơ đồ lớp của phần trợ lý AI.

Đợt refactor không đổi hành vi. Giao diện, API và bảng dữ liệu giữ nguyên, không có migration. Test hiện có là lưới an toàn.

**Cách xem phần "trước".** Code "trước" là bản ở commit `d4e7054` (`git show d4e7054:<đường dẫn>`). Code "sau" là bản hiện tại trong thư mục làm việc. Số dòng ghi dưới đây đo bằng `wc -l` trên hai bản đó.

## Bảng tóm tắt

| Nguyên tắc | Ví dụ chính | Trước | Sau |
|---|---|---|---|
| S, một lý do để đổi | `FamilyTaskEndpoint` | 200 dòng, vừa kiểm quyền vừa giữ luật nghiệp vụ | 72 dòng, chỉ kiểm quyền rồi gọi service |
| O, thêm mà không sửa cũ | Sổ đăng ký đề xuất của trợ lý | một `switch` dài, thêm loại phải sửa nó | thêm một lớp và một dòng đăng ký |
| L, thay nhau được | `AiChatClient` và `TaskRepository` | controller hỏi kiểu cụ thể (`is ServerpodTaskRepository`) | controller chỉ biết interface, một bộ test chung cho hai client AI |
| I, interface nhỏ | `AssistantRepository` | một interface gần 20 hàm | sáu interface nhỏ, mỗi màn nhận đúng nhóm cần |
| D, phụ thuộc truyền vào | `ServerpodTaskRepository`, `AssistantService`, `AppWiring` | tự lấy biến `client` toàn cục, tự gọi hàm static | nhận qua constructor, một nơi duy nhất nối lại |

## S, mỗi lớp chỉ có một lý do để thay đổi

**Trước.** `intelli_homemaker_server/lib/src/endpoints/family_task_endpoint.dart` (200 dòng) làm bốn việc trong cùng một hàm `create`: xác định người gọi, kiểm thành viên gia đình, áp luật việc cá nhân và người được giao, rồi tạo lời nhắc.

```dart
final isPersonal = FamilyTaskService.isPersonalDescription(task.description);
final sanitizedTask = task.copyWith(
  scheduledNotifyInstanceId: null,
  assignedToId: isPersonal ? currentUser.id! : task.assignedToId,
);
if (!isPersonal) {
  final isAssigneeMember = await _familyGroups.isMember(/* ... */);
  if (!isAssigneeMember) {
    throw const ValidationException('Người được giao việc phải là thành viên ...');
  }
}
final created = await _tasks.create(session, sanitizedTask, creatorAppUserId: currentUser.id!);
// rồi tiếp tục tạo ScheduledNotifyInstance cho lời nhắc
```

Mỗi endpoint khác cũng chép lại hàm kiểm quyền riêng của nó.

**Sau.** Cùng file (72 dòng) chỉ còn kiểm quyền rồi gọi service.

```dart
Future<FamilyTask> create(Session session, FamilyTask task) async {
  final caller = await _access.requireCaller(session);
  await _access.requireMember(session, task.familyGroupId, caller.id!);
  return _tasks.create(session, task, creatorAppUserId: caller.id!);
}
```

- Kiểm tra người gọi và thành viên nằm ở `intelli_homemaker_server/lib/src/access/family_access.dart` (`FamilyAccess`), dùng chung cho mọi endpoint.
- Luật việc cá nhân, người được giao và lời nhắc nằm ở `intelli_homemaker_server/lib/src/services/family_task_service.dart`.

**Lý do.** Đổi luật việc cá nhân chỉ sửa service. Đổi cách kiểm quyền chỉ sửa `FamilyAccess`. Endpoint không còn lý do nào để đổi ngoài danh sách API.

**Ví dụ lớn hơn.** `intelli_homemaker_server/lib/src/services/assistant/assistant_service.dart` từ 1843 dòng xuống 319 dòng. Chọn dịch vụ AI, dựng lời nhắc, đọc câu trả lời và kiểm từng loại đề xuất giờ là các file riêng trong cùng thư mục: `ai_client_factory.dart`, `prompt/`, `reply/`, `actions/`, `context/`.

**Phía Flutter.** `intelli_homemaker_flutter/lib/app/app_shell.dart` từ 500 dòng xuống 319 dòng. Việc tạo controller và tải lại khi đổi gia đình chuyển sang `lib/app/app_controllers.dart`. Việc chọn repository thật hay Mock chuyển sang `lib/app/app_wiring.dart`. `main.dart` từ 160 dòng xuống 45 dòng.

## O, thêm tính năng bằng code mới, ít sửa code cũ

**Trước.** Thẻ đề xuất của trợ lý (`intelli_homemaker_flutter/lib/features/assistant/presentation/widgets/action_proposal_card.dart`) quyết định tiêu đề, biểu tượng và hành động xác nhận bằng nhiều `switch (action.kind)`.

```dart
return switch (action.kind) {
  AssistantActionKind.addToMealPlan => /* tiêu đề */,
  AssistantActionKind.updateMealPlan => /* tiêu đề */,
  AssistantActionKind.deleteMealPlan => /* tiêu đề */,
  // ... đủ 10 loại, lặp lại ở biểu tượng và ở nút xác nhận
};
```

Thêm loại đề xuất thứ 11 nghĩa là sửa từng `switch` này, và có thể quên một chỗ.

**Sau.** Mỗi loại là một lớp cài `ActionProposalHandler`, đăng ký ở một nơi.

- Interface: `intelli_homemaker_flutter/lib/features/assistant/presentation/actions/action_proposal_handler.dart`
- Sổ đăng ký: `intelli_homemaker_flutter/lib/features/assistant/presentation/actions/action_proposal_registry.dart` (`ActionProposalRegistry.standard`)
- Các lớp: `meal_plan_proposals.dart`, `task_proposals.dart`, `recipe_proposals.dart` cùng thư mục

Server làm giống vậy cho phần đọc câu trả lời của AI: `intelli_homemaker_server/lib/src/services/assistant/actions/assistant_action_handler.dart` và `assistant_action_registry.dart` (`AssistantActionRegistry.standard`). Nếu hai lớp cùng khai báo một loại, sổ đăng ký ném `ArgumentError` ngay khi tạo.

**Lý do.** Thêm một loại đề xuất mới là thêm một lớp và một dòng trong `standard`. Code của mười loại cũ không bị sửa, nên không thể vô tình làm hỏng chúng.

**Giới hạn cần nói thật.** Thứ tự trong `AssistantActionRegistry.standard` là chuẩn cho `enum` gửi sang AI. Đổi thứ tự là đổi nội dung gửi, nên thêm loại mới vẫn phải đặt đúng chỗ trong danh sách. Test `assistant_action_registry_test.dart` và `assistant_goldens_test.dart` giữ điều này.

## L, mọi bản cài đặt dùng thay nhau được

**Trước (Flutter).** `TasksController` kiểm kiểu cụ thể của repository để chọn cách gọi, trong `intelli_homemaker_flutter/lib/features/tasks/application/tasks_controller.dart`.

```dart
if (updateDescription && repo is ServerpodTaskRepository) {
  updated = await repo.updateTaskDetails(task, updateDescription: true);
} else if (updateDescription && repo is MockTaskRepository) {
  updated = await repo.updateTaskDetails(task, updateDescription: true);
} else {
  updated = await repo.updateTask(task);
}
```

Hai bản cài đặt không thay nhau được: bản thứ ba sẽ rơi vào nhánh `else` và âm thầm bỏ qua mô tả.

**Sau.** Hợp đồng nằm trong interface `TaskRepository` (`intelli_homemaker_flutter/lib/features/tasks/data/task_repository.dart`), controller chỉ gọi một hàm.

```dart
final updated = await repository.updateTask(
  task,
  updateDescription: updateDescription,
);
```

`TasksController` không còn import bản Serverpod hay bản Mock.

**Phía server.** `AiChatClient` (`intelli_homemaker_server/lib/src/services/assistant/ai_chat_client.dart`) có hai bản cài đặt, `GeminiChatClient` và `OpenAiChatClient`. Hợp đồng được viết trong chú thích của interface (lỗi dịch vụ là `AiUnavailableError`, bộ lọc an toàn chặn thì trả `AiStopReason.blocked`). Test `intelli_homemaker_server/test/unit/ai_chat_client_contract_test.dart` chạy cùng một bộ kiểm tra cho cả hai client về hết giờ, thử lại và đổi mã lỗi HTTP.

**Lý do.** Bằng chứng cho L là một bộ test chung chạy trên mọi bản cài đặt. Thêm một nhà cung cấp AI thứ ba thì chỉ cần thêm một `_Provider` vào test.

## I, interface nhỏ, nơi dùng không phải biết hàm nó không cần

**Trước.** `AssistantRepository` (`intelli_homemaker_flutter/lib/features/assistant/data/assistant_repository.dart`, bản cũ) gộp gần 20 hàm của sáu nhóm khác nhau: đồng ý, hỏi đáp và lượt, danh sách cuộc trò chuyện, tủ lạnh, lịch ăn và cài đặt.

```dart
abstract class AssistantRepository {
  Future<bool> getConsentStatus();
  Future<QuotaStatus> getQuota();
  Future<AssistantAnswer> ask({/* ... */});
  Future<List<FridgeFood>> searchFoods(String query);
  Future<FridgeApplyResult> applyFridgeChanges(FridgeProposal proposal);
  Future<List<ConversationSummary>> listConversations();
  Future<void> updateMealPlanEntry({/* ... */});
  Future<bool> getAllowUnsavedMealPlan();
  // ...
}
```

Màn lịch sử trò chuyện chỉ cần ba hàm nhưng phải biết hết. Bản Mock cũng phải cài tất cả.

**Sau.** Sáu interface nhỏ trong cùng thư mục `intelli_homemaker_flutter/lib/features/assistant/data/`:

- `assistant_consent_repository.dart`
- `assistant_chat_repository.dart`
- `assistant_conversation_repository.dart`
- `assistant_fridge_repository.dart`
- `assistant_meal_plan_repository.dart`
- `assistant_settings_repository.dart`

`assistant_repositories.dart` gói sáu nhóm đó (`AssistantRepositories`) chỉ để chuyển tới `AppShell`. Màn nào cũng nhận đúng interface nó cần, không nhận cả gói. Bản Serverpod nằm ở `data/serverpod/`, mỗi nhóm một lớp.

**Lý do.** Test của một màn chỉ cần làm giả vài hàm. Đổi một nhóm (ví dụ lịch ăn) không buộc các màn khác biên dịch lại cho nhóm đó.

**Còn lại, nói thật.** `AssistantRepository` cũ vẫn còn như một gói tạm cho `MockAssistantRepository` và test (chú thích trong file ghi rõ không dùng cho code mới).

## D, phụ thuộc vào thứ được truyền vào

**Ví dụ 1, Flutter.** `ServerpodTaskRepository` (`intelli_homemaker_flutter/lib/features/tasks/data/serverpod_task_repository.dart`).

Trước, repository tự rút về biến toàn cục khi không được truyền `client`:

```dart
ServerpodTaskRepository({this.client, this.activeFamilyGroupIdProvider});
final protocol.Client? client;
protocol.Client get _client => client ?? app_client.client;
```

Sau, `client` bắt buộc và file không còn import `client.dart`:

```dart
ServerpodTaskRepository({required this.client, this.activeFamilyGroupIdProvider});
final protocol.Client client;
```

Cùng cách làm này áp dụng cho `ServerpodMealPlanRepository` và `ServerpodSettingsRepository`. `SignInScreen`, `SettingsScreen` và `DeleteAccountScreen` cũng bắt buộc nhận `AuthClient` thay vì đọc `defaultAuthClient`.

**Ví dụ 2, server.** `AssistantService` (`intelli_homemaker_server/lib/src/services/assistant/assistant_service.dart`).

Trước, cách tạo client AI là một biến static mà test phải ghi đè rồi nhớ trả lại:

```dart
static AiChatClient? Function(Session session) clientFactory = defaultClientFactory;
```

Sau, dịch vụ AI truyền qua constructor, mặc định là `AiClientFactory.forSession`:

```dart
AssistantService({/* ... */ AiChatClient? Function(Session session)? clients,
                  AssistantActionRegistry? actions})
  : _clients = clients ?? AiClientFactory.forSession,
    _actions = actions ?? AssistantActionRegistry.standard,
```

**Ví dụ 3, nơi nối duy nhất.** `intelli_homemaker_flutter/lib/app/app_wiring.dart` (`AppWiring`) là nơi duy nhất của app người dùng đọc biến `client` toàn cục. Nó chọn bản Serverpod hay bản Mock cho từng repository, giữ gia đình đang chọn, và dựng `AppShell`. `AppShell` nhận repository qua constructor và giao việc tạo controller cho `lib/app/app_controllers.dart`.

**Lý do.** Phụ thuộc đi vào từ ngoài thì test thay được bằng bản giả mà không đụng biến toàn cục. Mọi chỗ cần chọn bản thật hay Mock gom về một file.

**Ngoại lệ còn lại.** Các hàm catalog trong `intelli_homemaker_flutter/lib/shared/utils/` vẫn gọi `client` trực tiếp, và `admin_main.dart` vẫn đọc `client` ở điểm vào của app quản trị. Hai chỗ này chưa được refactor.

## Sơ đồ lớp: trợ lý AI

Sơ đồ dùng Mermaid, GitHub tự vẽ khi mở file này. Chỉ vẽ các lớp tiêu biểu, không vẽ hết.

### Phía server

```mermaid
classDiagram
  direction LR
  class AssistantEndpoint {
    kiểm quyền
  }
  class FamilyAccess {
    requireCaller()
    requireMember()
  }
  class AssistantAskService {
    lượt hỏi và log
  }
  class AssistantQuotaService
  class AssistantConversations
  class AssistantService {
    clients
    actions
  }
  class AiChatClient {
    <<interface>>
  }
  class GeminiChatClient
  class OpenAiChatClient
  class AiClientFactory {
    forSession()
  }
  class AssistantActionHandler {
    <<interface>>
    type
    parse()
  }
  class AssistantActionRegistry {
    standard
    handlerFor()
  }
  class AddToMealPlanAction
  class UpdateTaskAction
  class CreateRecipeAction

  AssistantEndpoint --> FamilyAccess
  AssistantEndpoint --> AssistantAskService
  AssistantAskService --> AssistantQuotaService
  AssistantAskService --> AssistantConversations
  AssistantService --> AiChatClient
  AssistantService --> AssistantActionRegistry
  AiClientFactory ..> AiChatClient : tạo
  GeminiChatClient ..|> AiChatClient
  OpenAiChatClient ..|> AiChatClient
  AssistantActionRegistry o-- AssistantActionHandler
  AddToMealPlanAction ..|> AssistantActionHandler
  UpdateTaskAction ..|> AssistantActionHandler
  CreateRecipeAction ..|> AssistantActionHandler
```

Đọc sơ đồ theo nguyên tắc:

- **S**: endpoint chỉ kiểm quyền, `AssistantAskService` lo lượt hỏi và log, `AssistantService` lo gọi AI và đọc kết quả. Sơ đồ không vẽ chỗ `AssistantService` được gọi tới, vì nó nằm ngoài phạm vi các lớp tiêu biểu ở đây.
- **O**: thêm loại đề xuất là thêm một `AssistantActionHandler` mới vào sổ đăng ký.
- **L**: `GeminiChatClient` và `OpenAiChatClient` dùng thay nhau được qua `AiChatClient`.
- **D**: `AssistantService` nhận `AiChatClient` và sổ đăng ký qua constructor.

### Phía Flutter

```mermaid
classDiagram
  direction LR
  class AppWiring {
    buildSignedInApp()
  }
  class AppShell {
    điều hướng
  }
  class AppControllers {
    tạo và tải lại
  }
  class AssistantChatScreen
  class AssistantConsentRepository {
    <<interface>>
  }
  class AssistantChatRepository {
    <<interface>>
  }
  class AssistantMealPlanRepository {
    <<interface>>
  }
  class ServerpodAssistantChatRepository
  class MockAssistantRepository
  class ActionProposalRegistry
  class ActionProposalHandler {
    <<interface>>
  }

  AppWiring --> AppShell : dựng
  AppShell --> AppControllers
  AppShell --> AssistantChatScreen
  AssistantChatScreen --> AssistantConsentRepository
  AssistantChatScreen --> AssistantChatRepository
  AssistantChatScreen --> AssistantMealPlanRepository
  ServerpodAssistantChatRepository ..|> AssistantChatRepository
  MockAssistantRepository ..|> AssistantChatRepository
  MockAssistantRepository ..|> AssistantConsentRepository
  AssistantChatScreen --> ActionProposalRegistry
  ActionProposalRegistry o-- ActionProposalHandler
```

Đọc sơ đồ theo nguyên tắc:

- **I**: màn chat nhận từng interface nhỏ.
- **L**: bản Serverpod và bản Mock cùng cài interface nên đổi cho nhau được.
- **D**: `AppWiring` là nơi chọn bản nào, màn chat không tự chọn.
- **O**: `ActionProposalRegistry` giữ các lớp xử lý đề xuất.

## Cách tự kiểm lại

Chạy trong từng thư mục để thấy hành vi không đổi:

```bash
# server
cd intelli_homemaker_server && dart analyze && dart test
# Flutter
cd intelli_homemaker_flutter && flutter analyze && flutter test
```

Test `intelli_homemaker_server/test/unit/architecture_test.dart` giữ quy ước "endpoint không truy cập database trực tiếp". Phần quy ước chung nằm ở mục "Quy ước SOLID" trong `ARCHITECTURE.md`.
