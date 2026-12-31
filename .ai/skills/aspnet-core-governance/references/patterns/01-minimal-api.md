# Minimal API — ASP.NET Core Patterns

> **Khi nào dùng:** theo kiến trúc đang có của project trước. Mặc định của package là controller-service-repository; chỉ dùng Minimal API, DDL trong code hoặc .NET Aspire khi project đích đã theo kiểu đó, hoặc plan đã duyệt chọn nó.

Pattern này mô tả cách tổ chức Minimal API trong ASP.NET Core: định nghĩa endpoints, truyền tham số, trả về kết quả, và đặt tên route.

---

## 1. Khởi tạo builder và cấu hình JSON

```csharp
// Khởi tạo builder từ args dòng lệnh
var builder = WebApplication.CreateBuilder(args);

// Cấu hình serializer JSON toàn cục — enum serialize thành string thay vì số
builder.Services.ConfigureHttpJsonOptions(options =>
{
    options.SerializerOptions.Converters.Add(new JsonStringEnumConverter());
});
```

---

## 2. Endpoint đơn giản — redirect và health check

```csharp
// Redirect root về /health
app.MapGet("/", () => Results.Redirect("/health"));

// Health endpoint: inject nhiều service qua tham số, truy vấn DB kiểm tra kết nối
app.MapGet("/health", async (ICatalog catalog, IServiceProvider sp, CancellationToken ct) =>
{
    var baseHealth = catalog.GetHealth();
    string dbStatus = "skipped";
    try
    {
        var db = sp.GetService<NpgsqlDataSource>();
        if (db != null)
        {
            await using var conn = await db.OpenConnectionAsync(ct);
            await using var cmd = conn.CreateCommand();
            cmd.CommandText = "SELECT 1";
            await cmd.ExecuteScalarAsync(ct);
            dbStatus = "ok";
        }
    }
    catch (Exception ex)
    {
        dbStatus = $"error: {ex.Message[..Math.Min(80, ex.Message.Length)]}";
    }
    return Results.Ok(new { baseHealth.Status, baseHealth.CheckedAt, database = dbStatus });
}).WithName("Health");
```

---

## 3. Phân trang với query string parameters

```csharp
// Tham số query string có default value; clamp để ngăn page size quá lớn
app.MapGet("/api/items", async (
    ICatalog catalog,
    int page = 1, int pageSize = 20,
    string? category = null, string? type = null,
    string? tag = null, string? context = null,
    CancellationToken ct = default) =>
{
    pageSize = Math.Clamp(pageSize, 1, 100);
    return Results.Ok(await catalog.GetItemsPagedAsync(page, pageSize, category, type, tag, context, ct));
}).WithName("GetItemsPaged").RequireRateLimiting("public-api");
```

---

## 4. Search endpoint với input validation

```csharp
// Validate trước khi query; trả 400 nếu query quá ngắn
app.MapGet("/api/items/search", async (
    ICatalog catalog,
    string? q = null, int max = 20,
    CancellationToken ct = default) =>
{
    if (string.IsNullOrWhiteSpace(q) || q.Trim().Length < 2)
        return Results.BadRequest("Query 'q' must be at least 2 characters.");
    max = Math.Clamp(max, 1, 100);
    return Results.Ok(await catalog.SearchItemsAsync(q.Trim(), max, ct));
}).WithName("SearchItems").RequireRateLimiting("public-api");
```

---

## 5. Route parameter và nullable return

```csharp
// Slug từ route path; trả 404 nếu không tìm thấy
app.MapGet("/api/items/{slug}", async (
    string slug, ICatalog catalog,
    CancellationToken ct) =>
    await catalog.GetItemBySlugAsync(slug, ct) is { } item
        ? Results.Ok(item)
        : Results.NotFound()).WithName("GetItemBySlug").RequireRateLimiting("public-api");
```

---

## 6. So sánh hai resource theo query string

