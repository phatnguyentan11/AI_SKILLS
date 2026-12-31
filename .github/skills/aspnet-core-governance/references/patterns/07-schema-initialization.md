# Schema Initialization — ASP.NET Core Patterns

> **Khi nào dùng:** theo kiến trúc đang có của project trước. Mặc định của package là controller-service-repository; chỉ dùng Minimal API, DDL trong code hoặc .NET Aspire khi project đích đã theo kiểu đó, hoặc plan đã duyệt chọn nó.

Pattern này mô tả cách viết database initializer idempotent thay thế EF Core migrations: tạo schema, table, index bằng DDL thuần, tách thành nhiều class theo layer.

---

## 1. Initializer class cơ bản

```csharp
// Mỗi initializer chịu trách nhiệm một schema — sealed, inject qua DI
public sealed class DatabaseInitializer
{
    private readonly NpgsqlDataSource _db;
    private readonly ILogger<DatabaseInitializer> _logger;

    public DatabaseInitializer(NpgsqlDataSource db, ILogger<DatabaseInitializer> logger)
    {
        _db = db;
        _logger = logger;
    }

    public async Task InitializeAsync(CancellationToken ct = default)
    {
        _logger.LogInformation("Initializing raw schema...");

        await using var conn = await _db.OpenConnectionAsync(ct);
        await using var cmd = conn.CreateCommand();
        cmd.CommandText = SchemaScript;
        await cmd.ExecuteNonQueryAsync(ct);

        _logger.LogInformation("Raw schema ready.");
    }

    // DDL là constant string — idempotent (IF NOT EXISTS) nên an toàn khi chạy lại
    private const string SchemaScript = """
        CREATE SCHEMA IF NOT EXISTS raw;

        CREATE TABLE IF NOT EXISTS raw.import_batches (
            id            uuid         PRIMARY KEY DEFAULT gen_random_uuid(),
            source_type   text         NOT NULL,
            file_name     text         NOT NULL,
            file_path     text         NOT NULL,
            record_count  int          NOT NULL DEFAULT 0,
            imported_at   timestamptz  NOT NULL,
            status        text         NOT NULL DEFAULT 'Pending',
            error_message text
        );

        CREATE TABLE IF NOT EXISTS raw.source_records (
            id          uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
            batch_id    uuid        NOT NULL REFERENCES raw.import_batches(id) ON DELETE RESTRICT,
            record_id   text        NOT NULL,
            payload     jsonb       NOT NULL,
            created_at  timestamptz NOT NULL DEFAULT now()
        );

        CREATE UNIQUE INDEX IF NOT EXISTS ix_source_records_record_id
            ON raw.source_records(record_id);
        """;
}
```

---

## 2. Core schema với foreign key và composite unique constraint

