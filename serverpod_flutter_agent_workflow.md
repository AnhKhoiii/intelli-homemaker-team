# Workflow: Implement một Service + Endpoint và tích hợp Flutter

> **Stack:** Serverpod + Dart + PostgreSQL + Flutter  
> **Phạm vi:** Một phiên làm việc chỉ xử lý **một service và một endpoint**.  
> **Nguyên tắc:** Không thay đổi mô hình dữ liệu hoặc schema database trong workflow này.

---

## 1. Mục tiêu và đầu ra

Mỗi phiên làm việc cần hoàn thành một luồng chức năng độc lập:

1. Tạo hoặc cập nhật đúng **một service** trong `intelli_homemaker_server/lib/src/services/`.
2. Tạo đúng **một endpoint** trong `intelli_homemaker_server/lib/src/endpoints/`.
3. Chạy `serverpod generate` để đồng bộ code được sinh tự động cho backend và Flutter client.
4. Khởi chạy backend, kiểm thử endpoint.
5. Commit phần backend đã được kiểm thử.
6. Tích hợp endpoint vào Flutter UI/client, kiểm thử compile và hành vi.
7. Commit phần tích hợp Flutter đã được kiểm thử.
8. Kiểm tra lịch sử commit và working tree sạch trước khi push.

**Không nằm trong phạm vi:** thêm/sửa/xóa table, column, relation, index, migration, protocol model hoặc bất kỳ thay đổi schema nào. Nếu phát hiện cần thay đổi dữ liệu/schema, dừng workflow và đề xuất một task riêng.

## 2. Quy ước kiến trúc

### 2.1. Service

Vị trí:

```text
intelli_homemaker_server/
└── lib/
    └── src/
        └── services/
```

Service chịu trách nhiệm về logic nghiệp vụ và thao tác với **một tài nguyên hoặc một nhóm thao tác có tính độc lập**:

- Truy vấn/lấy dữ liệu từ PostgreSQL thông qua database API của Serverpod.
- Tạo, cập nhật, xóa hoặc xử lý một tài nguyên độc lập.
- Áp dụng quy tắc nghiệp vụ thuộc phạm vi tài nguyên đó.
- Trả về kết quả hoặc lỗi có ý nghĩa rõ ràng cho tầng gọi.

Service **không** chịu trách nhiệm:

- Đọc trực tiếp request payload hoặc xử lý HTTP/RPC request.
- Xác thực session, quyền truy cập của người gọi.
- Điều phối toàn bộ quy trình gồm nhiều tài nguyên/dịch vụ.
- Tự ý thực hiện retry không có giới hạn hoặc retry thao tác không an toàn.

Service nên nhận các tham số đã được endpoint kiểm tra, nhưng vẫn phải bảo vệ các invariant nghiệp vụ quan trọng để tránh dữ liệu sai khi được gọi từ nơi khác.

### 2.2. Endpoint

Vị trí:

```text
intelli_homemaker_server/
└── lib/
    └── src/
        └── endpoints/
```

Endpoint là lớp tiếp nhận và điều phối request:

- Xác thực session/người dùng.
- Kiểm tra quyền truy cập (authorization), không chỉ kiểm tra người dùng đã đăng nhập.
- Kiểm tra và chuẩn hóa input.
- Gọi service tương ứng.
- Chuyển kết quả/lỗi thành response phù hợp với contract của endpoint.
- Điều phối các bước khi request tác động đến nhiều tài nguyên.
- Xác định timeout, retry, fallback và cách xử lý lỗi ở cấp quy trình.

**Quy tắc điều phối nhiều tài nguyên:** nếu một request cần thao tác trên nhiều tài nguyên, endpoint chịu trách nhiệm xác định thứ tự, điều kiện tiếp tục/dừng, fallback và retry của từng bước; các service vẫn chỉ thực hiện thao tác thuộc phạm vi tài nguyên độc lập của chúng.

