# Intelli Homemaker — Kiến trúc Hệ thống Backend & Frontend

Tài liệu này tổng hợp toàn bộ tri thức kiến trúc, mô hình dữ liệu (models), dịch vụ (services), điểm cuối (endpoints) và quy ước phân quyền của dự án **Intelli Homemaker** (Serverpod + Flutter + PostgreSQL).

---

## 1. Tổng quan Kiến trúc

Hệ thống áp dụng kiến trúc phân tầng chuẩn của Serverpod:

```text
[Flutter Client] (intelli_homemaker_flutter)
       │ (Serverpod Client RPC / Protocol Serialization)
       ▼
[Endpoints Layer] (intelli_homemaker_server/lib/src/endpoints/)
       │ - Xác thực session (requireLogin, requiredScopes)
       │ - Kiểm tra quyền truy cập tài nguyên (Authorization / Membership)
       │ - Validate input & chuẩn hóa tham số
       ▼
[Services Layer] (intelli_homemaker_server/lib/src/services/)
       │ - Bảo vệ invariant nghiệp vụ của dữ liệu
       │ - Thao tác CSDL (CRUD, Transactions, Lock, Pagination)
       │ - Không phụ thuộc request/UI/session
       ▼
[Database Layer] (PostgreSQL managed by Serverpod)
```

### Quy ước xử lý lỗi (Exception Hierarchy)
Định nghĩa tại `intelli_homemaker_server/lib/src/services/service_exceptions.dart`:
- `ValidationException`: Dữ liệu đầu vào hoặc trạng thái vi phạm quy tắc nghiệp vụ.
- `NotFoundException`: Tài nguyên không tồn tại hoặc người gọi không có quyền biết đến sự tồn tại của nó.
- `ForbiddenException`: Người gọi đã đăng nhập nhưng không đủ quyền hoặc không phải thành viên.
- `ConflictException`: Thao tác xung đột với dữ liệu hiện có (ràng buộc khóa ngoại, quan hệ đang dùng).

---

## 2. Mô hình Dữ liệu (Domain Models & Database Schema)

Tất cả model được định nghĩa trong `intelli_homemaker_server/lib/src/models/` dạng `.spy.yaml`.

### 2.1. Nhóm Xác thực & Người dùng (Identity & User)
- **`AppUser`** (`table: app_user`):
  - `id`: `int?` (Khóa chính tự tăng).
  - `authUserId`: `UuidValue` (Khóa ngoại trỏ sang bảng `serverpod_auth_user` của module auth).
  - Quan hệ: Được tạo theo cơ chế lazy creation ở lần đầu user gọi API cần `AppUser` qua `AppUserService.getOrCreateByAuthUserId`.

### 2.2. Nhóm Gia đình (Family Domain)
- **`FamilyGroup`** (`table: family_group`):
  - `id`: `UuidValue` (gen_random_uuid_v7).
  - `name`: `String?` (Tên nhóm gia đình).
  - `createBy`: `AppUser?, relation` (`createById: int` - Trưởng nhóm).
  - `createdAt`: `DateTime?`.
- **`FamilyGroupAppUser`** (`table: family_group_app_user`):
  - Bảng quan hệ N-N giữa `FamilyGroup` và `AppUser`.
  - `familyGroup`: `FamilyGroup?, relation` (`familyGroupId: UuidValue`).
  - `appUser`: `AppUser?, relation` (`appUserId: int`).
  - `createdAt`: `DateTime?`.
- **`FamilyTask`** (`table: family_task`):
  - Công việc cần làm trong gia đình (mua sắm thực phẩm, việc nhà).
  - `scheduledNotifyInstance`: lời nhắc gắn kèm, **không bắt buộc** (`relation(optional)`). Chỉ server gán, khi công việc có hạn chót.
  - `id`: `UuidValue` (gen_random_uuid_v7).
  - `name`: `String?` (Tên công việc, max 150 ký tự).
  - `description`: `String?` (Mô tả, max 1000 ký tự).
  - `items`: `List<FoodItemInstance>` (Danh sách thực phẩm/nguyên liệu dạng JSON).
  - `familyGroup`: `FamilyGroup?, relation` (`familyGroupId: UuidValue`).
  - `assignedTo`: `AppUser?, relation` (`assignedToId: int` - Người được giao).
  - `createBy`: `AppUser?, relation` (`createById: int` - Người tạo task).
  - `dueDate`: `DateTime?` (Hạn chót hoàn thành).
  - `createdAt`: `DateTime?`.

### 2.3. Nhóm Thực phẩm & Tủ lạnh (Food & Inventory Domain)
- **`FoodItem`** (`table: food_item`):
  - Danh mục thực phẩm chuẩn dùng chung toàn hệ thống do admin quản trị.
  - `id`: `UuidValue` (gen_random_uuid_v7).
  - `name`: `String` (Tên thực phẩm).
  - `description`: `String?`.
  - `createdAt`: `DateTime?`.
- **`Category`** (`table: category`):
  - Danh mục phân loại thực phẩm (Rau củ, Thịt, Hải sản...).
  - `id`: `UuidValue` (gen_random_uuid_v7).
  - `name`: `String`.
  - `description`: `String?`.
  - `createdAt`: `DateTime?`.
- **`CategoryFoodItem`** (`table: category_food_item`):
  - Bảng liên kết N-N giữa `Category` và `FoodItem`.
  - `category`: `Category?, relation`.
  - `foodItem`: `FoodItem?, relation`.
  - `createdAt`: `DateTime?`.
- **`MeasuringUnit`** (`table: measuring_unit`):
  - Đơn vị đo lường (kg, g, lít, ml, quả, bó...).
  - `id`: `UuidValue` (gen_random_uuid_v7).
  - `name`: `String`.
  - `baseUnit`: `MeasuringUnit?, relation` (Đơn vị gốc để quy đổi).
  - `scaleFactor`: `double?` (Hệ số quy đổi so với đơn vị gốc).
  - `createdAt`: `DateTime?`.
- **`FoodItemInstance`** (Value Object, không có bảng riêng):
  - Dùng nhúng trong Task hoặc Recipe.
  - `foodItem`: `FoodItem?`.
  - `quantity`: `double` (default: 0).
  - `measuringUnit`: `MeasuringUnit?`.
- **`FridgeItem`** (`table: fridge_item`):
  - Quản lý thực phẩm thực tế đang lưu trữ trong tủ lạnh của một gia đình.
  - `id`: `UuidValue` (gen_random_uuid_v7).
  - `family`: `FamilyGroup?, relation` (`familyId: UuidValue`).
  - `foodItem`: `FoodItem?, relation` (`foodItemId: UuidValue`).
  - `quantity`: `double?` (default: 0).
  - `measuringUnit`: `MeasuringUnit?, relation` (`measuringUnitId: UuidValue`).
  - `expiry`: `DateTime?` (Hạn sử dụng). Quy ước (spec 0005):
    - Giá trị lưu là thời điểm UTC của 00:00 giờ Việt Nam ngày hết hạn (17:00Z ngày trước). Server làm tròn ở mọi chỗ ghi (`FridgeItemService.create/update`, `FridgeChangeService._add`).
    - Mọi "ngày" và "hôm nay" của hạn dùng tính theo giờ Việt Nam. App chỉ hỗ trợ giờ Việt Nam; máy ở múi giờ khác thấy dòng gợi ý `VietnamDateHint`.
    - Dữ liệu cũ không được chuyển đổi.
  - `createdAt`: `DateTime?`.

