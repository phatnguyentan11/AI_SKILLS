# Flaky Test Analysis & Fix Reference

## Nguyên Nhân Phổ Biến

| Nguyên nhân               | Triệu chứng                         | Fix                                                  |
| ------------------------- | ----------------------------------- | ---------------------------------------------------- |
| **Timing/Race condition** | Fail ngẫu nhiên, pass khi chạy lại  | Dùng `expect().toBeVisible()` thay `waitForTimeout`  |
| **Locator không ổn định** | Fail sau deploy UI mới              | Dùng `data-testid`, tránh class động                 |
| **Test không độc lập**    | Fail khi chạy song song             | Thêm `beforeEach` setup, dùng unique data            |
| **Test data conflict**    | Fail khi chạy nhiều lần             | Dùng unique email/username mỗi run                   |
| **Environment**           | Chỉ fail trên CI                    | Thêm screenshot/video on failure, kiểm tra env vars  |
| **Animation/transition**  | Fail khi click element đang animate | `waitForFunction` hoặc disable animations trong test |
| **Network latency**       | Timeout trên CI                     | Tăng timeout, dùng `waitForResponse`                 |

## Quy Trình Debug Flaky Test

```
1. Đọc error message + stack trace đầy đủ
2. Xem screenshot/video của lần fail
3. Kiểm tra: locator có đúng không?
4. Kiểm tra: có hardcoded wait không?
5. Kiểm tra: test có phụ thuộc test khác không?
6. Kiểm tra: test data có bị conflict không?
7. Reproduce locally với --repeat-each=10
8. Fix → chạy lại nhiều lần để xác nhận stable
```

## Playwright — Retry & Stability

```typescript
// playwright.config.ts
export default defineConfig({
  retries: process.env.CI ? 2 : 0, // Retry 2 lần trên CI
  timeout: 30000, // 30s per test
  expect: { timeout: 10000 }, // 10s per assertion
});

// Retry specific test
test("flaky test", async ({ page }) => {
  test.slow(); // Triple the timeout for this test
  // ...
});
```

## Playwright — Disable Animations

```typescript
// Trong beforeEach hoặc global setup
await page.addStyleTag({
  content: `*, *::before, *::after { 
    animation-duration: 0s !important; 
    transition-duration: 0s !important; 
  }`,
});
```

## Playwright — Unique Test Data

```typescript
// helpers/test-data.ts
import { v4 as uuidv4 } from "uuid";

export function generateUser() {
  const id = uuidv4().slice(0, 8);
  return {
    name: `Test User ${id}`,
    email: `test.${id}@example.com`,
    password: "TestPass123!",
  };
}

// In test
const user = generateUser();
await registerPage.register(user.name, user.email, user.password);
```

## Playwright — Wait for Network Idle

```typescript
// Sau khi action cần chờ API
await page.getByRole("button", { name: "Save" }).click();
await page.waitForResponse(
  (resp) => resp.url().includes("/api/users") && resp.status() === 200,
);
await expect(page.getByTestId("success-toast")).toBeVisible();
```

## Selenium — Fluent Wait

```java
// Thay vì Thread.sleep(3000)
Wait<WebDriver> wait = new FluentWait<>(driver)
    .withTimeout(Duration.ofSeconds(15))
    .pollingEvery(Duration.ofMillis(500))
    .ignoring(NoSuchElementException.class)
    .ignoring(StaleElementReferenceException.class);

WebElement element = wait.until(d ->
    d.findElement(By.cssSelector("[data-testid='result']")));
```

## Checklist Xác Nhận Test Stable

- [ ] Chạy 10 lần liên tiếp: `npx playwright test --repeat-each=10`
- [ ] Chạy song song: `npx playwright test --workers=4`
- [ ] Chạy trên CI pipeline ít nhất 3 lần
- [ ] Không có hardcoded `sleep` / `Thread.sleep`
- [ ] Test data unique mỗi run
- [ ] Không phụ thuộc thứ tự chạy