Nếu quy trình nhiều bước trở nên lớn hoặc được tái sử dụng ở nhiều endpoint, hãy đề xuất tách một application/orchestration service trong task riêng thay vì để endpoint phình to.

### 2.3. Retry, fallback và tính nhất quán

- Chỉ retry lỗi tạm thời có thể phục hồi, ví dụ một số lỗi kết nối hoặc timeout được xác định rõ.
- Không retry mặc định với lỗi validation, authentication, authorization hoặc lỗi nghiệp vụ.
- Không retry thao tác ghi không idempotent nếu chưa có cơ chế chống thực hiện trùng.
- Giới hạn số lần retry; có backoff và timeout tổng thể.
- Với quy trình nhiều bước, xác định rõ nếu bước sau thất bại thì giữ, hoàn tác hay bù trừ các bước trước.
- Nếu nhiều thao tác DB phải thành công/thất bại cùng nhau, cần xác định transaction boundary. Không giả định rằng gọi nhiều service đồng nghĩa với atomic transaction.
- Không tự động retry toàn bộ quy trình nhiều bước nếu có nguy cơ lặp lại side effect.

Nếu chưa xác định được chính sách an toàn, **không tự suy đoán**: ghi rõ điểm chưa xác định và hỏi người phụ trách.

---

## 3. Điều kiện bắt đầu (Pre-flight)

Agent phải kiểm tra các điều kiện sau trước khi sửa code.

### 3.1. Xác nhận phạm vi

- [ ] Chỉ có một service và một endpoint trong phiên làm việc.
- [ ] Có mô tả input, output, quy tắc nghiệp vụ và quyền truy cập.
- [ ] Không cần thay đổi schema hoặc data model.
- [ ] Đã xác định endpoint/client API mà Flutter sẽ gọi.
- [ ] Đã xác định cách kiểm thử thành công và các trường hợp lỗi chính.

Nếu yêu cầu chứa nhiều endpoint, chia thành các work item riêng. Mỗi endpoint có commit backend riêng và có thể được tích hợp UI sau khi hoàn tất các backend work item.

### 3.2. Kiểm tra branch và working tree

Thay `<feature-branch>` và `<base-branch>` bằng tên branch thực tế:

```bash
git status --short --branch
git branch --show-current
git fetch origin
git switch <base-branch>
git pull --ff-only origin <base-branch>
git switch -c <feature-branch>
git status --short
```

Điều kiện đạt:

- Branch làm việc mới được tạo từ base branch đã thống nhất.
- Không có thay đổi local chưa commit được mang sang ngoài ý muốn.
- Không phụ thuộc vào một branch feature khác chưa được merge.
- Không có thay đổi đang được “stack” lên một feature branch khác, trừ khi người yêu cầu chỉ định rõ dependency đó.

Nếu branch đã tồn tại, **không reset, rebase hoặc xóa thay đổi** khi chưa được cho phép. Kiểm tra và báo lại trạng thái trước khi tiếp tục.

> Nếu repository đang có thay đổi local từ người dùng, dừng lại và hỏi cách xử lý. Không tự stash, discard hoặc commit các thay đổi đó.

### 3.3. Kiểm tra cấu trúc và phiên bản dự án

```bash
pwd
find . -maxdepth 2 -type f \
  \( -name "pubspec.yaml" -o -name "serverpod.yaml" -o -name "analysis_options.yaml" \)
```

Đọc các file hướng dẫn hiện có (`README`, `AGENTS.md`, quy ước code, cấu hình test) và kiểm tra version Dart/Serverpod trong repository. Dùng version và command mà dự án đang khóa/cấu hình; không tự ý nâng dependency hoặc chạy lệnh upgrade.

---

## 4. Quy trình triển khai Backend

### Bước 1 — Phân tích và thiết kế endpoint/service

Trước khi code, agent phải trình bày ngắn gọn:

1. Tên endpoint và method.
2. Input/output contract.
3. Authentication và authorization cần thiết.
4. Service sẽ được tạo hoặc cập nhật.
5. Truy vấn/thao tác database dự kiến.
6. Các lỗi có thể xảy ra và cách ánh xạ lỗi.
7. Retry/fallback/idempotency nếu có.
8. Các test case cần chạy.
9. Xác nhận không thay đổi data model/schema.

**Gate:** Chỉ bắt đầu sửa code khi thiết kế nằm trong phạm vi một service + một endpoint và không yêu cầu thay đổi schema.

### Bước 2 — Tạo service

Tạo file trong:

```text
intelli_homemaker_server/lib/src/services/
```

Checklist:

- [ ] Tên class/file tuân theo convention hiện có.
- [ ] Logic truy cập DB nằm trong service.
- [ ] Có kiểm tra invariant nghiệp vụ cần thiết.
- [ ] Không phụ thuộc vào request/UI.
- [ ] Không chứa logic xác thực session của endpoint.
- [ ] Không tự ý thay đổi schema/migration.
- [ ] Lỗi được xử lý hoặc truyền lên theo convention hiện tại; không nuốt exception.
- [ ] Có unit test nếu logic có thể kiểm thử độc lập.

### Bước 3 — Tạo endpoint

Tạo file trong:

```text
intelli_homemaker_server/lib/src/endpoints/
```

Checklist:

- [ ] Xác thực session/người dùng.
- [ ] Kiểm tra quyền truy cập đối với tài nguyên.
- [ ] Validate input trước khi gọi service.
- [ ] Gọi service, không lặp lại logic truy vấn/nghiệp vụ thuộc service.
- [ ] Trả kết quả theo contract đã xác định.
- [ ] Xử lý lỗi theo convention của dự án.
- [ ] Nếu có nhiều bước/tài nguyên: mô tả thứ tự, điều kiện dừng, fallback, retry và tính nhất quán.
- [ ] Không để lộ thông tin nhạy cảm trong log hoặc lỗi trả về client.

### Bước 4 — Generate code

Chạy từ thư mục project Serverpod theo cấu trúc repository:

```bash
cd intelli_homemaker_server
serverpod generate
```

Sau khi generate:

```bash
git status --short
```

Kiểm tra:

- [ ] Lệnh generate hoàn tất thành công.
- [ ] Các file generated backend/client được cập nhật đúng.
- [ ] Không có thay đổi generated không liên quan.
- [ ] Không chỉnh sửa thủ công file generated.
- [ ] Không có thay đổi data model/protocol ngoài dự kiến.

Nếu lệnh không tìm thấy:

```bash
serverpod --version
dart --version
```

Kiểm tra CLI đã được cài đặt/được kích hoạt đúng version của dự án. Dùng cách chạy CLI được repository hướng dẫn; không tự nâng version để xử lý lỗi.

Nếu generate tạo ra thay đổi model/schema ngoài dự kiến, dừng lại, kiểm tra nguyên nhân và báo người yêu cầu. Không tiếp tục với một diff không rõ nguồn gốc.

### Bước 5 — Kiểm tra tĩnh và test backend

Chạy từ backend directory:

```bash
cd intelli_homemaker_server
dart format --output=none --set-exit-if-changed lib test
dart analyze
dart test
```

Nếu repository không có thư mục `test`, bỏ phần `dart test` hoặc dùng cấu trúc test thực tế của dự án. Không tự tạo test giả chỉ để command chạy qua.

Bổ sung test phù hợp:

- Unit test cho service: dữ liệu hợp lệ, dữ liệu không tồn tại, điều kiện nghiệp vụ không hợp lệ.
- Endpoint/integration test: chưa đăng nhập, không đủ quyền, input sai, thành công, lỗi DB hoặc lỗi service.
- Test retry/fallback nếu endpoint có triển khai các cơ chế này.
- Test idempotency nếu endpoint có thao tác ghi có thể bị gọi lặp.