### 2.4. Nhóm Công thức & Kế hoạch Nấu ăn (Recipe & Meal Plan Domain)
- **`MealRecipe`** (`table: meal_recipe`):
  - Công thức nấu ăn chi tiết.
  - `id`: `UuidValue` (gen_random_uuid_v7).
  - `name`: `String` (Tên món ăn/công thức).
  - `description`: `String?`.
  - `mealType`: `String?` (Breakfast, Lunch, Dinner, Snack...).
  - `prepTimeMinutes`: `int?` (Thời gian chuẩn bị/nấu).
  - `servings`: `int?` (Khẩu phần ăn).
  - `creator`: `AppUser?, relation(optional, onDelete=SetNull)` (`creatorId: int?` - Người tạo công thức).
  - `familyGroup`: `FamilyGroup?, relation(optional, onDelete=SetNull)` (`familyGroupId: UuidValue?` - Gắn với không gian gia đình nếu có).
  - `isPublic`: `bool` (Công khai cho toàn bộ cộng đồng khám phá).
  - `ingredients`: `List<FoodItemInstance>` (Danh sách nguyên liệu).
  - `step`: `List<MealRecipeStep>` (Các bước chế biến).
  - `createdAt`: `DateTime?`.
- **`MealRecipeBookmark`** (`table: meal_recipe_bookmark`):
  - Bảng lưu trữ bookmark/công thức yêu thích của người dùng.
  - `id`: `UuidValue` (gen_random_uuid_v7).
  - `appUser`: `AppUser?, relation(onDelete=Cascade)` (`appUserId: int`).
  - `mealRecipe`: `MealRecipe?, relation(onDelete=Cascade)` (`mealRecipeId: UuidValue`).
  - `createdAt`: `DateTime?`.
- **`MealRecipeStep`** (Value Object):
  - `description`: `String?`.
- **`MealPlanEntry`** (`table: meal_plan_entry`):
  - Lịch lên kế hoạch bữa ăn của gia đình.
  - `id`: `UuidValue` (gen_random_uuid_v7).
  - `familyGroup`: `FamilyGroup?, relation` (`familyGroupId: UuidValue`).
  - `meals`: `List<MealRecipe>?` (Các món ăn dự kiến nấu).
  - `description`: `String?`.
  - `scheduledAt`: `DateTime?` (Thời gian bữa ăn).
  - `createdAt`: `DateTime?`.

### 2.5. Nhóm Lập lịch & Thông báo (Schedule & Notification)
- **`ScheduledNotifyInstance`** (`table: scheduled_notify_instance`):
  - Thông báo nhắc việc được lập lịch gửi tới người dùng.
  - `id`: `UuidValue` (gen_random_uuid_v7).
  - `description`: `String?`.
  - `target`: `AppUser?, relation` (`targetId: int`).
  - `scheduledAt`: `DateTime?`.
  - `createdAt`: `DateTime?`.

### 2.6. Nhóm Trợ lý AI (Assistant)
- **`AiConsent`** (`table: ai_consent`): Sự đồng ý gửi dữ liệu gia đình cho AI (phiên bản hiện tại `4`: gồm tủ lạnh, công thức nấu ăn, lịch bữa ăn, công việc gia đình, thống kê tiêu thụ tháng và lịch sử trò chuyện), mỗi `appUserId` một dòng (unique index, `onDelete=Cascade`). Gồm `version`, `consentedAt`, `revokedAt`.
- **`AssistantSettings`** (`table: assistant_settings`): Cài đặt trợ lý AI theo từng tài khoản (`appUserId` unique, `onDelete=Cascade`), gồm `allowUnsavedMealPlan` (mặc định `false`: có cho phép AI đề xuất thêm món chưa lưu công thức vào lịch ăn hay không) và `updatedAt`.
- **`AssistantDailyUsage`** (`table: assistant_daily_usage`): Số lượt hỏi trợ lý mỗi người mỗi ngày giờ Việt Nam (`usageDate` dạng `yyyy-MM-dd`, trường `usedCount` lưu ở cột `count` vì Serverpod giữ riêng tên đó). Unique (`appUserId`, `usageDate`), `onDelete=Cascade`. Không lưu nội dung hỏi đáp.
- Model không có bảng (`models/assistant/`): `AssistantRole`, `AssistantChatMessage`, `AssistantReply` (`text`, `suggestions`, `allergyApplied`, `quota`, `fridgeProposal`, `conversationId`, `actions`), `AssistantQuota` (`dailyLimit`, `remaining`), `AssistantSettingsView` (`allowUnsavedMealPlan`), `MealSuggestion` (`recipeId` rỗng khi món AI tự nghĩ; `missingItems: List<FoodItemInstance>` là nguyên liệu thiếu đã khớp danh mục, dùng để tạo công việc đi chợ), `AssistantAction` (`type: AssistantActionType` gồm 10 loại: `addToMealPlan`, `updateMealPlan`, `deleteMealPlan`, `createShoppingTask`, `createFamilyTask`, `updateTask`, `deleteTask`, `createRecipe`, `updateRecipe`, `deleteRecipe`), `RecipeDraftProposal` (bản nháp công thức cho `createRecipe` / `updateRecipe`, gồm `ingredients: List<FoodItemInstance>` đã khớp danh mục và `unmatchedIngredients`), `AssistantErrorCode`, `AssistantException` (`exception:`, app nhận được `code` và `message`).
- **`AssistantConversation`** (`table: assistant_conversation`): cuộc trò chuyện của một `appUser` trong một `familyGroup` (cả hai `onDelete=Cascade`), `title` (60 ký tự đầu câu hỏi đầu tiên), `createdAt`, `updatedAt`. Index (`appUserId`, `updatedAt`) và (`updatedAt`).
- **`AssistantConversationMessage`** (`table: assistant_conversation_message`): `conversation` (`onDelete=Cascade`), `role`, `text`, `suggestions` (JSON, giữ cả `missingItems` để mở lại vẫn thêm đi chợ được), `allergyApplied`, `createdAt`. Index (`conversationId`, `createdAt`).
- Model không có bảng: `AssistantConversationSummary` (`id`, `title`, `updatedAt`), `AssistantConversationView` (`id`, `title`, `messages`). `AssistantReply.conversationId`; `AssistantErrorCode.conversationNotFound`.
- Tin nhắn được lưu từ đồng ý bản 3. Cuộc không dùng quá 30 ngày bị xóa tự động; rút lại đồng ý xóa toàn bộ cuộc của người đó.
- **`FridgeChatApply`** (`table: fridge_chat_apply`): khóa chống ghi trùng khi xác nhận thay đổi tủ từ chat (`id` là `applyKey` của app, `appUser`, `family`, ba số đếm; cả hai quan hệ `onDelete=Cascade`). Model không bảng ở `models/fridge_change/`: `FridgeChangeKind` (`add`, `deduct`, `update`, `delete`), `FridgeChangeProposal`/`Line` (bản xem trước trong `AssistantReply.fridgeProposal`), `FridgeChangeInput`, `FridgeChangeResult`, `FridgeChangeException`. Dòng thêm, trừ, sửa và xóa (spec 0004 & nâng cấp toàn quyền).
- **`FridgeChangeLineIndexes`**: không code nào dùng; chỉ có để Serverpod 4.0.2 sinh phần giải mã `List<int>` cho `FridgeChangeException`. Bộ sinh của bản này bỏ qua kiểu chỉ xuất hiện trong model `exception:`, nên khi thêm trường kiểu `List`, `Map`, `Set` vào một exception thì nên kiểm tra nó giải mã được (xem `test/unit/fridge_change_exception_test.dart`). Xóa được khi lên 4.1.

