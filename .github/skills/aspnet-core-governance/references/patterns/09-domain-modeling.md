# Domain Modeling với Records — ASP.NET Core Patterns

> **Khi nào dùng:** theo kiến trúc đang có của project trước. Mặc định của package là controller-service-repository; chỉ dùng Minimal API, DDL trong code hoặc .NET Aspire khi project đích đã theo kiểu đó, hoặc plan đã duyệt chọn nó.

Pattern này mô tả cách xây dựng domain model bằng `record`, `sealed record`, enum, và interface trong C# — immutable, expressive, và dễ serialize.

---

## 1. Value object với sealed record

```csharp
// Sealed record: immutable, equality theo value, không subclass được
public sealed record SourceMetadata(
    SourceType SourceType,
    string SourceName,
    string? SourceUrl,
    string? SourceRecordId,
    DateOnly? SourceUpdatedAt,
    string License,
    string Attribution,
    DataConfidence Confidence);

public sealed record NutrientValue(
    string NutrientId,
    string DisplayName,
    decimal? Amount,
    string Unit,
    ServingBasis Basis,
    bool IsMissing,
    SourceType SourceType,
    DataConfidence Confidence);
```

---

## 2. Aggregate root record

```csharp
// Aggregate root: tổng hợp tất cả value object — nullable default cho optional fields
public sealed record DomainItem(
    string Id,
    ItemType Type,
    string DisplayName,
    string? DisplayNameOriginal,
    string? Brand,
    string Category,
    SourceMetadata Source,
    IReadOnlyList<NutrientValue> Nutrients,
    IReadOnlyList<ServingOption> Servings,
    ItemSummary Summary,
    SeoMetadata Seo,
    IReadOnlyList<string> ConcernTags,
    IReadOnlyList<string> EatingContexts,
    IReadOnlyList<string> MissingFields,
    // Optional fields với default value để backward compat
    ImagePolicyStatus ImagePolicyStatus = ImagePolicyStatus.Unavailable,
    PublicImageAsset? PrimaryImage = null,
    IReadOnlyList<PublicImageAsset>? GalleryImages = null);
```

---

## 3. Enums domain

```csharp
// Enum đặt tên rõ ràng, dùng PascalCase theo C# convention
public enum ItemType { Food, Product, Dish }

public enum DataConfidence { High, Medium, Low, Unknown }

public enum ServingBasis { Per100g, Per100ml, PerServing }

public enum WarningLevel { None, Consider, Limit, InsufficientData }

public enum QualityFlagCode
{
    MissingEnergy,
    MissingSugar,
    MissingSodiumOrSalt,
    MissingServingSize,
    SuspiciousNutrientValue,
    NotEnoughDataForScore
}

public enum ScoreStatus { NotEnoughData, Computed, Estimated }

public enum ScoreGrade { Unknown, A, B, C, D, E }

public enum ImageKind { Front, Nutrition, Ingredients, Packaging, Dish, Fallback }

public enum ImagePolicyStatus { Displayable, AttributionRequired, NeedsReview, Unavailable }
```

---

## 4. Static readonly dictionary / catalog

```csharp
// Static catalog: định nghĩa tất cả nutrient hợp lệ — readonly để không bị mutate
public sealed record NutrientDefinition(
    string Id,
    string DisplayNameVi,
    string DefaultUnit,
    bool RequiredForPublicAnswer,
    IReadOnlyList<string> SourceAliases);

public static class NutrientDictionary
{
    public static readonly IReadOnlyList<NutrientDefinition> RequiredForMvp =
    [
        new("energyKcal", "Calories", "kcal", true, ["energy-kcal_100g", "Energy"]),
        new("protein",    "Protein",  "g",    true, ["proteins_100g",    "Protein"]),
        new("sugar",      "Sugars",   "g",    true, ["sugars_100g",      "Sugars"]),
        new("sodium",     "Sodium",   "mg",   true, ["sodium_100g",      "Sodium"]),
        new("saltEquivalent", "Salt equivalent", "g", true, ["salt_100g"]),
        new("fat",         "Fat",          "g", false, ["fat_100g"]),
        new("saturatedFat","Saturated fat","g", false, ["saturated-fat_100g"]),
        new("carbohydrate","Carbohydrates","g", false, ["carbohydrates_100g"]),
        new("fiber",       "Fiber",        "g", false, ["fiber_100g"]),
    ];

    // Lookup an toàn — trả null thay vì throw
    public static NutrientDefinition? Find(string id) =>
        RequiredForMvp.FirstOrDefault(item =>
            string.Equals(item.Id, id, StringComparison.OrdinalIgnoreCase));
}
```

---

## 5. Domain service tính toán — static pure functions

