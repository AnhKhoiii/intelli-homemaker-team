# Kịch bản phát triển và nộp bài Intelli Homemaker

## 1. Nguồn và phạm vi

- Nguồn tham chiếu: https://github.com/AnhKhoiii/intelli-homemaker, nhánh `main`, commit `d4e70545f593579350f7ec61bd742e378585bcc8` (đã fetch ngày 10/12/2026).
- Dự án gồm Flutter, Serverpod, client sinh từ protocol và PostgreSQL. Đây là mã đã có trước khi bắt đầu kịch bản; README của repo môn học cần ghi nguồn, thời điểm lấy và phạm vi tái sử dụng theo yêu cầu môn học.
- Phần dưới là kế hoạch đề xuất cho công việc **sẽ thực sự thực hiện**. Không tạo lại lịch sử giả, không gán công việc có sẵn cho thành viên như thể họ đã viết mới, không ghi nhận review hoặc test chưa xảy ra. Xác nhận với giảng viên việc dùng mã từ môn khác nếu quy định môn yêu cầu.
- Vertical slice: một luồng người dùng có thể kiểm tra xuyên giao diện, xử lý nghiệp vụ và dữ liệu khi cần. Các thay đổi đề xuất là phần cải tiến/kiểm thử mới trên nền hiện có; không khẳng định các chức năng hiện tại còn thiếu cho đến khi khảo sát chi tiết.

## 2. Làm sạch bản sao dự kiến

Chỉ loại các tệp chỉ dẫn/cấu hình cho công cụ lập trình AI sau khi kiểm tra tham chiếu:

- `AGENTS.md`, `CLAUDE.md` tại gốc; các tệp cùng tên dưới `intelli_homemaker_flutter/`, `intelli_homemaker_flutter/lib/features/assistant/`, `intelli_homemaker_server/` và `intelli_homemaker_server/lib/src/services/assistant/` nếu có trong nguồn.
- `serverpod_flutter_agent_workflow.md`, `skills-lock.json`.
- Giữ `.github/workflows/` vì là CI; giữ `ARCHITECTURE.md`, mã trợ lý AI, giao diện assistant, endpoint, services, model, migration và test liên quan vì là chức năng của sản phẩm. Trước khi xóa, rà các liên kết đến tệp bị loại; xử lý liên kết trong tài liệu một cách phù hợp.
- Không xóa trực tiếp repo nguồn. Không đưa mật khẩu, token, khóa API hoặc tệp cấu hình bí mật lên repo mới; rà soát trước khi công bố bất kỳ bản sao nào.

## 3. Phân bổ đề xuất

Mỗi PR là một vertical slice và có **3–5 commit**. Toàn bộ kế hoạch có 19 PR và 84 commit chức năng, chưa tính nhập nền, housekeeping hoặc merge. Sau khi thêm PR dựng base cho A, phương án giữ tỷ lệ chính xác là 21/21/14/14/14 commit.

| Người | PR | Commit | Tỷ lệ commit trong các PR |
|---|---:|---:|---:|
| A — trưởng nhóm | 5 | 21 | 25% |
| B | 5 | 21 | 25% |
| C | 3 | 14 | 16⅔% |
| D | 3 | 14 | 16⅔% |
| E | 3 | 14 | 16⅔% |
| Tổng | 19 | 84 | 100% |

Tỷ lệ này chỉ tính số commit trong các PR chức năng; không tính commit nền, làm sạch, và merge commit. Đây là kế hoạch công việc, không dùng số lượng commit làm bằng chứng duy nhất cho công sức hoặc số dòng code. Mỗi commit phải có thay đổi thật; không chia giả tạo, không gán mã có sẵn thành đóng góp mới.

## 4. Nền chung và phụ thuộc