```csharp
// Nhận 2 slug qua query string, trả 404 nếu thiếu một trong hai
app.MapGet("/api/items/compare", async (
    ICatalog catalog,
    string a, string b,
    CancellationToken ct) =>
{
    var (itemA, itemB) = (await catalog.GetItemBySlugAsync(a, ct), await catalog.GetItemBySlugAsync(b, ct));
    if (itemA is null || itemB is null) return Results.NotFound();
    return Results.Ok(new { a = itemA, b = itemB });
}).WithName("CompareItems").RequireRateLimiting("public-api");
```

---

## 7. Endpoint sinh nội dung văn bản động (sitemap, robots)

```csharp
// Sinh sitemap XML động từ danh sách slug indexable trong database
app.MapGet("/sitemap.xml", async (ICatalog catalog, HttpContext ctx, IConfiguration cfg, CancellationToken ct) =>
{
    var slugs = await catalog.GetIndexableSlugsAsync(ct);
    var baseUrl = cfg["PublicBaseUrl"]?.TrimEnd('/')
        ?? $"{ctx.Request.Scheme}://{ctx.Request.Host}";
    ctx.Response.ContentType = "application/xml; charset=utf-8";
    var sb = new System.Text.StringBuilder(512 + slugs.Count * 80);
    sb.AppendLine("""<?xml version="1.0" encoding="UTF-8"?>""");
    sb.AppendLine("""<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">""");
    foreach (var slug in slugs)
        sb.AppendLine($"""  <url><loc>{baseUrl}/items/{slug}</loc><changefreq>weekly</changefreq><priority>0.7</priority></url>""");
    sb.AppendLine("</urlset>");
    await ctx.Response.WriteAsync(sb.ToString(), ct);
}).WithName("Sitemap");
```

---

## 8. PATCH endpoint với handler tách file riêng

```csharp
// Delegate handler sang static class chuyên biệt để giữ Program.cs gọn
app.MapPatch("/admin/items/{slug}", ItemPatchHandler.HandleAsync)
    .WithName("PatchItem");
```

```csharp
// Trong file ItemPatchHandler.cs — static handler nhận slug + body + db
public static class ItemPatchHandler
{
    public record PatchRequest(string? DisplayName, string[]? Tags, string Curator = "api");
    public record PatchResponse(string Slug, string[] UpdatedFields);

    public static async Task<IResult> HandleAsync(
        string slug,
        PatchRequest body,
        NpgsqlDataSource db,
        CancellationToken ct)
    {
        await using var conn = await db.OpenConnectionAsync(ct);
        // ... thực thi logic patch
        return Results.Ok(new PatchResponse(slug, ["displayName"]));
    }
}
```

---

## 9. GUID route constraint

```csharp
// Route constraint :guid — parse và validate tự động; trả 404 nếu không tồn tại
app.MapGet("/admin/jobs/{id:guid}", async (Guid id, NpgsqlDataSource db, CancellationToken ct) =>
{
    await using var conn = await db.OpenConnectionAsync(ct);
    await using var cmd = conn.CreateCommand();
    cmd.CommandText = "SELECT id, status FROM jobs WHERE id = @id";
    cmd.Parameters.AddWithValue("id", id);

    await using var reader = await cmd.ExecuteReaderAsync(ct);
    return await reader.ReadAsync(ct)
        ? Results.Ok(new { Id = reader.GetGuid(0), Status = reader.GetString(1) })
        : Results.NotFound();
}).WithName("GetJob");
```

---

## 10. Record types cho request/response

```csharp
// Khai báo ở cuối Program.cs — record types được dùng bởi minimal API endpoints
record JobTriggerRequest(
    string? Source, string? Mode, string? JobType,
    string? TriggeredBy, string? Reason);

record JobSummary(
    Guid Id, string Source, string Mode, string Status,
    int? RecordsFetched, int? RecordsImported,
    string? ErrorMessage, DateTimeOffset CreatedAt,
    DateTimeOffset? StartedAt, DateTimeOffset? FinishedAt);

record AttributionSource(
    string Name, string Type, string Url,
    string License, string Attribution);

record AttributionResponse(
    IReadOnlyList<AttributionSource> Sources,
    string Disclaimer);
```
