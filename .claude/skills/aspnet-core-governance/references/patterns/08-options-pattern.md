# Options Pattern — ASP.NET Core Patterns

> **Khi nào dùng:** theo kiến trúc đang có của project trước. Mặc định của package là controller-service-repository; chỉ dùng Minimal API, DDL trong code hoặc .NET Aspire khi project đích đã theo kiểu đó, hoặc plan đã duyệt chọn nó.

Pattern này mô tả cách dùng strongly-typed configuration với IOptions<T>, POCO classes, section binding, environment override, và CLI override.

---

## 1. POCO configuration class

```csharp
// Sealed POCO — property với default value để không bao giờ null
public sealed class CrawlOptions
{
    // Default value bảo vệ app khi config thiếu key
    public string RawDataRoot { get; set; } = "data/raw";
    public int PollIntervalSeconds { get; set; } = 10;
    public int JobTimeoutMinutes { get; set; } = 30;
    public bool AutoEnqueueOnStart { get; set; } = false;
    public string AutoEnqueueSource { get; set; } = "all";
    public string AutoEnqueueReason { get; set; } = "service-start";

    // Nested options — section binding tự động theo tên property
    public UsdaCrawlOptions Usda { get; set; } = new();
    public OffCrawlOptions Off { get; set; } = new();
}

public sealed class UsdaCrawlOptions
{
    // Array binding: CrawlOptions:Usda:DataTypes:0, :1, ...
    public string[] DataTypes { get; set; } = ["foundation", "srLegacy", "branded"];
    public string DownloadUrl { get; set; } = "https://fdc.nal.usda.gov/fdc-datasets/food.zip";
    public string Release { get; set; } = "2026-04";
    public int KeepArtifacts { get; set; } = 3;
}

public sealed class OffCrawlOptions
{
    public string FullJsonlGzipUrl { get; set; } =
        "https://static.openfoodfacts.org/data/openfoodfacts-products.jsonl.gz";
    public string FilterMode { get; set; } = "All";
    public bool UseSearchApi { get; set; }
    public int SearchPageSize { get; set; } = 100;
    public int MaxSearchPages { get; set; } = 10;
    public int KeepArtifacts { get; set; } = 3;
    public int? MaxRecords { get; set; }
    public int? MaxScanRows { get; set; }
}
```

---

## 2. Bind configuration section

```csharp
// Bind section "CrawlOptions" vào POCO — tên section phải khớp
builder.Services.Configure<CrawlOptions>(builder.Configuration.GetSection("CrawlOptions"));
```

---

## 3. appsettings.json

```json
{
  "CrawlOptions": {
    "PollIntervalSeconds": 10,
    "JobTimeoutMinutes": 30,
    "AutoEnqueueOnStart": false,
    "AutoEnqueueSource": "all",
    "Usda": {
      "DataTypes": ["foundation", "srLegacy"],
      "Release": "2026-04"
    },
    "Off": {
      "FilterMode": "All",
      "MaxRecords": null
    }
  }
}
```

---

## 4. appsettings.Development.json — override cho local

```json
{
  "ConnectionStrings": {
    "app-db": "Host=localhost;Port=5432;Database=myapp;Username=postgres;Password=dev-password"
  },
  "AdminApiKey": "dev-admin-key-change-in-prod",
  "PublicBaseUrl": "http://localhost:5000"
}
```

---

## 5. Environment variable override

```bash
# Environment variable dùng __ thay thế : để nest
# CrawlOptions:Off:MaxRecords → CrawlOptions__Off__MaxRecords
export CrawlOptions__Off__MaxRecords=1000
export CrawlOptions__AutoEnqueueOnStart=false

# AppHost truyền environment variable vào child project
builder.AddProject<Projects.App_Worker>("worker")
    .WithEnvironment("CrawlOptions__AutoEnqueueOnStart", "false");
```

---

## 6. CLI override bằng AddInMemoryCollection

```csharp
// Parse CLI args và inject vào IConfiguration — win over appsettings
var cliOverrides = new Dictionary<string, string?>();

if (GetArg(args, "--usda-data-types") is { } usdaDataTypes)
{
    var selected = usdaDataTypes.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
    for (var i = 0; i < selected.Length; i++)
        cliOverrides[$"CrawlOptions:Usda:DataTypes:{i}"] = selected[i];
}

if (GetArg(args, "--off-max-records") is { } maxRecords)
    cliOverrides["CrawlOptions:Off:MaxRecords"] = maxRecords;

if (args.Contains("--off-use-search-api", StringComparer.OrdinalIgnoreCase))
    cliOverrides["CrawlOptions:Off:UseSearchApi"] = "true";

// AddInMemoryCollection PHẢI gọi sau AddJsonFile và AddEnvironmentVariables
if (cliOverrides.Count > 0)
    builder.Configuration.AddInMemoryCollection(cliOverrides);
```

---

## 7. Inject và đọc IOptions trong service

```csharp
// Inject IOptions<T> — không phải IOptionsSnapshot hay IOptionsMonitor
public sealed class CrawlJobProcessor(
    JobRepository jobs,
    JobPipeline pipeline,
    IOptions<CrawlOptions> options,
    ILogger<CrawlJobProcessor> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        // options.Value snapshot tại thời điểm đầu tiên — không thay đổi trong runtime
        var pollDelay = TimeSpan.FromSeconds(Math.Max(1, options.Value.PollIntervalSeconds));
        var timeout = TimeSpan.FromMinutes(Math.Max(1, options.Value.JobTimeoutMinutes));
        var autoEnqueue = options.Value.AutoEnqueueOnStart;
        var source = options.Value.AutoEnqueueSource;
    }
}
```

---

## 8. Đọc IConfiguration trực tiếp trong endpoint

```csharp
// Dùng IConfiguration thay vì IOptions khi cần đọc string key đơn giản
app.MapGet("/sitemap.xml", async (HttpContext ctx, IConfiguration cfg, CancellationToken ct) =>
{
    // GetConnectionString là shorthand cho Configuration["ConnectionStrings:key"]
    var baseUrl = cfg["PublicBaseUrl"]?.TrimEnd('/')
        ?? $"{ctx.Request.Scheme}://{ctx.Request.Host}";
    // ...
});

// Đọc AdminApiKey trong middleware inline
var expectedKey = ctx.RequestServices
    .GetRequiredService<IConfiguration>()["AdminApiKey"];
```

---

## 9. Configuration chain priority (thấp → cao)

```csharp
// Thứ tự: appsettings.json < appsettings.{env}.json < environment variables < CLI overrides
builder.Configuration
    .AddJsonFile(Path.Combine(AppContext.BaseDirectory, "appsettings.json"), optional: true)
    .AddJsonFile(
        Path.Combine(AppContext.BaseDirectory, $"appsettings.{builder.Environment.EnvironmentName}.json"),
        optional: true)
    .AddEnvironmentVariables();     // override appsettings
// CLI overrides thêm sau cùng qua AddInMemoryCollection — priority cao nhất
```