```csharp
// Schema tầng core: sử dụng uuid PK, composite UNIQUE, conditional index
private const string SchemaScript = """
    CREATE SCHEMA IF NOT EXISTS core;

    CREATE TABLE IF NOT EXISTS core.items (
        id                  uuid            PRIMARY KEY DEFAULT gen_random_uuid(),
        item_type           text            NOT NULL,
        display_name        text            NOT NULL,
        canonical_slug      text            NOT NULL,
        is_indexable        bool            NOT NULL DEFAULT false,
        answer_completeness numeric         NOT NULL DEFAULT 0,
        created_at          timestamptz     NOT NULL DEFAULT now(),
        updated_at          timestamptz     NOT NULL DEFAULT now(),
        CONSTRAINT uq_items_slug UNIQUE (canonical_slug)
    );

    CREATE INDEX IF NOT EXISTS ix_items_item_type    ON core.items (item_type);
    CREATE INDEX IF NOT EXISTS ix_items_is_indexable ON core.items (is_indexable);

    CREATE TABLE IF NOT EXISTS core.item_nutrients (
        id          uuid    PRIMARY KEY DEFAULT gen_random_uuid(),
        item_id     uuid    NOT NULL REFERENCES core.items(id) ON DELETE CASCADE,
        nutrient_id text    NOT NULL,
        amount      numeric NULL,
        unit        text    NOT NULL,
        basis       text    NOT NULL,
        is_missing  bool    NOT NULL DEFAULT false,
        CONSTRAINT uq_item_nutrient_basis UNIQUE (item_id, nutrient_id, basis)
    );

    CREATE INDEX IF NOT EXISTS ix_item_nutrients_item_id ON core.item_nutrients (item_id);

    CREATE TABLE IF NOT EXISTS core.item_images (
        id               BIGSERIAL    PRIMARY KEY,
        item_id          UUID         NOT NULL REFERENCES core.items(id) ON DELETE CASCADE,
        kind             TEXT         NOT NULL,
        url              TEXT         NOT NULL,
        is_approved      BOOLEAN,
        is_primary       BOOLEAN      NOT NULL DEFAULT FALSE,
        created_at       TIMESTAMPTZ  NOT NULL DEFAULT now(),
        source_image_key TEXT         NOT NULL DEFAULT '',
        CONSTRAINT uq_item_images_kind_source UNIQUE (item_id, kind, source_image_key)
    );

    -- Index cho review queue — partial index chỉ trên row chưa review
    CREATE INDEX IF NOT EXISTS ix_item_images_review_queue
        ON core.item_images (is_approved) WHERE is_approved IS NULL;
    """;
```

---

## 3. Admin schema tách thành nhiều DDL blocks

```csharp
// Tách từng bảng thành command riêng để dễ debug khi lỗi
public async Task InitializeAsync(CancellationToken ct = default)
{
    _logger.LogInformation("Initializing admin schema...");

    await using var conn = await _db.OpenConnectionAsync(ct);

    await using (var cmd = conn.CreateCommand())
    {
        cmd.CommandText = "CREATE SCHEMA IF NOT EXISTS admin";
        await cmd.ExecuteNonQueryAsync(ct);
    }

    await using (var cmd = conn.CreateCommand())
    {
        cmd.CommandText = """
            CREATE TABLE IF NOT EXISTS admin.audit_log (
                id          BIGSERIAL    PRIMARY KEY,
                item_id     BIGINT       NOT NULL,
                field_name  TEXT         NOT NULL,
                old_value   TEXT,
                new_value   TEXT,
                curator     TEXT         NOT NULL DEFAULT 'api',
                reason      TEXT,
                created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
            );

            CREATE INDEX IF NOT EXISTS ix_audit_log_item
                ON admin.audit_log (item_id, created_at DESC);

            CREATE TABLE IF NOT EXISTS admin.search_log (
                id           BIGSERIAL    PRIMARY KEY,
                query_norm   TEXT         NOT NULL,
                had_results  BOOLEAN      NOT NULL,
                result_count INT          NOT NULL DEFAULT 0,
                logged_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
            );

            CREATE INDEX IF NOT EXISTS ix_search_log_query
                ON admin.search_log (query_norm, logged_at DESC);
            """;
        await cmd.ExecuteNonQueryAsync(ct);
    }

    _logger.LogInformation("Admin schema initialized.");
}
```

---

## 4. Curation schema với tsvector full-text search