---

## 3. Tầng Dịch vụ (Services Layer)

Nằm trong `intelli_homemaker_server/lib/src/services/`:

### 3.1. Nghiệp vụ Người dùng & Gia đình
- **`AppUserService`** (`app_user_service.dart`):
  - `getOrCreateByAuthUserId(session, authUserId)`: Lazy insert `AppUser` khi user đăng nhập lần đầu.
  - `getOrCreateByEmail(session, email)`: Tìm/tạo user theo email đăng ký.
  - `listAll(...)`: Danh sách user kèm `AuthUser`.
  - `setAdminRole(...)`: Cấp/gỡ quyền `Scope.admin`.
  - `setBlocked(...)`: Khóa/mở khóa tài khoản.
  - `deleteUser(...)`: Xóa tài khoản hệ thống.
- **`FamilyGroupService`** (`family_group_service.dart`):
  - `create(session, creatorAppUserId, name)`: Tạo nhóm và thêm người tạo làm thành viên đầu tiên trong 1 database transaction.
  - `listForUser(session, appUserId)`: Danh sách các nhóm user tham gia.
  - `isMember(session, groupId, appUserId)`: Kiểm tra tư cách thành viên.
  - `listMembers(session, groupId)`: Danh sách thành viên kèm `AppUser`.
  - `rename(...)`: Đổi tên nhóm (chỉ trưởng nhóm).
  - `addMember(...)`: Thêm thành viên mới.
  - `removeMember(...)`: Xóa thành viên (trưởng nhóm không thể bị xóa).
  - `delete(...)`: Xóa toàn bộ nhóm và thành viên trong transaction.
- **`FamilyTaskService`** (`family_task_service.dart`):
  - `listForFamily(session, familyGroupId, {limit, offset})`: Lấy danh sách task của nhóm, include `assignedTo`, `createBy`, order theo `dueDate`.
  - `getById(session, taskId)`: Chi tiết task kèm `assignedTo`, `createBy`, `familyGroup`.
  - `create(session, task, {creatorAppUserId})`: Tạo task với validation (name, description, items).
  - `update(session, task)`: Cập nhật task (name, description, items, dueDate, assignedToId).
  - `delete(session, taskId)`: Xóa task.
- **`ScheduledNotifyInstanceService`** (`scheduled_notify_instance_service.dart`):
  - Dịch vụ nội bộ quản lý các thông báo được lập lịch ([ScheduledNotifyInstance]).
  - Không expose endpoint ra client (chờ tích hợp cronjob và push notification sau này).
  - `listForTarget(session, targetAppUserId, {limit, offset})`: Danh sách thông báo cho một người dùng.
  - `getById(session, id)`: Chi tiết một thông báo.
  - `create(session, instance)`, `createBatch(session, instances)`: Tạo thông báo đơn lẻ hoặc theo lô (bất biến sau khi tạo).
  - `delete(session, id)`: Xóa thông báo.
- **`MealPlanEntryService`** (`meal_plan_entry_service.dart`):
  - `listForFamily(session, familyGroupId, {limit, offset})`: Lấy danh sách kế hoạch bữa ăn theo nhóm gia đình.
  - `getById(session, id)`: Chi tiết kế hoạch bữa ăn kèm nhóm gia đình.
  - `create(session, entry)`: Tạo kế hoạch bữa ăn; kiểm tra món ăn có ID phải tồn tại trong DB, món tự do (không có ID) được lưu tuần tự trực tiếp.
  - `update(session, entry)`: Cập nhật món ăn, mô tả, thời gian bữa ăn.
  - `delete(session, id)`: Xóa kế hoạch bữa ăn.
- **`FridgeItemService`** (`fridge_item_service.dart`):
  - `listForFamily(session, familyGroupId, {limit, offset})`: Danh sách thực phẩm trong tủ lạnh của nhóm kèm `FoodItem` và `MeasuringUnit`.
  - `getById(session, id)`: Chi tiết thực phẩm trong tủ lạnh kèm quan hệ.
  - `create(session, item)`: Thêm thực phẩm vào tủ lạnh; kiểm tra số lượng > 0, thực phẩm và đơn vị đo lường phải tồn tại.
  - `update(session, item)`: Cập nhật thực phẩm, số lượng, đơn vị, hạn sử dụng.
  - `delete(session, id)`: Xóa thực phẩm khỏi tủ lạnh.

### 3.2. Nghiệp vụ Nấu ăn & Master Data Hệ thống
- **`MealRecipeService`** (`meal_recipe_service.dart`):
  - `getById(session, id)`: Lấy chi tiết công thức kèm creator và familyGroup.
  - `list(session, {limit, offset})`: Danh sách công thức mới nhất trước.
  - `listMine(session, creatorAppUserId, {limit, offset})`: Danh sách công thức do chính user tạo.
  - `listFamily(session, familyGroupId, {limit, offset})`: Danh sách công thức thuộc nhóm gia đình.
  - `listPublic(session, {search, limit, offset})`: Danh sách công thức công khai (`isPublic = true`), hỗ trợ tìm kiếm không dấu qua `StringHelper`.
  - `listSaved(session, appUserId, {limit, offset})`: Danh sách công thức user đã bookmark lưu lại.
  - `saveBookmark(session, appUserId, mealRecipeId)` / `removeBookmark(...)`: Thêm / hủy lưu bookmark công thức.
  - `create(session, recipe, {creatorAppUserId})`: Tạo công thức mới (validate name, ingredients, steps; gán creatorId).
  - `update(session, recipe, {callerAppUserId})`: Sửa công thức (chỉ creator mới có quyền sửa).
  - `delete(session, id, {callerAppUserId})`: Xóa công thức (chỉ creator mới có quyền xóa).
  - `listForSuggestion(session, {appUserId, familyGroupId})`: Công thức cho trợ lý gợi ý, không qua `PaginationHelper`. Trả nhóm `home` (của tôi, gia đình đang chọn, đã lưu còn quyền xem; tối đa 500) và `public` (tối đa 500 công khai mới nhất). Người gọi phải đã được kiểm tra là thành viên.
