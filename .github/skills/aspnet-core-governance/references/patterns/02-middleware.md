# Middleware Pipeline — ASP.NET Core Patterns

> **Khi nào dùng:** theo kiến trúc đang có của project trước. Mặc định của package là controller-service-repository; chỉ dùng Minimal API, DDL trong code hoặc .NET Aspire khi project đích đã theo kiểu đó, hoặc plan đã duyệt chọn nó.

Pattern này mô tả cách viết và đăng ký middleware trong ASP.NET Core: custom middleware class, inline middleware, thứ tự pipeline, và fire-and-forget analytics.

---

## 1. Custom middleware class

```csharp
// Middleware class: inject qua constructor, expose InvokeAsync
public sealed class SearchAnalyticsMiddleware
{
    private readonly RequestDelegate _next;
    private readonly NpgsqlDataSource? _db;
    private readonly ILogger<SearchAnalyticsMiddleware> _logger;

    public SearchAnalyticsMiddleware(
        RequestDelegate next,
        IServiceProvider services,
        ILogger<SearchAnalyticsMiddleware> logger)
    {
        _next = next;
        // Service optional — middleware hoạt động được ngay cả khi DB chưa cấu hình
        _db = services.GetService<NpgsqlDataSource>();
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext ctx)
    {
        // Gọi middleware tiếp theo trước, xử lý analytics SAU khi response trả về
        await _next(ctx);

        if (_db is null) return;

        try
        {
            var path = ctx.Request.Path.Value ?? string.Empty;
            if (path.StartsWith("/api/items/search", StringComparison.OrdinalIgnoreCase))
            {
                var q = ctx.Request.Query["q"].ToString();
                if (!string.IsNullOrWhiteSpace(q))
                {
                    var qNorm = NormalizeQuery(q);
                    var hadResults = ctx.Response.StatusCode == 200;
                    // Fire-and-forget — không bao giờ block response
                    _ = Task.Run(() => LogSearchAsync(qNorm, hadResults));
                }
            }
        }
        catch (Exception ex)
        {
            // Analytics failure không ảnh hưởng request người dùng
            _logger.LogDebug(ex, "Analytics capture failed (non-critical).");
        }
    }
}
```

---

## 2. Đăng ký middleware class trong pipeline

```csharp
// Đăng ký theo thứ tự: guard trước, analytics sau, rate limiter cuối cùng
app.UseMiddleware<SearchAnalyticsMiddleware>();
app.UseRateLimiter();
```

---

## 3. Inline middleware — API key guard cho admin routes

```csharp
// Middleware viết trực tiếp trong Program.cs cho logic đơn giản, một lần dùng
app.Use(async (ctx, next) =>
{
    if (ctx.Request.Path.StartsWithSegments("/admin") ||
        ctx.Request.Path.StartsWithSegments("/api/admin"))
    {
        var expectedKey = ctx.RequestServices
            .GetRequiredService<IConfiguration>()["AdminApiKey"];
        // Từ chối nếu key trống hoặc không khớp
        if (string.IsNullOrEmpty(expectedKey) ||
            !ctx.Request.Headers.TryGetValue("X-Admin-Key", out var key) ||
            key != expectedKey)
        {
            ctx.Response.StatusCode = 401;
            await ctx.Response.WriteAsync("Unauthorized");
            return; // Short-circuit — không gọi next
        }
    }
    await next(ctx);
});
```

---

## 4. Fire-and-forget logging trong middleware

```csharp
// Ghi log analytics vào DB mà không block response chính
private async Task LogSearchAsync(string qNorm, bool hadResults)
{
    try
    {
        await using var conn = await _db!.OpenConnectionAsync();
        await using var cmd = conn.CreateCommand();
        cmd.CommandText = """
            INSERT INTO analytics.search_log (query_norm, had_results, result_count)
            VALUES (@q, @had, 0)
            """;
        cmd.Parameters.AddWithValue("q", qNorm);
        cmd.Parameters.AddWithValue("had", hadResults);
        await cmd.ExecuteNonQueryAsync();
    }
    catch (Exception ex)
    {
        _logger.LogDebug(ex, "Failed to write search log.");
    }
}
```

---

## 5. Static helper method dùng ngoài middleware context

```csharp
// Static method: cho phép endpoint gọi trực tiếp khi cần log miss
public static async Task LogBarcodeMissAsync(NpgsqlDataSource db, string barcode, ILogger logger)
{
    try
    {
        await using var conn = await db.OpenConnectionAsync();
        await using var cmd = conn.CreateCommand();
        cmd.CommandText = "INSERT INTO analytics.barcode_miss_log (barcode) VALUES (@b)";
        cmd.Parameters.AddWithValue("b", barcode);
        await cmd.ExecuteNonQueryAsync();
    }
    catch (Exception ex)
    {
        logger.LogDebug(ex, "Failed to write barcode miss log.");
    }
}
```

---

## 6. Gọi static helper từ endpoint

```csharp
// Endpoint barcode: tìm miss trong DB rồi fire-and-forget log
app.MapGet("/api/items/barcode/{code}", async (
    string code, ICatalog catalog,
    NpgsqlDataSource? db,
    ILogger<Program> logger,
    CancellationToken ct) =>
{
    var item = await catalog.GetItemByBarcodeAsync(code, ct);
    if (item is null && db is not null)
        _ = Task.Run(() => SearchAnalyticsMiddleware.LogBarcodeMissAsync(db, code, logger));
    return item is not null ? Results.Ok(item) : Results.NotFound();
});
```

---

## 7. Chuẩn hóa chuỗi không dấu trong middleware

```csharp
// Bỏ dấu tiếng Việt để lưu query chuẩn hóa vào analytics
private static string NormalizeQuery(string input)
{
    var normalized = input.Normalize(NormalizationForm.FormD);
    var sb = new StringBuilder(normalized.Length);
    foreach (var ch in normalized)
    {
        if (CharUnicodeInfo.GetUnicodeCategory(ch) != UnicodeCategory.NonSpacingMark)
            sb.Append(ch);
    }
    return sb.ToString().ToLowerInvariant().Trim();
}
```

---

## 8. Thứ tự pipeline đúng trong Program.cs

```csharp
// Thứ tự quan trọng:
// 1. Admin key guard (inline) — chặn sớm trước bất kỳ logic nào
// 2. Analytics middleware — chạy sau response, không block
// 3. Rate limiter — áp dụng sau guard để tránh consume quota cho request bị từ chối

app.Use(async (ctx, next) => { /* admin guard */ await next(ctx); });
app.UseMiddleware<SearchAnalyticsMiddleware>();
app.UseRateLimiter();

// Endpoints khai báo sau pipeline setup
app.MapGet("/api/items", ...);
```
