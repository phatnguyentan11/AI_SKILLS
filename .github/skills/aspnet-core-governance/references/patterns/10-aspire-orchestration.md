# .NET Aspire Orchestration — ASP.NET Core Patterns

> **Khi nào dùng:** theo kiến trúc đang có của project trước. Mặc định của package là controller-service-repository; chỉ dùng Minimal API, DDL trong code hoặc .NET Aspire khi project đích đã theo kiểu đó, hoặc plan đã duyệt chọn nó.

Pattern này mô tả cách dùng .NET Aspire AppHost để orchestrate nhiều service: dependency ordering, health check, environment injection, và frontend integration.

---

## 1. Khởi tạo DistributedApplication builder

```csharp
// AppHost chỉ chứa orchestration — không chứa business logic
var builder = DistributedApplication.CreateBuilder(args);
```

---

## 2. Đăng ký connection string dùng chung

```csharp
// AddConnectionString: inject cùng connection string vào nhiều project
var appDb = builder.AddConnectionString("app-db");
```

---

## 3. Setup job chạy một lần trước khi service chính khởi động

```csharp
// Worker chạy --init-db: tạo schema rồi exit — WaitForCompletion đảm bảo thứ tự
var databaseSetup = builder.AddProject<Projects.App_Worker>("db-setup")
    .WithReference(appDb)
    .WithArgs("--ensure-database", "--init-db");
```

---

## 4. API project với health check và dependency ordering

```csharp
// API chỉ khởi động sau khi databaseSetup hoàn thành
var api = builder.AddProject<Projects.App_Api>("app-api")
    .WithReference(appDb)
    .WaitForCompletion(databaseSetup)
    .WithHttpHealthCheck("/health");
```

---

## 5. Worker daemon với environment variable override

```csharp
// Worker daemon chạy liên tục — environment variable override config
builder.AddProject<Projects.App_Worker>("app-worker")
    .WithReference(appDb)
    .WithEnvironment("WorkerOptions__AutoEnqueueOnStart", "false")
    .WaitForCompletion(databaseSetup)
    .WithArgs("--daemon");
```

---

## 6. Frontend Vite app integration

```csharp
// AddViteApp: tích hợp Vite dev server vào Aspire dashboard
builder.AddViteApp("public-web", "../../frontend/public-web")
    .WithNpm(install: true, installCommand: "install")
    .WithReference(api)
    .WaitForCompletion(databaseSetup)
    .WaitFor(api)
    .WithUrlForEndpoint("http", url =>
    {
        url.DisplayText = "Public Web";
    })
    .WithUrlForEndpoint("http", _ => new() { Url = "/admin", DisplayText = "Web Admin" })
    .WithExternalHttpEndpoints();
```

---

## 7. Build và run

```csharp
// Build và start toàn bộ orchestration graph
builder.Build().Run();
```

---

## 8. Tổng hợp AppHost hoàn chỉnh

```csharp
// Program.cs của AppHost — toàn bộ orchestration trong một file
var builder = DistributedApplication.CreateBuilder(args);

// 1. Shared connection string
var appDb = builder.AddConnectionString("app-db");

// 2. One-shot database setup — phải hoàn thành trước khi các service khác start
var databaseSetup = builder.AddProject<Projects.App_Worker>("db-setup")
    .WithReference(appDb)
    .WithArgs("--ensure-database", "--init-db");

// 3. API — wait for schema, expose health check
var api = builder.AddProject<Projects.App_Api>("app-api")
    .WithReference(appDb)
    .WaitForCompletion(databaseSetup)
    .WithHttpHealthCheck("/health");

// 4. Background worker — disable auto-enqueue khi chạy dưới Aspire
builder.AddProject<Projects.App_Worker>("app-worker")
    .WithReference(appDb)
    .WithEnvironment("WorkerOptions__AutoEnqueueOnStart", "false")
    .WaitForCompletion(databaseSetup)
    .WithArgs("--daemon");

// 5. Frontend — wait for API để proxy đúng base URL
builder.AddViteApp("public-web", "../../frontend/public-web")
    .WithNpm(install: true, installCommand: "install")
    .WithReference(api)
    .WaitForCompletion(databaseSetup)
    .WaitFor(api)
    .WithUrlForEndpoint("http", url => { url.DisplayText = "Public Web"; })
    .WithExternalHttpEndpoints();

builder.Build().Run();
```