- **`FoodItemService`** (`system/food_item_service.dart`):
  - Tìm kiếm và quản trị danh mục thực phẩm gốc.
  - Tích hợp `StringHelper` để tìm kiếm không phân biệt hoa thường và không phân biệt dấu tiếng Việt (ví dụ "ca" khớp "Cá hồi").
- **`CategoryService`** (`system/category_service.dart`):
  - Quản trị danh mục phân loại thực phẩm.
  - `assignFood(...)`, `unassignFood(...)`, `listFoodItems(...)`.
- **`MeasuringUnitService`** (`system/measuring_unit.dart`):
  - Quản trị đơn vị đo lường và hệ số quy đổi.

### 3.3. Ảnh (Image Storage)
- **`ImageService`** (`image_service.dart`):
  - Lưu ảnh trong `DatabaseCloudStorage` có id **`datacloud`** (đăng ký ở `lib/server.dart`, bảng `serverpod_cloud_storage`, không cần migration).
  - Path: `<Type>/<id>/<version>` — `FoodItem/<uuid>/<v>`, `Category/<uuid>/<v>`, `User/Avatar/<appUserId>/<v>`, `MealRecipe/<uuid>/<v>` (xem `ImagePaths`).
  - `saveNewVersion(prefix, data)`: validate (≤ 2MB, PNG/JPEG/GIF/WebP), ghi version `max + 1` với `preventOverwrite` và thử lại nếu phiên bản đã tồn tại, rồi xóa các version cũ để giữ 5 version mới nhất (`maxVersions`).
  - `latestPath(prefix)`: tìm path trùng prefix và lấy version lớn nhất.
  - `deleteAll(prefix)`: xóa mọi version của prefix; trả về số ảnh đã xóa.
  - Liệt kê path bằng SQL (`unsafeQuery`) để không tải nội dung ảnh.
  - `maxRequestSize` trong `config/*.yaml` được nâng lên 4MiB để chứa ảnh 2MB (base64).

### 3.4. Helpers
- **`PaginationHelper`** (`helpers/pagination_helper.dart`): Chuẩn hóa `limit` (1..100, default 20) và `offset` (>= 0).
- **`StringHelper`** (`helpers/string_helper.dart`): Chuẩn hóa chuỗi tiếng Việt, bỏ dấu để phục vụ tìm kiếm.
- **`VietnamDateHelper`** (`helpers/vietnam_date_helper.dart`): `date`, `startOfDay`, `startOfDayOf`, `sameDay` cho hạn dùng theo giờ Việt Nam. Nơi duy nhất phía server giữ độ lệch UTC+7 của hạn dùng.
- **`UserProfileLookupHelper`** (`helpers/user_profile_lookup.dart`): Tra cứu hàng loạt tên hiển thị và email theo `appUserId` (ưu tiên `fullName`, rồi `userName`, rồi phần trước `@` của email).

### 3.5. Thống kê Tủ lạnh
- **`FridgeStatsEndpoint`** (`fridge_stats_endpoint.dart`, `requireLogin => true`): `getMonthlyStats(familyGroupId, year, month)`, chỉ thành viên nhóm được xem.
- **`FridgeStatsService`** (`fridge_stats_service.dart`): Tính biến động từng thực phẩm trong tháng (đầu kỳ, thêm vào, tiêu thụ, cuối kỳ), quy đổi về cùng đơn vị khi các đơn vị có chung đơn vị gốc. Chỉ trả về thực phẩm có giao dịch trong tháng.
- **`FridgeTransaction`** (`table: fridge_transaction`): `family`, `foodItem` (cả hai `onDelete=Cascade`), `measuringUnit`, `quantityChange`, `createdAt`. Được ghi qua `FridgeStockService`: `FridgeItemEndpoint` khi thêm, sửa, xóa và `FridgeChangeService` khi xác nhận thay đổi từ chat.
- **`FridgeFoodMonthlyStat`** / **`FridgeStatEntry`** (Value Object): Kết quả báo cáo, gồm `foodItem`, `unitName`, `openingQuantity`, `totalAdded`, `totalConsumed`, `closingQuantity`, `entries` (`timestamp`, `quantityChange`, `unitName`).
- **Flutter**: `StatsScreen` (`features/stats/presentation/stats_screen.dart`) mở từ `FamilyScreen`, gọi trực tiếp `client.fridgeStats`.