1. Sau khi được duyệt và xác nhận quyền sử dụng, tạo repo mới; nhập snapshot nguồn thành commit nền duy nhất, ghi rõ xuất xứ. Làm sạch các file công cụ AI trong commit riêng được ghi đúng người thực hiện. Không tính các commit nền/housekeeping vào 20 commit slice.
2. Thiết lập môi trường Flutter, Dart, Serverpod, PostgreSQL và cấu hình test theo repo; không đưa secrets vào Git. Xác nhận ứng dụng và test nền chạy được hoặc ghi rõ trở ngại trước khi bắt đầu. Các tệp sinh tự động (`intelli_homemaker_client/lib/src/protocol`, `intelli_homemaker_server/lib/src/generated`) và migration phải nhất quán với model; không phân công sao chép tùy tiện theo thư mục.
3. Thứ tự đề xuất: nhập nền → B family/profile → A fridge → C tasks → D recipes/meal plan → E assistant; các PR cụ thể có thể sắp xếp theo phụ thuộc thực tế. Mỗi người tạo nhánh từ `main` sau PR tiền nhiệm; nếu làm song song cần chủ động đồng bộ, không giả định không conflict.
4. A tự review nội bộ PR của mình và nên nhờ B hoặc một thành viên khác review; A review PR của B–E, sau đó merge. Một người không thể đóng vai reviewer độc lập cho chính PR của mình.

## 5. Kịch bản 19 PR theo chức năng

Mỗi PR dưới đây có 3–5 commit có ý nghĩa. Có thể dùng các nhóm: test/điều kiện nghiệp vụ, xử lý server/dữ liệu, Flutter/giao diện, kiểm thử luồng, tài liệu hoặc sửa lỗi phát hiện khi review. Chỉ commit phần thực sự thay đổi. Nội dung thực tế tùy phần việc; không tạo commit rỗng hoặc tách giả tạo để đạt chỉ tiêu. Nếu một thay đổi chỉ cần ở một lớp, điều chỉnh các commit cho đúng nội dung; vertical slice được xác nhận bằng luồng chạy từ UI tới dữ liệu, không bắt buộc sửa cả ba lớp khi không cần.

Các chức năng dưới đây **đã có trong nguồn**. Nhóm cần khảo sát và lựa chọn cải tiến thực sự, không trình bày các chức năng có sẵn như code được viết mới. Đường dẫn là điểm bắt đầu khảo sát; bằng chứng test chỉ ghi khi đã chạy.

### A — 5 PR, 21 commit

A có thêm PR dựng base dự án. GitLab cho thấy nền Serverpod/client/repository/endpoint/test đã hình thành qua các mốc như `0c7733e` và mã sinh được đồng bộ ở `473ddc2`; các mốc này chỉ dùng để xác định phạm vi nền tham khảo. PR base trên GitHub phải là công việc dựng/chuẩn hóa mà nhóm thực sự thực hiện trong repo mới, không sao chép lịch sử giả.

**PR A0 — Dựng base dự án (3 commit).** Tạo cấu trúc repo và README nguồn; cấu hình package Flutter/Serverpod, lệnh chạy và kiểm thử; thêm CI tối thiểu/kiểm tra format nếu nhóm thực sự dùng. Không đưa secret và không xóa các mã sinh cần thiết. Commit: `chore(base): establish project structure`; `docs(base): document setup and source`; `ci(base): add reproducible checks`. PR này phải merge trước các PR phụ thuộc.

A phụ trách **quản lý tủ lạnh**. Bốn PR còn lại dùng 5/5/4/4 = 18 commit.
 Bốn PR dùng lần lượt 5/5/4/4 = 18 commit, mỗi PR vẫn trong giới hạn 3–5 commit.

**PR A1 — Thêm thực phẩm (5 commit).** Luồng: chọn gia đình → chọn thực phẩm → nhập số lượng, hạn dùng → lưu → xem trong tủ. Phạm vi `features/fridge/`, `fridge_item_endpoint.dart`, `test/features/fridge/`.

**PR A2 — Cập nhật và xóa thực phẩm (5 commit).** Luồng: mở thực phẩm → sửa số lượng hoặc xóa → tải lại. Bao phủ validation, repository/server, UI feedback và persistence test.

**PR A3 — Theo dõi hạn dùng và nhắc việc (4 commit).** Luồng: xem thực phẩm sắp hết hạn → mở chi tiết → xử lý. Kiểm tra quy ước ngày Việt Nam và màn reminders.