### Bước 6 — Khởi chạy backend

Chạy theo yêu cầu của dự án:

```bash
cd intelli_homemaker_server
dart bin/main.dart
```

**Không thêm cờ hoặc tham số nhằm cập nhật database/migration.** Không chạy migration, reset DB, seed dữ liệu hoặc thay đổi schema trong workflow này.

Kiểm tra:

- [ ] Backend khởi động thành công.
- [ ] Kết nối tới PostgreSQL hiện tại thành công.
- [ ] Không có lỗi runtime liên quan endpoint/service mới.
- [ ] Không có migration/schema operation ngoài dự kiến.

Nếu backend không khởi động:

1. Đọc lỗi đầu tiên có ý nghĩa trong log.
2. Kiểm tra cấu hình môi trường và kết nối DB.
3. Kiểm tra lỗi compile/generate.
4. Kiểm tra dependency/version.
5. Không sửa schema hoặc chạy migration để “thử” khắc phục.
6. Nếu nguyên nhân nằm ngoài phạm vi task, ghi nhận và dừng tại đó.

### Bước 7 — Kiểm thử endpoint

Ưu tiên theo thứ tự:

1. Test tự động của Serverpod (`serverpod_test`/test harness hiện có).
2. Gọi endpoint bằng generated Serverpod Dart client hoặc một test client tương thích.
3. Postman/curl nếu endpoint có HTTP interface phù hợp hoặc đã cấu hình đúng giao thức Serverpod.

> Lưu ý: Serverpod endpoint thường là RPC được gọi qua Serverpod client protocol, không mặc định là REST endpoint nhận JSON tùy ý. Không tự giả định có thể gọi bằng `curl -X POST` với JSON body thông thường. Nếu dùng Postman/curl, phải xác định đúng route, serialization, header và cơ chế session/auth của dự án.

Test tối thiểu:

| Trường hợp | Kết quả mong đợi |
|---|---|
| Request hợp lệ, người dùng có quyền | Thành công, dữ liệu đúng |
| Chưa đăng nhập | Bị từ chối theo convention |
| Đăng nhập nhưng không đủ quyền | Bị từ chối |
| Input không hợp lệ | Lỗi validation rõ ràng |
| Tài nguyên không tồn tại | Kết quả/lỗi đúng contract |
| Lỗi tạm thời | Retry có giới hạn nếu được thiết kế |
| Lỗi không retry được | Không retry |
| Gọi lặp thao tác ghi | Không tạo side effect trùng nếu endpoint yêu cầu idempotency |

Ghi lại command/cách gọi, kết quả thực tế và các test đã chạy.

### Bước 8 — Commit backend

Chỉ commit khi:

- [ ] Generate thành công.
- [ ] Format/analyze đạt.
- [ ] Test backend liên quan đạt.
- [ ] Backend khởi động được (nếu môi trường cho phép).
- [ ] Endpoint đã được kiểm thử.
- [ ] Diff chỉ chứa thay đổi backend và generated code liên quan.
- [ ] Không có thay đổi schema/migration.

Kiểm tra diff:

```bash
git status --short
git diff --check
git diff --stat
git diff
```

Commit:

```bash
git add intelli_homemaker_server/
git commit -m "feat(api): add <endpoint-name> endpoint and service"
```

Điều chỉnh message theo convention thực tế của repository.

**Mỗi endpoint phải có commit backend riêng.** Không gộp nhiều endpoint vào cùng một commit backend. Nếu một task cần nhiều endpoint, hoàn tất và commit từng endpoint trước khi chuyển sang giai đoạn tích hợp UI.

---

## 5. Quy trình tích hợp Flutter

### Bước 9 — Xác định cách gọi endpoint từ Flutter