### 3.6. Trợ lý bếp AI
- **`AiConsentService`** (`ai_consent_service.dart`): `isActive`, `give` (upsert), `revoke`. `currentConsentVersion = 4` (tăng khi dữ liệu gửi đi mở rộng sang lịch ăn, công việc và thống kê tháng).
- **`AssistantSettingsService`** (`assistant/assistant_settings_service.dart`): `getForUser`, `updateForUser` quản lý cài đặt `allowUnsavedMealPlan` cho từng người dùng.
- **`AssistantContextLoader`** (`assistant/assistant_context_loader.dart`): `loadDefault` đọc tủ lạnh (tối đa 200 món đầu vào prompt), lịch bữa ăn 7 ngày tới (`M1..Mn`), tối đa 30 công việc mở (`T1..Tn`, đã lọc nhãn `[PERSONAL]`/`[DONE]`), thống kê tiêu thụ tháng hiện tại và cài đặt `allowUnsavedMealPlan`; hỗ trợ giao thức 2 lượt qua `fetchContext` (`fullFridge`, `mealPlanRange`, `allTasks`, `monthlyStats`, tối đa 2 yêu cầu/lượt) mà không bao giờ gửi tên người, email, tên gia đình hay UUID thật cho AI.
- **`AssistantConversations`** (`assistant/assistant_conversations.dart`): module công khai của trợ lý, thay `AssistantService.answer` (nay là helper nội bộ). `ask` đọc 6 tin gần nhất từ CSDL (client không gửi lịch sử), gọi AI, rồi ghi câu hỏi và câu trả lời trong một transaction chỉ khi AI trả lời thành công; trong transaction đó khóa dòng `ai_consent` bằng `SELECT … FOR UPDATE` (`AiConsentService.isActive(lockForUpdate: true)`; `revokeConsent` cập nhật dòng này trước khi xóa lịch sử nên hai bên tuần tự) rồi kiểm tra lại sự đồng ý, nếu người dùng đã rút trong lúc chờ AI thì không ghi gì và trả câu trả lời không kèm `conversationId`. Cuộc của người khác hoặc gia đình khác là `conversationNotFound`. `list` (mới nhất trước, `PaginationHelper`), `get`, `delete` (`NotFoundException` với người khác), `deleteAllFor`, `deleteUnusedSince`.
- **`AssistantConversationCleanupFutureCall`** (`lib/src/future_calls/`): mỗi ngày xóa cuộc có `updatedAt` cũ hơn 30 ngày. `lib/server.dart` hủy lịch cũ theo identifier cố định rồi gọi `futureCalls.callRecurring(...).every(1 ngày, start: now)` sau `pod.start()`: chạy ngay khi khởi động rồi mỗi ngày (không có `start` thì lần đầu là sau 24 giờ, khởi động lại thường xuyên sẽ đẩy lùi mãi).
- **`AssistantService`** (`assistant/assistant_service.dart`): Dựng lời nhắc (kiểm tra câu hỏi nằm ở `AssistantConversations.validateQuestion`) từ ngữ cảnh do `AssistantContextLoader` nạp (hỗ trợ tối đa 1 vòng `fetchContext` không tính thêm lượt quota). Là nơi duy nhất quyết định dữ liệu gửi ra ngoài. `clientFactory` cho phép test thay client. Mọi lượt hỏi đều yêu cầu AI trả JSON theo `responseSchema`; `parseReply` kiểm tra kết quả, `recipeId` và `targetId` chỉ đến từ ứng viên/mã ngắn (`R`, `M`, `T`) của server; từ chối `updateRecipe`/`deleteRecipe` nếu không có nhãn `[có quyền sửa/xóa]`. JSON hỏng hoặc bị cắt thành `aiUnavailable`. `missingItems` và nguyên liệu trong `RecipeDraftProposal` được `_resolveMissing` đối chiếu tên (bỏ dấu) với toàn bộ danh mục `FoodItem` và đơn vị đo; tên không khớp nằm trong `missing` hoặc `unmatchedIngredients`. Giờ tin nhắn tăng nghiêm ngặt trong một cuộc (lớn hơn `updatedAt` trước đó), nên sắp theo `createdAt` luôn đúng thứ tự.
- **`AssistantQuotaService`** (`assistant/assistant_quota_service.dart`): `reserve` giữ chỗ một lượt bằng một câu `INSERT ... ON CONFLICT` trước khi gọi AI, `release` trả lại khi lỗi, `current` đọc số còn lại. Giới hạn từ password `assistantDailyLimit` (mặc định 20, `0` là tạm dừng, đọc một lần mỗi lần chạy). Test thay `limitReader`.
- **`MealSuggestionService`** (`assistant/meal_suggestion_service.dart`): Hàm thuần. Dựng tối đa 15 ứng viên mã `R1..R15`, xếp hạng (ưu tiên đồ còn 0 tới 3 ngày), tính đã có, còn thiếu, dùng sớm theo `foodItemId`. Giữ các helper chung `vietnamDate`, `flattenName`.
- **`FridgeProposalService`** (`assistant/fridge_proposal_service.dart`): Hàm thuần đổi `fridgeChanges` của AI thành bản xem trước, nối món và đơn vị bằng tên khớp chính xác đã bỏ dấu. `ask` không bao giờ sửa tủ. Khi AI trả `cookedRecipeRef`, nguyên liệu công thức thành dòng trừ (món tủ không có vào `missingFromFridge`). Công thức của thẻ món đang hiện được `MealRecipeService.listRecentReadable` lọc quyền (tối đa 5) rồi `MealSuggestionService.appendRecent` nối vào ứng viên.
- **`StatedAmountHelper`** (`helpers/stated_amount_helper.dart`): Hàm thuần đọc số và thời gian trong tin nhắn mới nhất. `FridgeProposalService` bỏ số lượng và hạn do AI ghi khi người dùng không nói tới (AC-20, AC-21 của spec 0004), dòng từ công thức không bị kiểm. Log `assistant.ask` ghi `quantityDropped`, `expiryDropped`.
- **`FridgeChangeService`** (`fridge_change_service.dart`): Ghi các dòng đã xác nhận trong một transaction, chống trùng theo `applyKey`. Dòng trừ khóa `FOR UPDATE` theo `id`, chia theo `FridgeDeduction` (`fridge_deduction.dart`, dùng chung với bản xem trước), dòng tủ về 0 thì xóa. Quy đổi đơn vị nằm ở `helpers/unit_conversion_helper.dart`, thống kê cũng dùng.
- **`FridgeStockService`** (`fridge_stock_service.dart`): Giao dịch thống kê và nhắc hạn dùng chung cho `FridgeItemEndpoint` và `FridgeChangeService`.
- **`AiChatClient`** / **`GeminiChatClient`** / **`OpenAiChatClient`**: Mặc định gọi Gemini Interactions API (`gemini-3.5-flash-lite`, `store: false`, `response_format` JSON khi có `responseSchema`) bằng `package:http` với khóa `geminiApiKey` trong `config/passwords.yaml`. Có thể chuyển sang OpenAI / Codex Responses API (`OpenAiChatClient`, mặc định `gpt-6-luna`, `store: false`, tự chuyển `responseSchema` sang strict `json_schema` qua `normalizeStrictSchema`) bằng `aiProvider: 'codex'` (hoặc `'openai'`) cùng `codexApiKey` / `openaiApiKey` (tùy chọn `codexModel`, `codexBaseUrl`, `codexReasoningEffort`) trong `config/passwords.yaml`. Cả hai client dùng hạn tổng 45 giây, thử lại 1 lần cho 429, 5xx, lỗi mạng.

---

## 4. Tầng Điểm cuối (Endpoints Layer)

Nằm trong `intelli_homemaker_server/lib/src/endpoints/`:

### 4.1. Endpoints cho Người dùng thường (`requireLogin => true`)
- **`FamilyGroupEndpoint`** (`family_group_endpoint.dart`):
  - `create`: Tạo nhóm gia đình mới.
  - `listMine`: Xem các nhóm của bản thân.
  - `getById`, `listMembers`: Xem chi tiết nhóm và thành viên (chỉ thành viên nhóm).
  - `rename`: Đổi tên nhóm (chỉ trưởng nhóm).
  - `addMemberByEmail`: Mời thành viên bằng email.
  - `removeMember`: Xóa thành viên (trưởng nhóm hoặc tự rời).
  - `delete`: Xóa nhóm (chỉ trưởng nhóm).
- **`FamilyTaskEndpoint`** (`family_task_endpoint.dart`):
  - `create(task)`: Tạo công việc mới (chỉ thành viên nhóm; người được giao phải là thành viên; tự động tạo thông báo nhắc việc nếu có hạn chót và gắn vào công việc; bỏ qua `scheduledNotifyInstanceId` client gửi).
  - `listByFamily(familyGroupId, ...)`: Xem danh sách task (chỉ thành viên nhóm).
  - `getById(taskId)`: Xem chi tiết task (chỉ thành viên nhóm).
  - `update(task)`: Sửa task (thành viên nhóm; người được giao mới phải là thành viên).
  - `delete(taskId)`: Xóa task (chỉ thành viên nhóm).
