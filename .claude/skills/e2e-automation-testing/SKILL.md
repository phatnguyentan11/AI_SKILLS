---
name: e2e-automation-testing
description: End-to-end and automation testing skill for building, reviewing, and fixing test scripts using Playwright (TypeScript), Selenium (Java), Appium (Mobile), and REST API testing. Covers Page Object Model, locator strategy, smart waits, test data generation, flaky test analysis, CI/CD integration, and reporting. Inspired by Antigravity Testing Kit by Anh Tester. Use when writing automation scripts, generating test cases from requirements, converting manual test cases to automation, reviewing test code, fixing flaky tests, or integrating with Jira/Xray/Google Sheets.
---

# E2E & Automation Testing

Hỗ trợ toàn diện quy trình kiểm thử tự động — từ phân tích yêu cầu, thiết kế test cases, viết script, review code, CI/CD đến báo cáo kết quả.

## Bước 1: Xác Định Stack

Trước khi viết code:

1. Kiểm tra `package.json`, `pom.xml`, `playwright.config.ts`, `testng.xml`
2. Xác định: framework, ngôn ngữ, test runner, reporter, CI/CD
3. Đọc các file test hiện có trước khi tạo mới
4. Tái sử dụng conventions hiện có — không tự ý đổi cấu trúc

**Frameworks hỗ trợ:** Playwright (TS), Selenium (Java), Appium (Mobile), REST Assured / Axios (API), Cucumber BDD

## Quy Tắc Bắt Buộc

- **POM:** Tách Page Object khỏi Test Script — Page Object chỉ chứa locators + actions
- **Locators:** Ưu tiên `data-testid` → ARIA role → text → CSS → XPath (cuối cùng)
- **Waits:** KHÔNG dùng hardcoded `sleep` / `waitForTimeout` — dùng smart waits (xem bảng bên dưới)
- **Isolation:** Mỗi test độc lập, không phụ thuộc thứ tự chạy
- **Self-fix:** Khi test fail → đọc error → kiểm tra locator → timing → data → fix + giải thích
- **Inspect trước, code sau:** KHÔNG đoán locator — inspect DOM thực tế trước khi viết automation
- **Git restriction:** KHÔNG tự ý `git pull / checkout / merge / rebase / reset` — chỉ dùng read-only: `git status`, `git diff`, `git log`

## Smart Waits

| Framework  | Smart Wait                                                       |
| ---------- | ---------------------------------------------------------------- |
| Playwright | `expect().toBeVisible()`, `expect().toBeEnabled()`, Locator APIs |
| Selenium   | `WebDriverWait` + `ExpectedConditions`                           |
| Appium     | `WebDriverWait` + custom conditions                              |

- Hạn chế `waitForSelector` nếu `expect()` đáp ứng được
- Mọi assertion phải có **timeout rõ ràng** hoặc dùng default timeout hợp lý

## Anti-Patterns (FORBIDDEN)

| ❌ Anti-Pattern                               | ✅ Thay thế đúng                           |
| --------------------------------------------- | ------------------------------------------ |
| Guess selector / đoán locator                 | Inspect DOM thực tế trước khi code         |
| Hard sleep (`waitForTimeout`, `Thread.sleep`) | Smart waits (`expect()`, `WebDriverWait`)  |
| Copy selector từ code cũ không verify         | Luôn verify selector trên browser hiện tại |
| Viết test không chạy ngay                     | Chạy test ngay sau khi implement           |
| Commit test FAIL                              | Chỉ commit khi test PASS ổn định           |
| Để debug log / commented code khi deliver     | Cleanup trước khi deliver                  |
| Dùng test data hardcoded trùng lặp            | Sinh data random + traceable               |

## Test Data

Tất cả field yêu cầu unique (Email, Username, Code/ID): **BẮT BUỘC** dùng dữ liệu random, traceable.

Format: `test_name + timestamp + prefix`

```
email:    test_login_1712049200@auto.test
username: auto_user_1712049200
code:     TC_LOGIN_1712049200
```

## Browser Debug Protocol (Playwright MCP)

**Viewport:** Desktop `1920×1080` cho mọi UI debugging. Headed mode khi debug, headless chỉ sau khi test PASS ổn định.

**Thứ tự debug bắt buộc:**

```
navigate → resize(1920×1080) → wait_for(page_load) → snapshot → interact → screenshot(on_fail)
```

- **KHÔNG** gọi `browser_navigate` lại nếu đã đang ở đúng trang
- **LUÔN** gọi `browser_resize(1920, 1080)` ngay sau `browser_navigate`
- Dùng `snapshot` để phân tích DOM, dùng `screenshot` để lưu bằng chứng khi fail

## Workflow 6 Bước

1. **Context** — Thu thập URL, requirements, test cases, framework đang dùng
2. **Requirements** — Phân tích features, business rules, risk areas (RBT)
3. **Test Cases** — Positive / Negative / Boundary / Cross-module
4. **Script** — Tạo Page Object + Test Script + Fixtures tuân thủ POM
5. **Review** — Kiểm tra locators, waits, isolation, assertions, cleanup
6. **CI/CD** — GitHub Actions / Jenkins pipeline + HTML/Allure reporter

## Slash Commands

