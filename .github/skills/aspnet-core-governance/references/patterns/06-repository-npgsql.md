# Repository Pattern với Npgsql — ASP.NET Core Patterns

> **Khi nào dùng:** theo kiến trúc đang có của project trước. Mặc định của package là controller-service-repository; chỉ dùng Minimal API, DDL trong code hoặc .NET Aspire khi project đích đã theo kiểu đó, hoặc plan đã duyệt chọn nó.

Pattern này mô tả cách viết repository với Npgsql trực tiếp: CRUD, transaction, RETURNING clause, SKIP LOCKED, và optimistic upsert.

---

## 1. Repository với primary constructor injection

```csharp
// Primary constructor (C# 12): inject NpgsqlDataSource — connection pool tự động
public sealed class JobRepository(NpgsqlDataSource db)
{
    public async Task<Guid> EnqueueAsync(
        string source,
        string mode,
        string triggeredBy,
        string? reason,
        CancellationToken ct = default)
    {
        await using var conn = await db.OpenConnectionAsync(ct);
        await using var cmd = conn.CreateCommand();
        cmd.CommandText = """
            INSERT INTO jobs (source, mode, status, triggered_by, trigger_reason)
            VALUES (@source, @mode, 'pending', @triggeredBy, @reason)
            RETURNING id
            """;
        cmd.Parameters.AddWithValue("source", source);
        cmd.Parameters.AddWithValue("mode", mode);
        cmd.Parameters.AddWithValue("triggeredBy", triggeredBy);
        // Nullable parameter: truyền DBNull thay vì null để Npgsql không bị ambiguous
        cmd.Parameters.AddWithValue("reason", (object?)reason ?? DBNull.Value);
        return (Guid)(await cmd.ExecuteScalarAsync(ct)
            ?? throw new InvalidOperationException("Failed to create job."));
    }
}
```

---

## 2. Upsert với ON CONFLICT — idempotent insert

```csharp
// Đảm bảo row tồn tại, cập nhật timestamp nếu đã có
public async Task<long> GetOrCreateDayLogAsync(Guid sessionKey, DateOnly date, CancellationToken ct = default)
{
    await using var conn = await db.OpenConnectionAsync(ct);
    await using var cmd = conn.CreateCommand();
    cmd.CommandText = """
        INSERT INTO planner.day_logs (session_key, log_date)
        VALUES (@key, @date)
        ON CONFLICT (session_key, log_date) DO UPDATE SET updated_at = now()
        RETURNING id
        """;
    cmd.Parameters.AddWithValue("key", sessionKey);
    cmd.Parameters.AddWithValue("date", date);
    return (long)(await cmd.ExecuteScalarAsync(ct))!;
}
```

---

## 3. SELECT ... FOR UPDATE SKIP LOCKED — distributed lease

```csharp
// SKIP LOCKED: bỏ qua row đang bị lock bởi worker khác — tránh race condition
public async Task<Guid?> EnqueueIfNoActiveJobAsync(
    string source, string mode, string triggeredBy, string? reason,
    CancellationToken ct = default)
{
    await using var conn = await db.OpenConnectionAsync(ct);
    await using var tx = await conn.BeginTransactionAsync(ct);

    // Kiểm tra job đang chạy — dùng SKIP LOCKED để không block
    await using (var exists = conn.CreateCommand())
    {
        exists.Transaction = tx;
        exists.CommandText = """
            SELECT id
            FROM jobs
            WHERE status = ANY(@activeStatuses)
            ORDER BY created_at
            LIMIT 1
            FOR UPDATE SKIP LOCKED
            """;
        exists.Parameters.AddWithValue("activeStatuses", new[] { "pending", "running" });

        if (await exists.ExecuteScalarAsync(ct) is Guid)
        {
            await tx.CommitAsync(ct);
            return null; // Job đang chạy — không enqueue thêm
        }
    }

    // Không có job active — tạo job mới trong cùng transaction
    await using var insert = conn.CreateCommand();
    insert.Transaction = tx;
    insert.CommandText = """
        INSERT INTO jobs (source, mode, status, triggered_by, trigger_reason)
        VALUES (@source, @mode, 'pending', @triggeredBy, @reason)
        RETURNING id
        """;
    insert.Parameters.AddWithValue("source", source);
    insert.Parameters.AddWithValue("mode", mode);
    insert.Parameters.AddWithValue("triggeredBy", triggeredBy);
    insert.Parameters.AddWithValue("reason", (object?)reason ?? DBNull.Value);

    var jobId = (Guid)(await insert.ExecuteScalarAsync(ct)
        ?? throw new InvalidOperationException("Failed to create job."));
    await tx.CommitAsync(ct);
    return jobId;
}
```