- **`MealPlanEntryEndpoint`** (`meal_plan_entry_endpoint.dart`):
  - `create(entry)`: Lập kế hoạch bữa ăn mới (mọi thành viên nhóm).
  - `listByFamily(familyGroupId, ...)`: Xem danh sách kế hoạch bữa ăn theo thứ tự thời gian.
  - `getById(id)`: Xem chi tiết một kế hoạch bữa ăn.
  - `update(entry)`: Chỉnh sửa kế hoạch bữa ăn.
  - `delete(id)`: Xóa kế hoạch bữa ăn.
- **`FridgeItemEndpoint`** (`fridge_item_endpoint.dart`):
  - `applyChanges(familyGroupId, applyKey, lines)`: ghi thay đổi người dùng xác nhận trên thẻ chat; lỗi là `FridgeChangeException`; log `fridge.apply`.
  - `create(item)`: Thêm thực phẩm vào tủ lạnh (mọi thành viên nhóm; nếu có hạn sử dụng, tự động lập lịch thông báo trước 3 ngày cho tất cả thành viên hiện tại trong nhóm).
  - `listByFamily(familyGroupId, ...)`: Xem danh sách thực phẩm trong tủ lạnh.
  - `getById(id)`: Xem chi tiết thực phẩm trong tủ lạnh.
  - `update(item)`: Cập nhật số lượng, đơn vị, hạn dùng (chỉ khi ngày hết hạn theo giờ Việt Nam đổi mới xóa thông báo nhắc cũ và lập lại thông báo trước 3 ngày).
  - `delete(id)`: Xóa thực phẩm khỏi tủ lạnh (tự động dọn sạch các thông báo nhắc hạn đã lập lịch của thực phẩm đó).
  - Nhắc hạn mới dùng UUID v5 theo ID mục tủ lạnh và ID người nhận để xóa đúng thông báo. Thông báo tạo trước thay đổi không có liên kết này và không thể tự nhận diện an toàn.
- **`MealRecipeEndpoint`** (`meal_recipe_endpoint.dart`, `requireLogin => true`):
  - `create(recipe)`: Tạo công thức mới (gán creatorId tự động theo user hiện tại).
  - `getById(id)`: Đọc chi tiết công thức kèm creator và familyGroup.
  - `list`: Danh sách công thức theo thứ tự mới nhất.
  - `listMine`: Lấy danh sách công thức do chính mình tạo.
  - `listFamily(familyGroupId)`: Lấy danh sách công thức thuộc nhóm gia đình.
  - `listPublic(search, limit, offset)`: Lấy danh sách công thức công khai để người dùng khám phá.
  - `listSaved`: Lấy danh sách công thức người dùng đã bookmark lưu lại.
  - `saveBookmark(recipeId)` / `removeBookmark(recipeId)`: Thao tác bookmark công thức.
  - `update(recipe)`: Cập nhật công thức (chỉ creator mới có quyền sửa).
  - `delete(id)`: Xóa công thức (chỉ creator mới có quyền xóa).
- **`UserProfileEndpoint`** (`user_profile_endpoint.dart`):
  - Kế thừa `UserProfileEditBaseEndpoint` của Serverpod Auth Core:
    - `get`: Lấy thông tin hồ sơ người dùng (`UserProfileModel`: email, userName, fullName), tự động khởi tạo hồ sơ nếu chưa có.
    - `changeUserName`: Đổi tên hiển thị / nickname.
    - `changeFullName`: Đổi họ và tên đầy đủ.
    - `removeUserImage`, `setUserImage`: Quản lý ảnh đại diện dạng bytes.
    - `deleteMe`: Tự xóa tài khoản cá nhân (kiểm tra ràng buộc trưởng nhóm).
- **`FoodItemEndpoint`**, **`CategoryEndpoint`**, **`MeasuringUnitEndpoint`** (`endpoints/system/`):
  - Các endpoint tra cứu chỉ đọc cho người dùng thông thường (`search`, `getById`, `list`).
- **`ImageEndpoint`** (`image_endpoint.dart`, `requireLogin => true`, `logSessions => false` để chống lag console khi nhận Base64 nhị phân):
  - `createFoodItemImage` / `deleteFoodItemImage`: Quản lý ảnh thực phẩm (chỉ `Scope.admin`).
  - `getFoodItemImage`: Đọc ByteData ảnh phiên bản mới nhất của thực phẩm theo UUID.
  - `createCategoryImage` / `deleteCategoryImage`: Quản lý ảnh danh mục (chỉ `Scope.admin`).
  - `getCategoryImage`: Đọc ByteData ảnh phiên bản mới nhất của danh mục theo UUID.
  - `createMealRecipeImage` / `deleteMealRecipeImage`: Quản lý ảnh công thức món ăn (`MealRecipe/<uuid>`).
  - `getMealRecipeImage`: Đọc ByteData ảnh công thức theo UUID.
  - `createUserAvatar` / `deleteUserAvatar`: Quản lý avatar của chính người gọi (`User/Avatar/<appUserId>`).
  - `getUserAvatar`: Đọc ByteData avatar của một người dùng theo UUID `appUserId`.
  - `getMyAvatar`: Đọc ByteData avatar của chính người dùng hiện tại đang đăng nhập.
  - Sửa ảnh = client tạo ảnh mới (phiên bản mới, giữ tối đa 5 version mới nhất) hoặc xóa rồi tạo lại.
  - Client & Admin Integration:
    - Mobile `EditProfileScreen`: Tải avatar tự động qua `getMyAvatar`, cho phép chọn từ thiết bị hoặc ảnh mẫu (`app_image_picker.dart`), tải lên hoặc gỡ avatar qua `createUserAvatar` / `deleteUserAvatar`.
    - Admin Web (`AdminStore` & `AdminScreen`): Hiển thị thumbnail, chọn, cập nhật và xóa ảnh thực phẩm và danh mục. Lỗi tải ảnh không được lưu vào cache để lần xem sau có thể thử lại.
    - Mobile `RecipeForm`: Chỉ tải ảnh mới khi người dùng chọn ảnh; thao tác bỏ ảnh được gửi riêng để xóa ảnh đã lưu.

- **`AssistantEndpoint`** (`assistant_endpoint.dart`): `getConsentStatus`, `giveConsent`, `revokeConsent`, `getSettings`, `updateSettings(allowUnsavedMealPlan)`, `getQuota`, `listConversations(familyGroupId)` (cần là thành viên), `getConversation(id)`, `deleteConversation(id)`; `revokeConsent` rút đồng ý và xóa mọi cuộc trò chuyện trong một transaction; `ask(familyGroupId, conversationId?, question, {recentRecipeIds})` (đồng ý bản 4; không nhận lịch sử từ client; giữ chỗ lượt sau kiểm tra thành viên, mọi lỗi sau đó trả lượt, hết lượt ném `quotaExceeded`; log thêm `remaining`, `candidateCount`, `suggestionCount`, `proposalLines`, `quantityDropped`, `expiryDropped`). `logSessions => false` để không lưu câu hỏi. Vì cờ này cũng bỏ mọi `session.log`, dòng log số liệu được ghi qua một session nội bộ (`serverpod.createSession()`).

