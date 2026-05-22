# CI/CD Integration Reference

## GitHub Actions — Playwright

```yaml
# .github/workflows/playwright.yml
name: Playwright Tests

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-node@v4
        with:
          node-version: "20"
          cache: "npm"

      - name: Install dependencies
        run: npm ci

      - name: Install Playwright browsers
        run: npx playwright install --with-deps chromium

      - name: Run Playwright tests
        run: npx playwright test
        env:
          BASE_URL: ${{ secrets.BASE_URL }}
          API_TOKEN: ${{ secrets.API_TOKEN }}

      - name: Upload HTML report
        uses: actions/upload-artifact@v4
        if: always()
        with:
          name: playwright-report
          path: playwright-report/
          retention-days: 30

      - name: Upload Allure results
        uses: actions/upload-artifact@v4
        if: always()
        with:
          name: allure-results
          path: allure-results/
```

## GitHub Actions — Selenium (Maven)

```yaml
# .github/workflows/selenium.yml
name: Selenium Tests

on:
  push:
    branches: [main, develop]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-java@v4
        with:
          java-version: "17"
          distribution: "temurin"
          cache: "maven"

      - name: Run tests
        run: mvn test -Dsurefire.suiteXmlFiles=testng.xml
        env:
          BASE_URL: ${{ secrets.BASE_URL }}
          TEST_USER: ${{ secrets.TEST_USER }}
          TEST_PASS: ${{ secrets.TEST_PASS }}

      - name: Upload Allure results
        uses: actions/upload-artifact@v4
        if: always()
        with:
          name: allure-results
          path: target/allure-results/
```

## Allure Report Setup (Playwright)

```bash
# Install
npm install -D allure-playwright allure-commandline

# Run and generate
npx playwright test
npx allure generate allure-results --clean -o allure-report
npx allure open allure-report
```

```typescript
// playwright.config.ts
reporter: [
  [
    "allure-playwright",
    {
      outputFolder: "allure-results",
      suiteTitle: false,
      categories: [
        {
          name: "Flaky Tests",
          matchedStatuses: ["broken"],
          messageRegex: ".*timeout.*",
        },
      ],
    },
  ],
  ["html", { outputFolder: "playwright-report", open: "never" }],
  ["list"],
];
```

## Parallel Execution & Sharding

```bash
# Sharding across 4 machines (GitHub Actions matrix)
npx playwright test --shard=1/4
npx playwright test --shard=2/4
npx playwright test --shard=3/4
npx playwright test --shard=4/4
```

```yaml
# GitHub Actions matrix sharding
strategy:
  matrix:
    shardIndex: [1, 2, 3, 4]
    shardTotal: [4]
steps:
  - run: npx playwright test --shard=${{ matrix.shardIndex }}/${{ matrix.shardTotal }}
```

## Jenkins Pipeline (Declarative)

```groovy
pipeline {
    agent any
    environment {
        BASE_URL = credentials('base-url')
        API_TOKEN = credentials('api-token')
    }
    stages {
        stage('Install') {
            steps {
                sh 'npm ci'
                sh 'npx playwright install --with-deps chromium'
            }
        }
        stage('Test') {
            steps {
                sh 'npx playwright test'
            }
            post {
                always {
                    publishHTML([
                        allowMissing: false,
                        reportDir: 'playwright-report',
                        reportFiles: 'index.html',
                        reportName: 'Playwright Report'
                    ])
                }
            }
        }
    }
}
```