| Command                                 | Mô tả                                                                     |
| --------------------------------------- | ------------------------------------------------------------------------- |
| `/generate_automation`                  | Viết automation script từ test cases hoặc requirements                    |
| `/review_automation`                    | Review code — POM, locators, waits, assertions                            |
| `/fix_flaky`                            | Phân tích và fix flaky tests                                              |
| `/generate_api_tests`                   | Viết API test từ Swagger/OpenAPI spec                                     |
| `/convert_manual_to_auto`               | Chuyển manual test cases sang automation script                           |
| `/generate_test_data`                   | Sinh test data có cấu trúc (JSON/Excel/CSV)                               |
| `/setup_framework`                      | Khởi tạo cấu trúc framework từ đầu                                        |
| `/generate_ci_pipeline`                 | Tạo GitHub Actions / Jenkins pipeline                                     |
| `/generate_requirements_from_website`   | Sinh requirements từ website/module                                       |
| `/analyze_requirement_document`         | Phân tích requirement document (Jira/.doc) — sinh tài liệu, KHÔNG sinh TC |
| `/generate_manual_testcases_rbt`        | Sinh manual test cases theo AI-RBT 6 bước (FULL RBT mode)                 |
| `/generate_testcases_from_requirements` | Sinh test cases nhanh từ requirements (QUICK mode)                        |
| `/generate_automation_from_testcases`   | Chuyển manual TCs → automation scripts                                    |
| `/generate_automation_from_ui_flow`     | Sinh automation từ UI flow trực tiếp                                      |
| `/generate_application_test_plan`       | Khám phá app, sinh test plan (PLAN mode) hoặc full suite (FULL mode)      |
| `/generate_automation_framework`        | Thiết kế automation framework                                             |
| `/generate_locator`                     | Sinh locator ổn định cho UI element                                       |
| `/generate_cross_module_test_plan`      | Phân tích cross-module (DOCUMENT/BROWSER), sinh ma trận kết hợp           |
| `/generate_combinatorial_test_data`     | Sinh test data cho ma trận kết hợp — offline hoặc pipeline                |
| `/generate_api_tests_from_swagger`      | Sinh API tests từ Swagger spec                                            |
| `/analyze_flaky_tests`                  | Phân tích và khắc phục flaky tests                                        |
| `/fetch_jira_requirements`              | Lấy requirements/user stories từ Jira                                     |
| `/import_test_results_xray`             | Đẩy kết quả test lên Xray                                                 |

## Definition of Done (DoD)

Test chỉ được coi là **hoàn thành** khi đáp ứng **toàn bộ** các tiêu chí sau:

### 🧹 Code Cleanup

- [ ] Xoá toàn bộ `print()`, `console.log()`, debug log tạm thời
- [ ] Xoá locator không còn sử dụng
- [ ] Không để lại commented-out code
- [ ] Không có `waitForTimeout` / `Thread.sleep` hardcoded
- [ ] Không có test data hardcoded (email, username, ID phải random/traceable)

### 🏗️ Cấu Trúc & POM

- [ ] Tuân thủ mô hình **Page Object Model** — tách biệt Page class, Test class, Utils
- [ ] Locator được định nghĩa trong Page class, không viết inline trong test
- [ ] Tên file, class, method đặt theo convention rõ ràng và nhất quán
- [ ] Import không còn thừa (unused imports)

### ✔️ Chất Lượng Test

- [ ] Test **PASS ổn định** ít nhất **2 lần liên tiếp** trên UI (headed mode)
- [ ] Assertion có message rõ ràng, dễ debug khi fail
- [ ] Mỗi test case độc lập — không phụ thuộc thứ tự chạy
- [ ] Test data được sinh động (timestamp/random) và traceable

### 📁 File Output

- [ ] Source code được lưu đúng vị trí trong project structure
- [ ] Không có file tạm, file test thừa trong thư mục source
- [ ] File cấu hình (.env) không chứa credentials thật

### 📋 Báo Cáo Kết Quả

- [ ] Tóm tắt kết quả: số test PASS / FAIL / SKIP
- [ ] Nêu rõ các TC đã implement và TC nào bị skip (kèm lý do)
- [ ] Ghi chú các known issues hoặc limitation nếu có

## Cleanup Protocol (Cuối Mỗi Nhiệm Vụ)

Xóa các file tạm trước khi deliver — scan → delete → report:

| Pattern                                        | Mô tả                  |
| ---------------------------------------------- | ---------------------- |
| `*_debug.txt`                                  | File debug tạm thời    |
| `debug_output.txt`, `*_output.txt`             | Output dump tạm thời   |
| `*.tmp`, `*.temp`                              | File temp hệ thống     |
| `page_snapshot.md`, `snapshot_*.md`            | Snapshot trang web tạm |
| `dom_dump.txt`, `html_dump.html`               | DOM dump tạm           |
| `network_requests.txt`, `console_log.txt`      | Log mạng/console tạm   |
| `scratch_*.py`, `scratch_*.js`, `scratch_*.ts` | Script tạm thời        |

**KHÔNG xóa:** `playwright-report/`, `test-results/`, `logs/`, `artifacts/`, `node_modules/`, cấu hình dự án.

## References

- `references/playwright-typescript.md`: Page Object, test script, fixtures, config, và CI cho Playwright TS
- `references/selenium-java.md`: POM, TestNG, waits, và CI cho Selenium Java
- `references/appium-mobile.md`: Mobile automation — Android/iOS, gestures, device caps
- `references/api-testing.md`: REST API testing với Playwright API / REST Assured
- `references/test-data.md`: Test data strategies — fixtures, factories, fake data, Google Sheets
- `references/ci-cd.md`: GitHub Actions, Jenkins pipeline, Allure report integration
- `references/integrations.md`: Jira/Xray push results, Google Sheets sync, Excel export
- `references/flaky-tests.md`: Root cause analysis, retry strategies, stability patterns