### 4.2. Endpoints cho Quản trị viên (`requiredScopes => {Scope.admin}`)
Tất cả nằm trong `intelli_homemaker_server/lib/src/endpoints/system/`:
- **`UserAdminEndpoint`**: Quản lý tài khoản, gán/gỡ quyền admin, khóa/mở khóa tài khoản.
- **`FoodItemAdminEndpoint`**: Thêm, sửa, xóa thực phẩm trong danh mục dùng chung. Xóa thành công thì xóa luôn mọi version ảnh `FoodItem/<uuid>`.
- **`CategoryAdminEndpoint`**: Thêm, sửa, xóa danh mục và phân loại thực phẩm. Xóa thành công thì xóa luôn mọi version ảnh `Category/<uuid>`.
- **`MeasuringUnitAdminEndpoint`**: Thêm, sửa, xóa đơn vị đo lường.

---

## 5. Tầng Repository Phía Client (Flutter Repositories)

Nằm trong `intelli_homemaker_flutter/lib/features/`:
- **`ServerpodFamilyRepository`** (`family/data/`): Quản lý nhóm gia đình, danh sách nhóm, thêm/xóa thành viên qua `client.familyGroup`.
- **`ServerpodFoodCatalogRepository`** (`fridge/data/`): Tra cứu thực phẩm gốc, danh mục và đơn vị đo qua `client.foodItem`, `client.category`, `client.measuringUnit`.
- **`ServerpodFridgeRepository`** (`fridge/data/`): Quản lý thực phẩm trong tủ lạnh theo nhóm gia đình đang chọn qua `client.fridgeItem`.
- **`ServerpodTaskRepository`** (`tasks/data/`): Quản lý danh sách mua sắm và công việc gia đình qua `client.familyTask`.
- **`ServerpodMealPlanRepository`** (`meal_plan/data/`): Lên kế hoạch bữa ăn theo ngày/tuần qua `client.mealPlanEntry`.
- **`ServerpodMealRecipeRepository`** (`settings/data/`): Triển khai đầy đủ CRUD, các luồng đa phạm vi (`listMineRecipes`, `listFamilyRecipes`, `listPublicRecipes`, `listSavedRecipes`) và bookmark (`bookmarkRecipe`, `unbookmarkRecipe`) qua `client.mealRecipe`.
- **`ServerpodSettingsRepository`** (`settings/data/`): Quản lý hồ sơ cá nhân và thành viên gia đình qua `client.userProfile` và `client.familyGroup`.
- **`ServerpodAssistantRepository`** (`assistant/data/`): Gọi `client.assistant`, đổi `AssistantException` thành `AssistantFailure`. Số lượt hiện dưới ô nhập (`QuotaStatus`), hết lượt thì khóa ô; màn gọi lại `getQuota` khi app quay lại từ nền. Chat mở cuộc gần nhất của gia đình đang chọn (`AssistantController.open`), có `startNew` và màn `AssistantConversationsScreen` (nút lịch sử trên AppBar, vuốt để xóa, gọi thẳng `AssistantRepository`). `AssistantChatScreen` mở từ nút nổi `AssistantLauncher` (kéo được, hút về mép) đặt trong `MaterialApp.builder` nên hiện trên mọi route. `AppShell` giữ một `ValueNotifier<VoidCallback?>`: chỉ gán hàm mở chat khi đang ở tab Gia đình (`_familyTabIndex`) và chat chưa mở, gán `null` khi ở các tab khác, khi chat đang mở hoặc khi `AppShell` bị hủy (đăng xuất), `null` thì ẩn nút. Nút nhớ mép đang bám (`_dockedLeft`, `_dockedY`) thay vì tọa độ pixel nên xoay màn hình không nhảy mép; Semantics của nút giữ thao tác chạm. `MyApp` dựng repository và `AppShell` qua `SignInScreen.signedInBuilder` khi client đã sẵn sàng (thử lại kết nối sẽ dựng lại với repository thật), và giữ `_activeFamilyId` trong state; `AppShell.dispose` đặt lại về `null`. Thẻ món (`MealSuggestionCard`) có nút "Thêm vào đi chợ" (`ShoppingTaskSheet`), nút "Thêm vào lịch ăn" (`AddToMealPlanSheet`, cho món có công thức), nút "Xem công thức" (`openSuggestedRecipe`) và nút "Lưu công thức" (cho món AI tự nghĩ `recipeId == null`, gửi prompt tạo bản nháp). Các đề xuất hành động (`ActionProposalCard`) gồm 10 loại `AssistantActionKind`: thêm/sửa/xóa lịch ăn (`addToMealPlan` hỗ trợ món tự do `isUnsavedMeal` và `MealType.snack`, `updateMealPlan`, `deleteMealPlan`), tạo việc đi chợ (`ShoppingTaskSheet`), tạo/sửa/xóa công việc gia đình (`FamilyTaskSheet`, xác nhận xóa), tạo/sửa/xóa công thức (`RecipeProposalSheet` cho tạo/sửa kèm chọn phạm vi "Của tôi"/"Gia đình" và "Chia sẻ công khai", xác nhận xóa) — đều kết nối qua `AppShell` tới `MealPlanEntry`, `TasksController` và `RecipesController` với kiểm tra `isFamilyCurrent`. AI không bao giờ tự ghi dữ liệu. `Client` đặt `connectionTimeout` 60 giây. Thẻ cập nhật tủ (`FridgeProposalCard`, các ô sửa ở `FridgeLineEditor`): `searchFoods` (gọi `foodItem.search`) và `applyFridgeChanges` (gọi `fridgeItem.applyChanges`, lỗi thành `FridgeApplyFailure`; hỗ trợ thêm, trừ, sửa, xóa). Trạng thái thẻ chỉ nằm trong `AssistantController` và không được lưu cùng cuộc trò chuyện: chỉ thẻ mới nhất xác nhận được, mở lại cuộc cũ thì không còn thẻ. `AppShell` cấp `onFridgeChanged` (tải lại tủ) và `onOpenFridge` (nút "Xem tủ lạnh"). Cài đặt AI nằm trong `SettingsScreen` nhóm "Trợ lý AI" với công tắc `Cho phép AI thêm món chưa lưu vào lịch ăn` (`getAllowUnsavedMealPlan` / `updateAllowUnsavedMealPlan`).
- **`ServerpodHomeRepository`** (`home/data/`): Tổng hợp số liệu thống kê thời gian thực (đồ sắp hết hạn, công việc mở, món ăn hôm nay) từ các repository cơ sở.
- **`AppImageCache`** (`shared/utils/app_image_cache.dart`): Quản lý bộ nhớ đệm ảnh avatar, thực phẩm và công thức món ăn (`getMealRecipeImage`, `setMealRecipeImage`), hoạt động mượt mà cả khi offline hoặc test môi trường giả lập.

---