---

## 4. Transaction với nhiều UPDATE statements

```csharp
// Transaction bao gồm update data + ghi audit log
public async Task<bool> UpdateEligibilityAsync(
    string slug, bool isIndexable, string curator, string? reason,
    NpgsqlDataSource db, CancellationToken ct)
{
    await using var conn = await db.OpenConnectionAsync(ct);

    // Resolve ID — ra ngoài transaction để giảm lock time
    long itemId;
    bool oldValue;
    await using (var cmd = conn.CreateCommand())
    {
        cmd.CommandText = "SELECT id, is_indexable FROM core.items WHERE canonical_slug = @slug";
        cmd.Parameters.AddWithValue("slug", slug);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        if (!await r.ReadAsync(ct)) return false;
        itemId = r.GetInt64(0);
        oldValue = r.GetBoolean(1);
    }

    await using var tx = await conn.BeginTransactionAsync(ct);

    await using (var cmd = conn.CreateCommand())
    {
        cmd.Transaction = tx;
        cmd.CommandText = "UPDATE core.items SET is_indexable = @v WHERE id = @id";
        cmd.Parameters.AddWithValue("v", isIndexable);
        cmd.Parameters.AddWithValue("id", itemId);
        await cmd.ExecuteNonQueryAsync(ct);
    }

    // Audit log trong cùng transaction
    await using (var cmd = conn.CreateCommand())
    {
        cmd.Transaction = tx;
        cmd.CommandText = """
            INSERT INTO admin.audit_log (item_id, field_name, old_value, new_value, curator, reason)
            VALUES (@id, 'is_indexable', @old, @new, @curator, @reason)
            """;
        cmd.Parameters.AddWithValue("id", itemId);
        cmd.Parameters.AddWithValue("old", oldValue.ToString());
        cmd.Parameters.AddWithValue("new", isIndexable.ToString());
        cmd.Parameters.AddWithValue("curator", curator);
        cmd.Parameters.AddWithValue("reason", (object?)reason ?? DBNull.Value);
        await cmd.ExecuteNonQueryAsync(ct);
    }

    await tx.CommitAsync(ct);
    return true;
}
```

---

## 5. Đọc nhiều row vào List với DbDataReader

```csharp
// Đọc kết quả query thành list DTO
public async Task<List<JobSummary>> GetJobsAsync(int limit, CancellationToken ct = default)
{
    limit = Math.Clamp(limit, 1, 100);
    await using var conn = await db.OpenConnectionAsync(ct);
    await using var cmd = conn.CreateCommand();
    cmd.CommandText = """
        SELECT id, source, mode, status, records_fetched, error_message, created_at, finished_at
        FROM jobs
        ORDER BY created_at DESC
        LIMIT @limit
        """;
    cmd.Parameters.AddWithValue("limit", limit);

    var items = new List<JobSummary>();
    await using var reader = await cmd.ExecuteReaderAsync(ct);
    while (await reader.ReadAsync(ct))
    {
        items.Add(new JobSummary(
            reader.GetGuid(0),
            reader.GetString(1),
            reader.GetString(2),
            reader.GetString(3),
            reader.IsDBNull(4) ? null : reader.GetInt32(4),
            reader.IsDBNull(5) ? null : reader.GetString(5),
            reader.GetFieldValue<DateTimeOffset>(6),
            reader.IsDBNull(7) ? null : reader.GetFieldValue<DateTimeOffset>(7)));
    }
    return items;
}
```

