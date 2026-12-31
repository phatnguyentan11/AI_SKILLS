# Dependency Injection — ASP.NET Core Patterns

> **Khi nào dùng:** theo kiến trúc đang có của project trước. Mặc định của package là controller-service-repository; chỉ dùng Minimal API, DDL trong code hoặc .NET Aspire khi project đích đã theo kiểu đó, hoặc plan đã duyệt chọn nó.

Pattern này mô tả cách đăng ký service, dùng extension method, chọn implementation theo cấu hình, và inject qua constructor hoặc tham số endpoint.

---

## 1. Extension method tập trung đăng ký service

```csharp
// ServiceCollectionExtensions.cs — gom toàn bộ đăng ký vào một chỗ
public static class ServiceCollectionExtensions
{
    public static IServiceCollection AddCoreServices(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        var connStr = configuration.GetConnectionString("app-db");

        // Đăng ký implementation khác nhau tùy theo môi trường
        if (!string.IsNullOrWhiteSpace(connStr))
        {
            services.AddNpgsqlDataSource(connStr);
            services.AddScoped<ICatalog, PostgresCatalog>();
        }
        else
        {
            // Fallback in-memory khi không có connection string
            services.AddSingleton<ICatalog, InMemoryCatalog>();
        }

        return services;
    }
}
```

---

## 2. Gọi extension method trong Program.cs

```csharp
// Program.cs — gọi extension method thay vì đăng ký từng service
var builder = WebApplication.CreateBuilder(args);

builder.Services.AddCoreServices(builder.Configuration);
```

---

## 3. Đăng ký nhiều lifetime khác nhau

```csharp
// Singleton: một instance cho toàn bộ app — dùng cho stateful repository
builder.Services.AddSingleton<PlannerRepository>();

// Transient: tạo mới mỗi lần resolve — dùng cho initializer chỉ chạy một lần
builder.Services.AddTransient<DatabaseInitializer>();
builder.Services.AddTransient<CoreSchemaInitializer>();
builder.Services.AddTransient<CurationSchemaInitializer>();
builder.Services.AddTransient<AdminSchemaInitializer>();

// HttpClient typed — timeout và User-Agent cấu hình tập trung
builder.Services.AddHttpClient<ExternalCrawler>(client =>
{
    client.Timeout = TimeSpan.FromHours(2);
    client.DefaultRequestHeaders.UserAgent.ParseAdd("AppCrawler/1.0");
});
```

---

## 4. Primary constructor injection

```csharp
// Primary constructor (C# 12): gọn hơn, compiler tự tạo field
public sealed class CrawlJobRepository(NpgsqlDataSource db)
{
    public async Task<Guid> EnqueueAsync(string source, string mode, CancellationToken ct = default)
    {
        await using var conn = await db.OpenConnectionAsync(ct);
        // ...
    }
}
```

---

## 5. Constructor injection thông thường

```csharp
// Constructor injection cổ điển — dùng khi cần gán field explicit
public sealed class PostgresCatalog : ICatalog
{
    private readonly NpgsqlDataSource _db;
    private readonly ILogger<PostgresCatalog> _logger;

    public PostgresCatalog(NpgsqlDataSource db, ILogger<PostgresCatalog> logger)
    {
        _db = db;
        _logger = logger;
    }
}
```

---

## 6. Inject optional service bằng GetService

```csharp
// Middleware inject NpgsqlDataSource — không bắt buộc phải tồn tại
public SearchAnalyticsMiddleware(
    RequestDelegate next,
    IServiceProvider services,
    ILogger<SearchAnalyticsMiddleware> logger)
{
    _next = next;
    // GetService trả null thay vì throw nếu service chưa đăng ký
    _db = services.GetService<NpgsqlDataSource>();
    _logger = logger;
}
```

---

## 7. Inject IOptions để đọc cấu hình typed

```csharp
// Đăng ký options section
builder.Services.Configure<CrawlOptions>(builder.Configuration.GetSection("CrawlOptions"));

// Inject vào constructor
public sealed class CrawlJobProcessor(
    CrawlJobRepository jobs,
    CrawlPipeline pipeline,
    IOptions<CrawlOptions> options,
    ILogger<CrawlJobProcessor> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        // Đọc giá trị từ options; dùng Math.Max để bảo vệ khỏi config không hợp lệ
        var pollDelay = TimeSpan.FromSeconds(Math.Max(1, options.Value.PollIntervalSeconds));
    }
}
```

---

## 8. Inject thẳng vào minimal API endpoint

```csharp
// ASP.NET Core tự resolve tham số từ DI container
app.MapGet("/api/items", async (
    ICatalog catalog,          // resolve từ DI
    IConfiguration cfg,        // resolve từ DI
    CancellationToken ct) =>
{
    var items = await catalog.GetItemsAsync(ct);
    return Results.Ok(items);
});
```

---

## 9. Chạy initializer sau Build()

```csharp
var app = builder.Build();

// Resolve service và chạy async initialization trước khi xử lý request
await using (var scope = app.Services.CreateAsyncScope())
{
    var init = scope.ServiceProvider.GetRequiredService<DatabaseInitializer>();
    await init.InitializeAsync();
}
```

---

## 10. Gọi initializer theo chuỗi từ IServiceProvider

```csharp
// Trong một hàm helper — resolve lần lượt và init theo thứ tự dependency
static async Task InitializeSchemasAsync(IServiceProvider services, ILogger logger)
{
    logger.LogInformation("Initializing schemas...");
    await services.GetRequiredService<DatabaseInitializer>().InitializeAsync();
    await services.GetRequiredService<CoreSchemaInitializer>().InitializeAsync();
    await services.GetRequiredService<CurationSchemaInitializer>().InitializeAsync();
    await services.GetRequiredService<AdminSchemaInitializer>().InitializeAsync();
}
```