### Ngày hạn dùng phía Flutter (spec 0005)
- `shared/utils/vietnam_date.dart`: một "ngày lịch" là `DateTime.utc(y, m, d)`. `FridgeItem.expiryDate` và `FridgeItemDraft.expiryDate` luôn ở dạng này; `ServerpodFridgeRepository` đổi qua lại với thời điểm của server.
- "Hôm nay" lấy từ `FridgeController.today` / `HomeController` (đồng hồ `clock` tiêm vào được). Đếm và cộng ngày qua `daysBetween`, `addCalendarDays`; không dùng `.toLocal()` hay `.difference().inDays` trên hạn dùng.
- Lịch chọn hạn dùng chung `shared/utils/expiry_date_picker.dart`; dòng gợi ý là `shared/widgets/vietnam_date_hint.dart`. Thẻ chat giữ `expiry` là thời điểm UTC và dùng cùng các helper.

## 6. Trải nghiệm Người dùng & Tinh gọn Giao diện (Mobile UI Improvements)

- **Màn hình Home / Cá nhân (`HomeScreen`):**
  - Loại bỏ thẻ lời chào khổng lồ `HomeGreetingCard` gây lặp thông tin; tên người dùng được đưa lên `AppBar` trang nhã kèm avatar.
  - Thống nhất dashboard thành 3 khối nghiệp vụ chuẩn: Công việc cần làm (Tasks), Thực phẩm cần dùng sớm (Fridge), Bữa ăn hôm nay (Meal Plan) với số liệu đếm và hành động chuyển tiếp nhanh.
- **Không gian Gia đình (`FamilyScreen`):**
  - Family Selector được nâng cấp thành thẻ Card nổi bật ở đầu trang (hiển thị tên không gian gia đình hiện tại, mô tả và nút chuyển đổi nhanh).
  - 4 công cụ chính (`Thành viên`, `Tủ lạnh chung`, `Công việc`, `Bữa ăn`) được sắp xếp theo dạng lưới 2×2 hiện đại, bo góc tiêu chuẩn và tương tác mượt mà.
  - `FamilySpaceFormSheet`: Nền trắng chuẩn `AppColors.surface`, cờ chống double-submit khi tạo không gian và đóng sheet an toàn sau khi tạo thành công.
- **Thư viện Công thức & Chia sẻ (`RecipeLibraryScreen` & `ExploreRecipesScreen`):**
  - Cung cấp thanh điều hướng 3 phạm vi: "Của tôi" (`RecipeScope.mine`), "Gia đình" (`RecipeScope.family`), "Đã lưu" (`RecipeScope.saved`).
  - Hỗ trợ chọn và hiển thị ảnh công thức nấu ăn từ camera/thư viện ảnh/ảnh mẫu (`showImagePickerDialog`), upload tự động lên Serverpod và hiển thị với cache thông minh.
  - Màn hình Khám phá công thức cộng đồng (`ExploreRecipesScreen`) cho phép tìm kiếm món ăn công khai và lưu vào danh sách yêu thích bằng 1 chạm.
- **Màn hình Cài đặt (`SettingsScreen`):**
  - Loại bỏ tile nhỏ "Hồ sơ cá nhân" bị trùng lặp với thẻ thông tin Profile Card ở đầu trang.
  - Loại bỏ hoàn toàn nhóm "Chung" (Ngôn ngữ / Giao diện không hoạt động) để giao diện gọn gàng, tập trung vào các chức năng cốt lõi.
  - Bổ sung nhóm **"Trợ lý AI"** với công tắc `Cho phép AI thêm món chưa lưu vào lịch ăn`, đồng bộ trực tiếp với `AssistantEndpoint.getSettings` / `updateSettings`.

---

## 6. Luồng Xác thực & Trải nghiệm Người dùng (Auth & Settings Flows)

- **Luồng Đăng ký & Hoàn thiện Hồ sơ:**
  1. `_step = 0`: Người dùng nhập Email, gọi `client.emailIdp.startRegistration`.
  2. `_step = 1`: Nhập mã OTP 6 số gửi về email, gọi `client.emailIdp.verifyRegistrationCode`.
  3. `_step = 2`: Thiết lập mật khẩu và xác nhận mật khẩu, gọi `client.emailIdp.finishRegistration` và `client.auth.updateSignedInUser`.
  4. `_step = 3` (Bổ sung): Ngay sau khi tạo tài khoản và đăng nhập thành công, người dùng được chuyển tới bước "Thông tin cá nhân" để điền Họ và tên (`fullName`) và Tên hiển thị (`userName`), lưu đồng bộ qua `client.userProfile.changeFullName` và `client.userProfile.changeUserName` (có tùy chọn "Bỏ qua bước này, để sau").
- **Màn hình Cài đặt & Quản lý Hồ sơ (`SettingsScreen` & Sub-pages):**
  - **Trang Hồ sơ cá nhân (`EditProfileScreen`):** Đổi họ và tên (`fullName`), tên hiển thị/biệt danh (`userName`), tùy biến màu đại diện avatar (chuẩn bị cho tải ảnh trong bản sau), lưu qua `client.userProfile`. Có thể mở từ thẻ Profile ở đầu màn Cài đặt hoặc từ màn Cá nhân (`PersonalScreen`).
  - **Trang Đổi mật khẩu (`ChangePasswordScreen`):** Màn hình riêng 2 bước gửi OTP và thiết lập mật khẩu mới qua `client.emailIdp`.
  - **Trang Liên kết tài khoản (`AccountLinkingScreen`):** Hiển thị chi tiết trạng thái email đã liên kết và các cổng OAuth trong tương lai.
  - **Trang Xóa tài khoản (`DeleteAccountScreen`):** Giao diện cảnh báo đỏ nguy hiểm, xác nhận rủi ro, kiểm tra ràng buộc trưởng nhóm qua `client.userProfile.deleteMe()`.
  - **Trang Ngôn ngữ & Giao diện (`LanguageScreen`, `ThemeScreen`):** Cung cấp các trang tùy chỉnh chuyên biệt.
  - **Trang Hỗ trợ & Về ứng dụng (`SupportScreen`, `AboutScreen`):** Trung tâm hỗ trợ hotline/email/FAQ và thông tin phiên bản đồ án v1.0.0.

---

## 7. Quy trình Kiểm thử (Integration Testing)

- **Vị trí test:** `intelli_homemaker_server/test/integration/`.
- **Cơ chế:** Dùng `serverpod_test` với embedded PostgreSQL tự động của Serverpod (không phụ thuộc Docker ngoài).
- **Harness:** `withServerpod('...', (sessionBuilder, endpoints) { ... })`.
- **Hỗ trợ Auth trong test:** `signedInAs(sessionBuilder, scopes: {...})` trong `support/auth_helpers.dart` để giả lập người dùng đăng nhập thực tế.
- **Nguyên tắc kiểm thử:** Luôn bao phủ các ca: Unauthenticated, Forbidden (không có quyền / không phải thành viên), Validation error, Happy path thành công và Not found.