```csharp
// Tách DDL thành mảng block — chạy lần lượt để tránh dependency order issue
private static readonly string[] SchemaBlocks =
[
    // Extension — phải chạy trước config
    "CREATE EXTENSION IF NOT EXISTS unaccent;",

    // Text search config — dùng DO block để idempotent
    """
    DO $$
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM pg_ts_config WHERE cfgname = 'vi_unaccent') THEN
            EXECUTE 'CREATE TEXT SEARCH CONFIGURATION vi_unaccent (COPY = simple)';
            EXECUTE '
                ALTER TEXT SEARCH CONFIGURATION vi_unaccent
                ALTER MAPPING FOR hword, hword_part, word
                WITH unaccent, simple';
        END IF;
    END
    $$;
    """,

    // Schema và bảng curation
    """
    CREATE SCHEMA IF NOT EXISTS curation;

    CREATE TABLE IF NOT EXISTS curation.item_aliases (
        id          uuid            PRIMARY KEY DEFAULT gen_random_uuid(),
        item_id     uuid            NOT NULL REFERENCES core.items(id) ON DELETE CASCADE,
        alias       text            NOT NULL,
        locale      text            NOT NULL DEFAULT 'vi',
        created_by  text            NOT NULL DEFAULT 'etl',
        created_at  timestamptz     NOT NULL DEFAULT now(),
        CONSTRAINT uq_alias UNIQUE (item_id, alias)
    );

    CREATE TABLE IF NOT EXISTS curation.concern_tags (
        item_id     uuid    NOT NULL REFERENCES core.items(id) ON DELETE CASCADE,
        tag         text    NOT NULL,
        source      text    NOT NULL DEFAULT 'computed',
        PRIMARY KEY (item_id, tag)
    );
    """,
];

public async Task InitializeAsync(CancellationToken ct = default)
{
    await using var conn = await _db.OpenConnectionAsync(ct);
    foreach (var block in SchemaBlocks)
    {
        await using var cmd = conn.CreateCommand();
        cmd.CommandText = block;
        await cmd.ExecuteNonQueryAsync(ct);
    }
}
```

---

## 5. Primary constructor cho initializer ngắn gọn

```csharp
// Primary constructor (C# 12) — phù hợp với initializer chỉ cần 2 dependency
public sealed class CurationSchemaInitializer(NpgsqlDataSource db, ILogger<CurationSchemaInitializer> logger)
{
    public async Task InitializeAsync(CancellationToken ct = default)
    {
        logger.LogInformation("Initializing curation schema...");

        await using var conn = await db.OpenConnectionAsync(ct);
        foreach (var block in SchemaBlocks)
        {
            await using var cmd = conn.CreateCommand();
            cmd.CommandText = block;
            await cmd.ExecuteNonQueryAsync(ct);
        }

        logger.LogInformation("Curation schema ready.");
    }

    private static readonly string[] SchemaBlocks = [ /* ... DDL blocks */ ];
}
```

---

## 6. Chạy initializer chain theo thứ tự dependency

```csharp
// Thứ tự quan trọng: raw → core → curation → admin (foreign key dependency)
static async Task InitializeSchemasAsync(IServiceProvider services, ILogger logger)
{
    logger.LogInformation("Initializing all schemas...");
    await services.GetRequiredService<DatabaseInitializer>().InitializeAsync();
    await services.GetRequiredService<CoreSchemaInitializer>().InitializeAsync();
    await services.GetRequiredService<CurationSchemaInitializer>().InitializeAsync();
    await services.GetRequiredService<AdminSchemaInitializer>().InitializeAsync();
    logger.LogInformation("All schemas ready.");
}
```

---

## 7. Đảm bảo database tồn tại trước khi connect

```csharp
// Tạo database nếu chưa tồn tại — kết nối tới postgres default database
static async Task EnsureDatabaseAsync(string appConnStr)
{
    var builder = new NpgsqlConnectionStringBuilder(appConnStr);
    var dbName = builder.Database ?? throw new InvalidOperationException("Database name missing.");
    builder.Database = "postgres"; // Kết nối đến postgres để tạo DB

    await using var conn = new NpgsqlConnection(builder.ToString());
    await conn.OpenAsync();
    await using var cmd = conn.CreateCommand();
    cmd.CommandText = $"SELECT 1 FROM pg_database WHERE datname = @name";
    cmd.Parameters.AddWithValue("name", dbName);
    if (await cmd.ExecuteScalarAsync() is null)
    {
        cmd.CommandText = $"CREATE DATABASE \"{dbName}\"";
        cmd.Parameters.Clear();
        await cmd.ExecuteNonQueryAsync();
    }
}
```