```csharp
// Static class: pure functions, không state, dễ test
public static class NutritionNormalization
{
    public static decimal ConvertSodiumMgToSaltEquivalentGrams(decimal sodiumMg)
    {
        if (sodiumMg < 0)
            throw new ArgumentOutOfRangeException(nameof(sodiumMg), "Sodium cannot be negative.");

        return Math.Round(sodiumMg * 2.5m / 1000m, 2, MidpointRounding.AwayFromZero);
    }

    public static IReadOnlyList<QualityFlag> BuildQualityFlags(
        IReadOnlyList<NutrientValue> nutrients,
        IReadOnlyList<ServingOption> servings)
    {
        var flags = new List<QualityFlag>();

        // Kiểm tra từng field bắt buộc
        AddMissingFlag(flags, nutrients, "energyKcal", QualityFlagCode.MissingEnergy, "Missing calories.");
        AddMissingFlag(flags, nutrients, "sugar",      QualityFlagCode.MissingSugar,  "Missing sugar.");

        var sodium = Find(nutrients, "sodium");
        var salt   = Find(nutrients, "saltEquivalent");
        if (IsMissing(sodium) && IsMissing(salt))
            flags.Add(new(QualityFlagCode.MissingSodiumOrSalt, "Missing sodium or salt.", WarningLevel.InsufficientData));

        if (servings.Count == 0)
            flags.Add(new(QualityFlagCode.MissingServingSize, "Missing serving size.", WarningLevel.Consider));

        if (nutrients.Any(item => item.Amount < 0))
            flags.Add(new(QualityFlagCode.SuspiciousNutrientValue, "Negative nutrient value detected.", WarningLevel.Limit));

        return flags;
    }

    private static void AddMissingFlag(
        ICollection<QualityFlag> flags, IReadOnlyList<NutrientValue> nutrients,
        string id, QualityFlagCode code, string message)
    {
        if (IsMissing(Find(nutrients, id)))
            flags.Add(new(code, message, WarningLevel.InsufficientData));
    }

    private static NutrientValue? Find(IReadOnlyList<NutrientValue> nutrients, string id) =>
        nutrients.FirstOrDefault(n => string.Equals(n.NutrientId, id, StringComparison.OrdinalIgnoreCase));

    private static bool IsMissing(NutrientValue? n) =>
        n is null || n.IsMissing || n.Amount is null;
}
```

---

## 6. Interface catalog — separation of concerns

```csharp
// Interface tách contract khỏi implementation — dễ swap InMemory / PostgreSQL / Mock
public interface ICatalog
{
    HealthResponse GetHealth();
    SourceContractResponse GetSourceContract();
    IReadOnlyList<DomainItem> GetSampleItems();

    // Async DB-backed methods với optional default params
    Task<PagedResult<ItemSummary>> GetItemsPagedAsync(
        int page, int pageSize,
        string? category = null, string? itemType = null,
        string? tag = null, string? context = null,
        CancellationToken ct = default);

    Task<ItemDetail?> GetItemBySlugAsync(string slug, CancellationToken ct = default);
    Task<ItemDetail?> GetItemByBarcodeAsync(string barcode, CancellationToken ct = default);

    Task<IReadOnlyList<ItemSummary>> SearchItemsAsync(
        string query, int maxResults = 20, CancellationToken ct = default);

    Task<IReadOnlyList<string>> GetIndexableSlugsAsync(CancellationToken ct = default);
}
```

---

## 7. Read model records cho API response

```csharp
// DTO records cho API — tách khỏi domain model để tự do thay đổi shape
public sealed record ItemSummary(
    string Slug,
    string DisplayName,
    string? Brand,
    string Category,
    string ItemType,
    decimal? EnergyKcalPer100g,
    decimal? ProteinPer100g,
    decimal AnswerCompleteness,
    bool IsIndexable
);

public sealed record PagedResult<T>(
    IReadOnlyList<T> Items,
    int Total,
    int Page,
    int PageSize
);

public sealed record ItemDetail(
    string Slug,
    string DisplayName,
    string? Brand,
    string Category,
    string ItemType,
    decimal AnswerCompleteness,
    bool IsIndexable,
    IReadOnlyList<NutrientDto> Nutrients,
    IReadOnlyList<ServingSummary> Servings,
    IReadOnlyList<string> ConcernTags,
    FoodSourceInfo? Source,
    ImageDto? PrimaryImage,
    IReadOnlyList<ImageDto> GalleryImages
);
```

---

## 8. Static pure policy evaluator

```csharp
// Static evaluator: pure function, không DI, không side effect — testable
public static class ImagePolicyEvaluator
{
    /// <summary>Returns: Displayable | AttributionRequired | NeedsReview | Unavailable</summary>
    public static string Evaluate(string? url, string? license, string? attribution, bool? isApproved)
    {
        if (string.IsNullOrEmpty(url)) return "Unavailable";
        if (isApproved == false)       return "Unavailable";
        if (isApproved == true)        return "Displayable";

        // isApproved == null (chưa review)
        if (string.IsNullOrEmpty(license)) return "NeedsReview";

        if (license.Contains("CC BY-SA", StringComparison.OrdinalIgnoreCase)
            && !string.IsNullOrEmpty(attribution))
            return "AttributionRequired";

        return "NeedsReview";
    }
}
```