---

## 6. Dynamic UPDATE với SET clauses xây dựng runtime

```csharp
// Chỉ UPDATE field nào client gửi — tránh overwrite field không thay đổi
public async Task<bool> UpdateEntryAsync(
    Guid sessionKey, long entryId, UpdateEntryRequest req, CancellationToken ct = default)
{
    await using var conn = await db.OpenConnectionAsync(ct);

    // Verify ownership trước khi update
    await using (var chk = conn.CreateCommand())
    {
        chk.CommandText = """
            SELECT 1 FROM planner.entries e
            JOIN planner.day_logs dl ON dl.id = e.day_log_id
            WHERE e.id = @id AND dl.session_key = @key
            """;
        chk.Parameters.AddWithValue("id", entryId);
        chk.Parameters.AddWithValue("key", sessionKey);
        if (await chk.ExecuteScalarAsync(ct) is null) return false;
    }

    await using var cmd = conn.CreateCommand();
    var setClauses = new List<string>();

    // Chỉ thêm field vào SET nếu client gửi giá trị
    if (req.MealType  is not null) { cmd.Parameters.AddWithValue("mt",  req.MealType);  setClauses.Add("meal_type = @mt"); }
    if (req.ServingId is not null) { cmd.Parameters.AddWithValue("sv",  req.ServingId); setClauses.Add("serving_id = @sv"); }
    if (req.Quantity  is not null) { cmd.Parameters.AddWithValue("qty", req.Quantity);  setClauses.Add("quantity = @qty"); }

    if (setClauses.Count == 0) return true; // Không có gì để update

    cmd.CommandText = $"UPDATE planner.entries SET {string.Join(", ", setClauses)} WHERE id = @id";
    cmd.Parameters.AddWithValue("id", entryId);
    await cmd.ExecuteNonQueryAsync(ct);
    return true;
}
```

---

## 7. DELETE với session ownership check

```csharp
// DELETE kết hợp JOIN để kiểm tra ownership trong một query
public async Task<bool> DeleteEntryAsync(Guid sessionKey, long entryId, CancellationToken ct = default)
{
    await using var conn = await db.OpenConnectionAsync(ct);
    await using var cmd = conn.CreateCommand();
    cmd.CommandText = """
        DELETE FROM planner.entries e
        USING planner.day_logs dl
        WHERE e.day_log_id = dl.id
          AND e.id = @id
          AND dl.session_key = @key
        """;
    cmd.Parameters.AddWithValue("id", entryId);
    cmd.Parameters.AddWithValue("key", sessionKey);
    // Trả về true nếu có row bị delete
    return await cmd.ExecuteNonQueryAsync(ct) > 0;
}
```

---

## 8. INSERT nhiều row trong transaction với vòng lặp

```csharp
// Xóa toàn bộ rồi insert lại — replace-all pattern
if (body.Tags is { } tags)
{
    await using (var cmd = conn.CreateCommand())
    {
        cmd.Transaction = tx;
        cmd.CommandText = "DELETE FROM curation.concern_tags WHERE item_id = @id";
        cmd.Parameters.AddWithValue("id", itemId);
        await cmd.ExecuteNonQueryAsync(ct);
    }

    foreach (var tag in tags)
    {
        await using var cmd = conn.CreateCommand();
        cmd.Transaction = tx;
        cmd.CommandText = """
            INSERT INTO curation.concern_tags (item_id, tag)
            VALUES (@fid, @tag)
            ON CONFLICT DO NOTHING
            """;
        cmd.Parameters.AddWithValue("fid", itemId);
        cmd.Parameters.AddWithValue("tag", tag);
        await cmd.ExecuteNonQueryAsync(ct);
    }
}
```