**PR A4 — Catalog, đơn vị và thống kê tủ (4 commit).** Luồng: chọn catalog/đơn vị phù hợp → xem thống kê tủ lạnh nếu chức năng được bật → kiểm tra dữ liệu sau tải lại. Chỉ đưa phần thật sự có trong nguồn hoặc được nhóm bổ sung.

Mỗi PR của A có 3–5 commit; tổng mục tiêu A là 5+5+4+4 = 18. B hoặc một thành viên khác review PR của A; A review và merge PR của các thành viên khác.

### B — 5 PR, 21 commit

B phụ trách nền gia đình, thành viên và hồ sơ; dùng 5/5/4/4 = 18 commit.

**PR B1 — Tạo/chọn không gian gia đình (5 commit).** Luồng đăng nhập → tạo/chọn gia đình → tải lại thấy lựa chọn.

**PR B2 — Quản lý thành viên (5 commit).** Luồng mở danh sách → thao tác thành viên được hỗ trợ → kiểm tra quyền và dữ liệu sau tải lại.

**PR B3 — Hồ sơ cá nhân (4 commit).** Luồng mở hồ sơ → sửa tên → lưu → mở lại.

**PR B4 — Dashboard và điều hướng gia đình (4 commit).** Cải thiện một luồng dashboard/điều hướng đã xác định sau khảo sát, kèm test và tài liệu.

**PR B5 — Kiểm thử tích hợp family/profile (3 commit).** Bổ sung test hồi quy cho luồng family/profile, sửa lỗi phát hiện và cập nhật hướng dẫn chạy.

### C — 3 PR, 14 commit

**PR C1 — Tạo và giao công việc.** Luồng: tạo công việc → chọn người thực hiện/hạn → lưu và xem lại. Phạm vi `features/tasks/`, `family_task_endpoint.dart`, `test/features/tasks/`, `family_task_endpoint_test.dart`. Commit: `test(tasks): cover task creation`; `feat(tasks): improve assignment validation`; `feat(tasks): improve form feedback`; `test(tasks): verify assigned task`.



**PR C3 — Lọc và nhắc hạn công việc (5 commit).** Luồng lọc công việc theo trạng thái/hạn và kiểm tra nhắc việc nếu chức năng được hỗ trợ; gồm test, xử lý, UI và persistence.
**PR C2 — Hoàn thành và quản lý công việc (4 commit).** Luồng: xem danh sách → đánh dấu hoàn thành hoặc xóa → tải lại. Commit: `test(tasks): cover status changes`; `feat(tasks): improve status handling`; `feat(tasks): clarify completion feedback`; `test(tasks): verify persisted status`.

### D — 3 PR, 14 commit

**PR D1 — Công thức.** Luồng: tạo hoặc chỉnh sửa công thức → lưu → mở lại chi tiết. Phạm vi `features/settings/` cho recipe, `meal_recipe_endpoint.dart`, test recipe Flutter và server. Commit: `test(recipes): cover recipe editing`; `feat(recipes): improve input validation`; `feat(recipes): improve save feedback`; `test(recipes): verify recipe persistence`.



**PR D3 — Thư viện và chia sẻ công thức (5 commit).** Luồng tìm/chọn công thức, phạm vi hiển thị và lưu nếu chức năng hiện có; phải có test phù hợp.
**PR D2 — Lập kế hoạch bữa ăn.** Luồng: chọn công thức → thêm vào một ngày/bữa → xem lại hoặc xóa. Phạm vi `features/meal_plan/`, `meal_plan_entry_endpoint.dart`, `test/features/meal_plan/`. Commit: `test(meals): cover adding planned meal`; `feat(meals): improve plan validation`; `feat(meals): improve calendar feedback`; `test(meals): verify plan persistence`.

### E — 3 PR, 14 commit

**PR E1 — Trò chuyện với trợ lý AI (3 commit).** Luồng: đồng ý sử dụng → gửi câu hỏi → nhận và hiển thị phản hồi. Phạm vi `features/assistant/`, `assistant_endpoint.dart`, `services/assistant/`, các test assistant. Commit: `test(assistant): cover consent states`; `feat(assistant): improve request state handling`; `test(assistant): verify conversation flow`.



