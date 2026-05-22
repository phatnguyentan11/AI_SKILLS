# API Testing Reference

## Playwright API Testing (TypeScript)

```typescript
import { test, expect } from "@playwright/test";

const BASE_URL = process.env.API_BASE_URL || "https://api.example.com";

test.describe("Users API", () => {
  test("GET /users - should return list of users", async ({ request }) => {
    const response = await request.get(`${BASE_URL}/users`);
    expect(response.status()).toBe(200);

    const body = await response.json();
    expect(body).toHaveProperty("data");
    expect(Array.isArray(body.data)).toBeTruthy();
  });

  test("POST /users - should create a new user", async ({ request }) => {
    const response = await request.post(`${BASE_URL}/users`, {
      data: {
        name: "Test User",
        email: "test@example.com",
        role: "member",
      },
      headers: {
        Authorization: `Bearer ${process.env.API_TOKEN}`,
        "Content-Type": "application/json",
      },
    });

    expect(response.status()).toBe(201);
    const body = await response.json();
    expect(body).toMatchObject({
      name: "Test User",
      email: "test@example.com",
    });
    expect(body).toHaveProperty("id");
  });

  test("PUT /users/:id - should update user", async ({ request }) => {
    const response = await request.put(`${BASE_URL}/users/1`, {
      data: { name: "Updated Name" },
      headers: { Authorization: `Bearer ${process.env.API_TOKEN}` },
    });
    expect(response.status()).toBe(200);
  });

  test("DELETE /users/:id - should delete user", async ({ request }) => {
    const response = await request.delete(`${BASE_URL}/users/1`, {
      headers: { Authorization: `Bearer ${process.env.API_TOKEN}` },
    });
    expect(response.status()).toBe(204);
  });
});
```

## REST Assured (Java)

```java
import io.restassured.RestAssured;
import io.restassured.response.Response;
import org.testng.annotations.*;
import static io.restassured.RestAssured.*;
import static org.hamcrest.Matchers.*;

public class UsersApiTest {

    @BeforeClass
    public void setUp() {
        RestAssured.baseURI = System.getenv("API_BASE_URL");
        RestAssured.requestSpecification = given()
            .header("Authorization", "Bearer " + System.getenv("API_TOKEN"))
            .contentType("application/json");
    }

    @Test
    public void testGetUsers() {
        given()
        .when()
            .get("/users")
        .then()
            .statusCode(200)
            .body("data", notNullValue())
            .body("data.size()", greaterThan(0));
    }

    @Test
    public void testCreateUser() {
        String payload = """
            {
                "name": "Test User",
                "email": "test@example.com"
            }
            """;

        given()
            .body(payload)
        .when()
            .post("/users")
        .then()
            .statusCode(201)
            .body("name", equalTo("Test User"))
            .body("id", notNullValue());
    }
}
```

## Schema Validation (Playwright)

```typescript
import Joi from "joi";

const userSchema = Joi.object({
  id: Joi.number().required(),
  name: Joi.string().required(),
  email: Joi.string().email().required(),
  role: Joi.string().valid("admin", "member").required(),
  createdAt: Joi.string().isoDate().required(),
});

test("response matches schema", async ({ request }) => {
  const response = await request.get("/users/1");
  const body = await response.json();
  const { error } = userSchema.validate(body);
  expect(error).toBeUndefined();
});
```

## Auth Flow (Bearer Token)

```typescript
// helpers/auth.ts
export async function getAuthToken(
  request: APIRequestContext,
): Promise<string> {
  const response = await request.post("/auth/login", {
    data: {
      email: process.env.TEST_USER_EMAIL,
      password: process.env.TEST_USER_PASSWORD,
    },
  });
  const body = await response.json();
  return body.token;
}

// In test
test.beforeAll(async ({ request }) => {
  token = await getAuthToken(request);
});
```
