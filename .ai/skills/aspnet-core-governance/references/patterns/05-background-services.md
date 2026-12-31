# Background Services — ASP.NET Core Patterns

> **Khi nào dùng:** theo kiến trúc đang có của project trước. Mặc định của package là controller-service-repository; chỉ dùng Minimal API, DDL trong code hoặc .NET Aspire khi project đích đã theo kiểu đó, hoặc plan đã duyệt chọn nó.

Pattern này mô tả cách tạo BackgroundService, polling loop, startup auto-enqueue, và chuyển đổi giữa daemon mode và CLI mode trong cùng một worker project.

---

## 1. BackgroundService với polling loop

```csharp
// Kế thừa BackgroundService — override ExecuteAsync duy nhất
public sealed class JobProcessor(
    JobRepository jobs,
    JobPipeline pipeline,
    IOptions<WorkerOptions> options,
    ILogger<JobProcessor> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        // Đọc config với guard tránh giá trị không hợp lệ
        var pollDelay = TimeSpan.FromSeconds(Math.Max(1, options.Value.PollIntervalSeconds));
        var timeout = TimeSpan.FromMinutes(Math.Max(1, options.Value.JobTimeoutMinutes));

        logger.LogInformation("Job processor started. Poll={PollDelay}", pollDelay);

        // Chạy startup logic trước polling loop
        await EnqueueStartupJobIfEnabledAsync(stoppingToken);

        while (!stoppingToken.IsCancellationRequested)
        {
            // Đánh dấu timeout các job đã chạy quá lâu
            await jobs.MarkTimedOutAsync(timeout, stoppingToken);

            var jobId = await jobs.LeaseNextPendingAsync(stoppingToken);
            if (jobId.HasValue)
            {
                // Xử lý ngay, không delay khi có job
                await pipeline.RunAsync(jobId.Value, stoppingToken);
                continue;
            }

            // Không có job — chờ poll interval rồi kiểm tra lại
            await Task.Delay(pollDelay, stoppingToken);
        }
    }
}
```

---

## 2. Startup auto-enqueue có điều kiện

```csharp
// Chỉ enqueue khi flag bật trong config — tránh chạy không kiểm soát
private async Task EnqueueStartupJobIfEnabledAsync(CancellationToken ct)
{
    var opts = options.Value;
    if (!opts.AutoEnqueueOnStart)
    {
        logger.LogInformation("Auto enqueue on start is disabled.");
        return;
    }

    var source = NormalizeSource(opts.AutoEnqueueSource);
    var jobId = await jobs.EnqueueIfNoActiveJobAsync(
        source, "fresh", "worker-service", opts.AutoEnqueueReason, ct);

    if (jobId.HasValue)
    {
        logger.LogInformation(
            "Auto-enqueued startup job. jobId={JobId}, source={Source}",
            jobId, source);
        return;
    }

    logger.LogInformation("Skipped startup auto-enqueue: active job already exists.");
}
```

---

## 3. Đăng ký hosted service có điều kiện (daemon mode)

```csharp
// Worker project hỗ trợ cả CLI mode và daemon mode từ cùng một binary
if (args.Contains("--daemon", StringComparer.OrdinalIgnoreCase))
    builder.Services.AddHostedService<JobProcessor>();

var host = builder.Build();

// Daemon mode: chạy vòng lặp đến khi bị stop
if (args.Contains("--daemon", StringComparer.OrdinalIgnoreCase))
{
    await host.RunAsync();
    return;
}

// CLI mode: chạy một lần rồi exit
if (args.Contains("--run-job", StringComparer.OrdinalIgnoreCase))
{
    var pipeline = host.Services.GetRequiredService<JobPipeline>();
    await pipeline.RunAsync(Guid.NewGuid());
    return;
}
```

---

## 4. Normalize enum-like string input an toàn

```csharp
// Validate giá trị enum-like từ config thay vì parse thẳng
private static string NormalizeSource(string? source)
{
    if (string.IsNullOrWhiteSpace(source)) return "all";

    if (source.Equals("all",  StringComparison.OrdinalIgnoreCase)) return "all";
    if (source.Equals("usda", StringComparison.OrdinalIgnoreCase)) return "usda";
    if (source.Equals("off",  StringComparison.OrdinalIgnoreCase)) return "off";

    throw new InvalidOperationException(
        "WorkerOptions:AutoEnqueueSource must be all, usda, or off.");
}
```

---

## 5. Khởi tạo schema trước khi host chạy

```csharp
var host = builder.Build();
var logger = host.Services.GetRequiredService<ILogger<Program>>();

// Chạy toàn bộ initializer chain trước khi daemon bắt đầu xử lý job
await InitializeSchemasAsync(host.Services, logger);

if (args.Contains("--daemon", StringComparer.OrdinalIgnoreCase))
{
    await host.RunAsync();
    return;
}

// ────────────────────────────────────────────────────────────
static async Task InitializeSchemasAsync(IServiceProvider services, ILogger logger)
{
    logger.LogInformation("Initializing schemas for worker...");
    await services.GetRequiredService<DatabaseInitializer>().InitializeAsync();
    await services.GetRequiredService<CoreSchemaInitializer>().InitializeAsync();
    await services.GetRequiredService<CurationSchemaInitializer>().InitializeAsync();
    await services.GetRequiredService<AdminSchemaInitializer>().InitializeAsync();
}
```

---

## 6. CLI argument parsing thủ công cho worker

```csharp
// Parse CLI args và đưa vào IConfiguration qua AddInMemoryCollection
var cliOverrides = new Dictionary<string, string?>();
if (GetArg(args, "--max-records") is { } maxRecords)
    cliOverrides["WorkerOptions:MaxRecords"] = maxRecords;
if (GetArg(args, "--filter-mode") is { } filterMode)
    cliOverrides["WorkerOptions:FilterMode"] = filterMode;
if (args.Contains("--use-search-api", StringComparer.OrdinalIgnoreCase))
    cliOverrides["WorkerOptions:UseSearchApi"] = "true";

if (cliOverrides.Count > 0)
    builder.Configuration.AddInMemoryCollection(cliOverrides);

// Hàm helper parse argument value từ args array
static string? GetArg(string[] args, string name)
{
    var idx = Array.FindIndex(args, a => a.Equals(name, StringComparison.OrdinalIgnoreCase));
    return idx >= 0 && idx + 1 < args.Length ? args[idx + 1] : null;
}
```

---

## 7. Configuration builder chain cho worker host

```csharp
// Worker dùng Host.CreateApplicationBuilder, không phải WebApplication.CreateBuilder
var builder = Host.CreateApplicationBuilder(args);

// Load config theo thứ tự: file → environment → CLI overrides
builder.Configuration
    .AddJsonFile(Path.Combine(AppContext.BaseDirectory, "appsettings.json"), optional: true)
    .AddJsonFile(
        Path.Combine(AppContext.BaseDirectory, $"appsettings.{builder.Environment.EnvironmentName}.json"),
        optional: true)
    .AddEnvironmentVariables();

// CLI overrides thêm vào sau cùng — win over mọi source khác
if (cliOverrides.Count > 0)
    builder.Configuration.AddInMemoryCollection(cliOverrides);
```

---

## 8. Connection string validation trước khi build host

```csharp
// Fail fast nếu không có connection string — không để service chạy với config thiếu
var connStr = builder.Configuration.GetConnectionString("app-db");
if (string.IsNullOrWhiteSpace(connStr))
{
    throw new InvalidOperationException(
        "Connection string 'app-db' not found. " +
        "Set ConnectionStrings__app-db in appsettings or environment.");
}
```
