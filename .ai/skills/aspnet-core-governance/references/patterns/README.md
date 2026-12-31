# ASP.NET Core Patterns — Index

> **Khi nào dùng:** theo kiến trúc đang có của project trước. Mặc định của package là controller-service-repository; chỉ dùng Minimal API, DDL trong code hoặc .NET Aspire khi project đích đã theo kiểu đó, hoặc plan đã duyệt chọn nó.

Tập tài liệu này trích xuất và tổng hợp các **patterns thực tế** từ codebase ASP.NET Core. Mỗi file tập trung vào một technical domain, có code snippets thực tế, không pseudo-code.

Viết generic — áp dụng được cho mọi project ASP.NET Core, không hardcode tên project cụ thể.

---

## Danh mục

| #   | File                                                       | Nội dung chính                                                                                      |
| --- | ---------------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| 01  | [01-minimal-api.md](01-minimal-api.md)                     | Minimal API: MapGet/Post/Patch, Results, route constraints, record types, named routes              |
| 02  | [02-middleware.md](02-middleware.md)                       | Middleware pipeline: custom middleware class, inline guard, fire-and-forget analytics               |
| 03  | [03-dependency-injection.md](03-dependency-injection.md)   | DI: extension methods, lifetime, optional inject, IOptions, conditional registration                |
| 04  | [04-rate-limiting.md](04-rate-limiting.md)                 | Rate limiting: FixedWindowLimiter, named policies, RequireRateLimiting, 429 rejection               |
| 05  | [05-background-services.md](05-background-services.md)     | Background services: BackgroundService, polling loop, daemon + CLI mode trong một binary            |
| 06  | [06-repository-npgsql.md](06-repository-npgsql.md)         | Repository với Npgsql: CRUD, transaction, RETURNING, SKIP LOCKED, dynamic UPDATE                    |
| 07  | [07-schema-initialization.md](07-schema-initialization.md) | Schema initialization: idempotent DDL, initializer chain, no EF migrations                          |
| 08  | [08-options-pattern.md](08-options-pattern.md)             | Options pattern: POCO config, section binding, env override, CLI override via AddInMemoryCollection |
| 09  | [09-domain-modeling.md](09-domain-modeling.md)             | Domain modeling: sealed records, enums, static catalog, pure domain service, policy evaluator       |
| 10  | [10-aspire-orchestration.md](10-aspire-orchestration.md)   | .NET Aspire: DistributedApplication, WaitForCompletion, health check, Vite frontend                 |

---

## Nguyên tắc của codebase nguồn

Các điểm dưới đây mô tả codebase mà bộ patterns này được trích ra. Đây không phải luật cho project khác: nếu project đích dùng Controller hoặc EF Core thì giữ nguyên cách của project đó.

- **Không dùng EF Core migrations** — schema được quản lý bằng idempotent DDL trong initializer classes.
- **Không Controller** — toàn bộ API dùng Minimal API với `MapGet`/`MapPost`/`MapPatch`.
- **Không ORM** — repository viết thẳng SQL với Npgsql `NpgsqlDataSource`.
- **Records cho DTO và domain objects** — immutable, equality theo value, serialize clean.
- **Static pure functions** cho business logic không state — dễ test, không DI.
- **Conditional DI registration** — swap implementation (InMemory / Postgres) theo connection string.
- **.NET Aspire** orchestrate startup order và dependency giữa các service.