- [ ] Xác định đúng generated client/API method sau khi chạy `serverpod generate`.
- [ ] Không tự viết lại generated client method.
- [ ] Xác định nơi phù hợp để gọi API theo kiến trúc Flutter hiện tại (provider/notifier/repository/controller hoặc convention dự án).
- [ ] Xác định trạng thái loading, success, empty và error.
- [ ] Xác định cách hiển thị lỗi có thể hiểu được với người dùng.
- [ ] Không đưa business logic hoặc DB logic lên Flutter.
- [ ] Không giả định mọi lỗi đều có thể retry từ UI.

Nếu project chưa có convention quản lý state/API, đề xuất phương án trước khi tạo thêm abstraction mới.

### Bước 10 — Tích hợp UI/client

Triển khai phần Flutter cần thiết:

- Gọi endpoint thông qua Serverpod client.
- Chuyển dữ liệu response sang state/UI.
- Hiển thị loading, empty, success và error state.
- Chặn thao tác lặp không phù hợp trong lúc request đang chạy.
- Xử lý session hết hạn hoặc không đủ quyền theo convention hiện tại.
- Không log token, session key hoặc dữ liệu nhạy cảm.
- Không thay đổi database model/schema để phục vụ UI trong task này.

### Bước 11 — Generate và kiểm tra Flutter

Sau khi backend contract thay đổi, đảm bảo đã chạy `serverpod generate`. Sau đó chạy các lệnh từ Flutter project directory:

```bash
cd intelli_homemaker_flutter
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Thay `intelli_homemaker_flutter` bằng đúng tên thư mục Flutter trong repository. Nếu dự án không có test directory hoặc chưa có test, chạy các lệnh phù hợp với cấu trúc hiện tại và ghi rõ phần chưa được kiểm thử.

Kiểm thử hành vi thực tế:

- [ ] Luồng thành công.
- [ ] Loading state.
- [ ] Empty state (nếu có).
- [ ] Lỗi validation/server/network.
- [ ] Session hết hạn hoặc không đủ quyền (nếu liên quan).
- [ ] Không tạo request lặp ngoài ý muốn.
- [ ] Dữ liệu hiển thị đúng sau khi response về.
- [ ] Điều hướng/UI không bị ảnh hưởng ở các luồng liên quan.

### Bước 12 — Commit tích hợp Flutter

Kiểm tra:

```bash
git status --short
git diff --check
git diff --stat
git diff
```

Đảm bảo commit chỉ chứa thay đổi Flutter cần thiết cho endpoint hiện tại.

```bash
git add intelli_homemaker_flutter/
git commit -m "feat(ui): integrate <endpoint-name> endpoint"
```

Nếu generated client code nằm ngoài thư mục Flutter, chỉ stage đúng file generated liên quan và ghi rõ trong commit.

---

## 6. Hoàn tất, kiểm tra commit và push

### Bước 13 — Kiểm tra toàn bộ branch

```bash
git status --short --branch
git log --oneline --decorate -n 10
git diff <base-branch>...HEAD --check
git diff --stat <base-branch>...HEAD
```

Kiểm tra:

- [ ] Working tree sạch (`git status` không có thay đổi chưa commit).
- [ ] Mỗi endpoint có commit backend riêng.
- [ ] Commit Flutter được tạo sau khi backend contract đã ổn định.
- [ ] Không có file secret, `.env`, token, session key, log hoặc dữ liệu local.
- [ ] Không có file generated không liên quan.
- [ ] Không có migration/schema/data model change.
- [ ] Không có commit chứa thay đổi ngoài task.
- [ ] Lịch sử commit dễ đọc và đúng thứ tự.

Nếu working tree không sạch, xác định nguồn gốc từng file. Không tự xóa hoặc discard thay đổi.

### Bước 14 — Push

Chỉ push khi các kiểm tra ở bước 13 đạt và người thực hiện có quyền push:

```bash
git push -u origin <feature-branch>
```

Nếu push bị từ chối do branch remote đã thay đổi:

1. Không force push.
2. Kiểm tra trạng thái local/remote và quy tắc branch protection.
3. Xác định thay đổi remote có liên quan hay không.
4. Chọn merge/rebase theo quy ước nhóm và chỉ thực hiện khi được phép.
5. Chạy lại các kiểm tra cần thiết sau khi đồng bộ.

---

## 7. Happy path — Checklist rút gọn

```text
[ ] Requirement chỉ gồm 1 service + 1 endpoint
[ ] Không thay đổi data model/schema/migration
[ ] Fresh branch từ base branch đã thống nhất
[ ] Working tree sạch trước khi làm
[ ] Phân tích contract, auth, lỗi và test case
[ ] Tạo service
[ ] Tạo endpoint
[ ] serverpod generate
[ ] dart format + dart analyze + backend tests
[ ] dart bin/main.dart (không chạy migration/update DB)
[ ] Kiểm thử endpoint
[ ] Commit backend riêng cho endpoint
[ ] Tích hợp generated client vào Flutter
[ ] Flutter format + analyze + test
[ ] Kiểm thử hành vi thực tế
[ ] Commit tích hợp Flutter
[ ] Kiểm tra diff, secret, migration và commit history
[ ] Working tree sạch
[ ] Push feature branch
```

## 8. Fallback / Stop conditions

| Tình huống | Hành động |
|---|---|
| Requirement cần nhiều hơn một endpoint | Chia thành work item riêng; mỗi endpoint có backend commit riêng |
| Cần thay đổi data model/schema/migration | Dừng; tạo task migration riêng và xin xác nhận |
| Branch có thay đổi local chưa commit | Dừng; báo trạng thái, không tự stash/discard |
| Base branch có thay đổi mới | Chỉ đồng bộ theo quy trình nhóm; không tự rebase/merge ngoài phạm vi |
| `serverpod generate` lỗi | Kiểm tra version, cấu hình, protocol và log; không sửa generated file thủ công |
| Generate làm xuất hiện thay đổi model/schema | Dừng và điều tra nguyên nhân |
| Analyze/test lỗi | Phân loại lỗi do task hay lỗi tồn tại trước đó; không bỏ qua lỗi mới |
| Backend không kết nối PostgreSQL | Kiểm tra env/network/credentials; không chạy migration/reset DB |
| Endpoint test không chạy được bằng curl | Dùng Serverpod test harness/generated client; không giả định endpoint là REST |
| Request nhiều bước bị lỗi giữa chừng | Áp dụng transaction/compensation policy đã thiết kế; không retry toàn bộ một cách mù quáng |
| Flutter compile lỗi | Kiểm tra generated client, import, contract và dependency; không sửa generated code thủ công |
| UI test hành vi lỗi | Kiểm tra request/state/error handling; không che lỗi bằng fallback giả |
| Có file không rõ nguồn gốc trong diff | Dừng, xác định chủ sở hữu và mục đích trước khi stage |
| Push bị reject | Không force push; kiểm tra remote và làm theo quy ước nhóm |

---

## 9. Báo cáo kết quả bắt buộc của agent

Khi kết thúc, agent phải báo cáo theo mẫu:

```text
## Summary
- Endpoint:
- Service:
- Branch:
- Scope: 1 service + 1 endpoint
- Data model/schema changed: No

## Backend
- Files created/updated:
- Generated files:
- Tests/commands executed:
- Endpoint test result:
- Backend commit:

## Flutter
- Files created/updated:
- Generated client used:
- Tests/commands executed:
- Manual behavior test:
- Flutter commit:

## Git
- Working tree clean: Yes/No
- Unrelated changes: Yes/No
- Secrets checked: Yes/No
- Push status:

## Known issues / Follow-ups
- ...
```

Không được ghi “passed”, “tested” hoặc “success” nếu agent chưa thực sự chạy lệnh/kiểm thử tương ứng. Phân biệt rõ **đã chạy**, **bị chặn do môi trường**, và **chưa chạy**.
