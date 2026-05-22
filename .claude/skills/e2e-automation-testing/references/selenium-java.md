# Selenium Java Reference

## Project Structure (Maven)

```
src/
├── main/java/
│   └── com/project/
│       ├── pages/          # Page Object classes
│       ├── helpers/        # Utilities, DriverManager
│       └── constants/      # Enums, constants
├── test/java/
│   └── com/project/
│       ├── tests/          # Test classes
│       └── data/           # Test data providers
├── src/test/resources/
│   ├── testng.xml
│   └── config.properties
└── pom.xml
```

## Page Object Pattern

```java
import org.openqa.selenium.*;
import org.openqa.selenium.support.*;

public class LoginPage {
    private WebDriver driver;

    @FindBy(css = "[data-testid='username']")
    private WebElement usernameInput;

    @FindBy(css = "[data-testid='password']")
    private WebElement passwordInput;

    @FindBy(css = "[data-testid='login-btn']")
    private WebElement loginButton;

    @FindBy(css = "[data-testid='error-msg']")
    private WebElement errorMessage;

    public LoginPage(WebDriver driver) {
        this.driver = driver;
        PageFactory.initElements(driver, this);
    }

    public void navigate() {
        driver.get(ConfigManager.get("base.url") + "/login");
    }

    public void login(String username, String password) {
        usernameInput.clear();
        usernameInput.sendKeys(username);
        passwordInput.clear();
        passwordInput.sendKeys(password);
        loginButton.click();
    }

    public String getErrorMessage() {
        return errorMessage.getText();
    }
}
```

## Test Class (TestNG)

```java
import org.testng.annotations.*;
import org.testng.Assert;

public class LoginTest extends BaseTest {
    private LoginPage loginPage;

    @BeforeMethod
    public void setUp() {
        loginPage = new LoginPage(driver);
        loginPage.navigate();
    }

    @Test(description = "Valid login should redirect to dashboard")
    public void testValidLogin() {
        loginPage.login("valid_user@test.com", "ValidPass123");
        Assert.assertTrue(driver.getCurrentUrl().contains("/dashboard"),
            "Should redirect to dashboard after valid login");
    }

    @Test(description = "Invalid login should show error message")
    public void testInvalidLogin() {
        loginPage.login("invalid@test.com", "wrongpass");
        Assert.assertEquals(loginPage.getErrorMessage(), "Invalid credentials");
    }

    @Test(dataProvider = "loginData")
    public void testLoginWithMultipleUsers(String username, String password, boolean expectedResult) {
        loginPage.login(username, password);
        // assert based on expectedResult
    }

    @DataProvider(name = "loginData")
    public Object[][] loginData() {
        return new Object[][] {
            {"user1@test.com", "Pass123", true},
            {"invalid@test.com", "wrong", false},
        };
    }
}
```

## BaseTest with DriverManager

```java
public class BaseTest {
    protected WebDriver driver;
    protected WebDriverWait wait;

    @BeforeClass
    public void setUpClass() {
        driver = DriverManager.getDriver();
        wait = new WebDriverWait(driver, Duration.ofSeconds(10));
    }

    @AfterClass
    public void tearDownClass() {
        if (driver != null) driver.quit();
    }
}
```

## Smart Waits (Explicit Wait)

```java
// Wait for element visible
WebDriverWait wait = new WebDriverWait(driver, Duration.ofSeconds(10));
WebElement element = wait.until(ExpectedConditions.visibilityOfElementLocated(
    By.cssSelector("[data-testid='result']")));

// Wait for URL
wait.until(ExpectedConditions.urlContains("/dashboard"));

// Wait for text
wait.until(ExpectedConditions.textToBePresentInElement(
    errorMsg, "Invalid credentials"));

// KHÔNG dùng Thread.sleep()
```
