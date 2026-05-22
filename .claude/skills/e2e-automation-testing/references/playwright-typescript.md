# Playwright TypeScript Reference

## Project Structure

```
src/
├── pages/              # Page Object classes
│   ├── LoginPage.ts
│   └── DashboardPage.ts
├── tests/              # Test scripts
│   └── login.spec.ts
├── helpers/            # Utilities, custom fixtures
├── fixtures/           # Test data (JSON)
├── test-data/          # Factory functions
└── playwright.config.ts
```

## Page Object Pattern

```typescript
import { Page, Locator } from "@playwright/test";

export class LoginPage {
  readonly page: Page;
  readonly usernameInput: Locator;
  readonly passwordInput: Locator;
  readonly loginButton: Locator;
  readonly errorMessage: Locator;

  constructor(page: Page) {
    this.page = page;
    this.usernameInput = page.getByTestId("username");
    this.passwordInput = page.getByTestId("password");
    this.loginButton = page.getByRole("button", { name: "Login" });
    this.errorMessage = page.getByTestId("error-msg");
  }

  async navigate() {
    await this.page.goto("/login");
    await this.page.waitForLoadState("networkidle");
  }

  async login(username: string, password: string) {
    await this.usernameInput.fill(username);
    await this.passwordInput.fill(password);
    await this.loginButton.click();
  }
}
```

## Test Script Pattern

```typescript
import { test, expect } from "@playwright/test";
import { LoginPage } from "../pages/LoginPage";
import testData from "../fixtures/users.json";

test.describe("Login Feature", () => {
  let loginPage: LoginPage;

  test.beforeEach(async ({ page }) => {
    loginPage = new LoginPage(page);
    await loginPage.navigate();
  });

  test("should login successfully with valid credentials", async ({ page }) => {
    await loginPage.login(
      testData.validUser.username,
      testData.validUser.password,
    );
    await expect(page).toHaveURL("/dashboard");
    await expect(page.getByTestId("welcome-msg")).toBeVisible();
  });

  test("should show error with invalid credentials", async () => {
    await loginPage.login("invalid@test.com", "wrongpass");
    await expect(loginPage.errorMessage).toBeVisible();
    await expect(loginPage.errorMessage).toContainText("Invalid credentials");
  });
});
```

## playwright.config.ts

```typescript
import { defineConfig, devices } from "@playwright/test";

export default defineConfig({
  testDir: "./src/tests",
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 1 : undefined,
  reporter: [
    ["html", { outputFolder: "playwright-report" }],
    ["allure-playwright", { outputFolder: "allure-results" }],
  ],
  use: {
    baseURL: process.env.BASE_URL || "http://localhost:3000",
    trace: "on-first-retry",
    screenshot: "only-on-failure",
    video: "retain-on-failure",
  },
  projects: [
    { name: "chromium", use: { ...devices["Desktop Chrome"] } },
    { name: "firefox", use: { ...devices["Desktop Firefox"] } },
  ],
});
```

## Custom Fixtures

```typescript
// helpers/fixtures.ts
import { test as base } from "@playwright/test";
import { LoginPage } from "../pages/LoginPage";

type MyFixtures = {
  loginPage: LoginPage;
  authenticatedPage: Page;
};

export const test = base.extend<MyFixtures>({
  loginPage: async ({ page }, use) => {
    const loginPage = new LoginPage(page);
    await loginPage.navigate();
    await use(loginPage);
  },
  authenticatedPage: async ({ page }, use) => {
    // Pre-authenticate via API to skip UI login
    await page.request.post("/api/auth/login", {
      data: {
        username: process.env.TEST_USER,
        password: process.env.TEST_PASS,
      },
    });
    await use(page);
  },
});
```

## Smart Wait Patterns

```typescript
// Wait for element
await expect(locator).toBeVisible({ timeout: 10000 });
await expect(locator).toHaveText("Expected Text");
await expect(locator).toHaveCount(5);

// Wait for navigation
await Promise.all([page.waitForURL("**/dashboard"), submitButton.click()]);

// Wait for API response
const responsePromise = page.waitForResponse("**/api/users");
await page.getByRole("button", { name: "Load Users" }).click();
const response = await responsePromise;
```
