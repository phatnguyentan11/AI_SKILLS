# Rate Limiting — ASP.NET Core Patterns

> **Khi nào dùng:** theo kiến trúc đang có của project trước. Mặc định của package là controller-service-repository; chỉ dùng Minimal API, DDL trong code hoặc .NET Aspire khi project đích đã theo kiểu đó, hoặc plan đã duyệt chọn nó.

Pattern này mô tả cách cấu hình rate limiter, áp dụng per-endpoint, và trả về HTTP 429.

---

## 1. Đăng ký nhiều named limiters

```csharp
// Đăng ký nhiều chính sách rate limit với tên khác nhau
builder.Services.AddRateLimiter(options =>
{
    // Chính sách cho public API — 60 request/phút
    options.AddFixedWindowLimiter("public-api", opt =>
    {
        opt.PermitLimit = 60;
        opt.Window = TimeSpan.FromMinutes(1);
        opt.QueueLimit = 0;
        opt.QueueProcessingOrder = QueueProcessingOrder.OldestFirst;
    });

    // Chính sách nghiêm ngặt hơn cho write operations — 10 request/phút
    options.AddFixedWindowLimiter("write-operations", opt =>
    {
        opt.PermitLimit = 10;
        opt.Window = TimeSpan.FromMinutes(1);
        opt.QueueLimit = 0;
        opt.QueueProcessingOrder = QueueProcessingOrder.OldestFirst;
    });

    // Trả về 429 thay vì 503 khi vượt limit
    options.RejectionStatusCode = 429;
});
```

---

## 2. Kích hoạt rate limiter trong pipeline

```csharp
// Đặt UseRateLimiter sau admin guard, trước endpoints
app.UseRateLimiter();
```

---

## 3. Áp dụng rate limiter cho endpoint

```csharp
// Gắn tên policy bằng RequireRateLimiting — phải khớp với tên đã đăng ký
app.MapGet("/api/items", async (ICatalog catalog, CancellationToken ct) =>
    Results.Ok(await catalog.GetItemsAsync(ct))
).WithName("GetItems").RequireRateLimiting("public-api");

// Endpoint search — cùng policy public-api
app.MapGet("/api/items/search", async (ICatalog catalog, string? q, CancellationToken ct) =>
    Results.Ok(await catalog.SearchAsync(q ?? "", ct))
).WithName("SearchItems").RequireRateLimiting("public-api");

// Endpoint write — policy nghiêm hơn
app.MapPost("/api/planner/entries", async (IEntryService svc, AddEntryRequest req, CancellationToken ct) =>
    Results.Ok(await svc.AddAsync(req, ct))
).WithName("AddEntry").RequireRateLimiting("write-operations");
```

---

## 4. Clamp tham số phân trang kết hợp rate limiter

```csharp
// Double protection: rate limiter + server-side clamp ngăn pageSize lớn
app.MapGet("/api/items", async (
    ICatalog catalog,
    int page = 1, int pageSize = 20,
    CancellationToken ct = default) =>
{
    // Clamp phía server bất kể client gửi gì
    pageSize = Math.Clamp(pageSize, 1, 100);
    page = Math.Max(1, page);
    return Results.Ok(await catalog.GetItemsPagedAsync(page, pageSize, ct));
}).WithName("GetItemsPaged").RequireRateLimiting("public-api");
```

---

## 5. Loại trừ endpoint khỏi rate limiter

```csharp
// ExcludeFromDescription cũng ẩn endpoint khỏi OpenAPI — dùng cho system routes
app.MapGet("/robots.txt", (IConfiguration cfg, HttpContext ctx) =>
{
    var baseUrl = cfg["PublicBaseUrl"] ?? $"{ctx.Request.Scheme}://{ctx.Request.Host}";
    return Results.Text($"""
        User-agent: *
        Allow: /
        Disallow: /admin/
        Sitemap: {baseUrl}/sitemap.xml
        """);
}).ExcludeFromDescription();
// Không gắn RequireRateLimiting — robots.txt không cần giới hạn
```