**PR E3 — Hạn mức, cài đặt và ổn định lỗi trợ lý (5 commit).** Kiểm tra trạng thái quota/cài đặt đồng ý và phản hồi UI.
**PR E2 — Xác nhận hành động do trợ lý đề xuất (3 commit).** Luồng: nhận đề xuất được hỗ trợ → kiểm tra → xác nhận → kiểm tra kết quả ở chức năng liên quan. Commit: `test(assistant): cover proposal actions`; `feat(assistant): improve proposal validation`; `test(assistant): verify confirmed action`. Test mock không chứng minh tích hợp với nhà cung cấp AI thật; không lưu khóa API vào repo.

### Kiểm thử và phụ thuộc chung

Chạy các test Flutter theo phần chức năng tương ứng và test server/endpoint có liên quan sau khi cấu hình môi trường. Thực hiện từng luồng trên ứng dụng và ghi kết quả, phiên bản, môi trường thực tế trong PR. Family nên được xác nhận trước fridge/tasks, recipe trước meal plan và các chức năng đích trước khi kiểm thử hành động của assistant. Danh sách commit là đề xuất và phải thay đổi theo kết quả khảo sát cùng công việc thực sự được làm.

## 6. Trình tự merge đan xen đề xuất

Trình tự dưới đây là một lịch phụ thuộc hợp lý, không bắt buộc hoàn thành toàn bộ một người trước người khác. PR chỉ merge khi CI, review và test của chính PR đó đã đạt; nếu phát sinh lỗi thì giữ PR ở trạng thái sửa, không ép theo lịch.

`A0 base` → `B1 family space` → `A1 fridge add` → `C1 task create` → `B2 members` → `D1 recipes` → `A2 fridge update/delete` → `E1 assistant chat` → `C2 task completion` → `B3 profile` → `A3 expiry/reminders` → `D2 meal plan` → `E2 assistant actions` → `B4 dashboard/navigation` → `C3 task filters/reminders` → `A4 catalog/units/stats` → `D3 recipe sharing` → `E3 quota/settings/stability` → `B5 family/profile integration`.

A review/merge PR của B–E; PR của A cần B hoặc C/D/E review trước khi A merge. Danh sách trên là thứ tự thời gian đề xuất, không phải thứ tự sở hữu.

## 7. Happy path cho từng PR

1. Thành viên nhận issue, tạo nhánh `feat/<ten-slice>` từ `main` đã cập nhật, thực hiện và commit 3–5 thay đổi độc lập có nội dung thật.
2. Chạy kiểm thử phù hợp và CI nếu đã cấu hình; ghi lệnh, kết quả thực tế, điều kiện chưa kiểm được. Không đánh dấu pass khi chưa chạy.
3. Mở PR: mục tiêu, luồng trước/sau, các thay đổi, lệnh và kết quả test, ảnh/video nếu hữu ích, giới hạn còn lại. Liên kết issue.
4. Reviewer đọc diff, kiểm tra phạm vi, quyền truy cập và kết quả test. Happy path giả định không yêu cầu sửa; reviewer chỉ approve sau khi thực sự review. A merge, giữ commit riêng nếu muốn nhìn thấy từng commit; tránh squash nếu yêu cầu xem 3–5 commit.
5. Xác nhận PR merged và CI trên `main`; ghi nhận tác giả, người review và bằng chứng công việc. Không làm giả ngày, người viết, reviewer hay kết quả.

## 7. Những điều cần nhóm quyết định trước khi dựng repo

- Xác nhận thầy cho phép dùng nền từ môn khác và cách ghi nguồn; xác nhận nhóm có quyền sử dụng mã và nội dung liên quan.
- Điền danh tính GitHub A–E, thống nhất người review PR của A và chọn repo public/private theo yêu cầu nộp bài; nếu private phải cấp quyền để thầy xem.
- Chốt các thay đổi thật sau khi từng người chạy và đánh giá nền. Danh sách trên là kế hoạch, không phải khẳng định code hiện thiếu hoặc test đã chạy.
- Chốt 19 PR, 84 commit dự kiến như bảng, hoặc điều chỉnh khi phạm vi công việc thực tế thay đổi. Tỷ lệ chỉ đạt chính xác nếu số commit thực tế là 21/21/14/14/14 trong phạm vi tính đã thống nhất.