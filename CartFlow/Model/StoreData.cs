namespace CartFlow.Model;

public sealed class StoreData
{
    public int SchemaVersion { get; set; } = 1;
    public List<StoreProduct> Products { get; set; } = [];
    public List<StoreSale> Sales { get; set; } = [];
}

public sealed class StoreProduct
{
    public string Id { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string Barcode { get; set; } = string.Empty;
    public string Category { get; set; } = string.Empty;
    public decimal Price { get; set; }
    public int Stock { get; set; }
}

public sealed class StoreSale
{
    public string Id { get; set; } = string.Empty;
    public string CustomerName { get; set; } = string.Empty;
    public string CustomerPhone { get; set; } = string.Empty;
    public List<StoreSaleLine> Items { get; set; } = [];
    public decimal Total { get; set; }
    public DateTime CreatedAt { get; set; }
    public string PaymentMethod { get; set; } = "Cash";
}

public sealed class StoreSaleLine
{
    public string ProductId { get; set; } = string.Empty;
    public string ProductName { get; set; } = string.Empty;
    public string Barcode { get; set; } = string.Empty;
    public decimal UnitPrice { get; set; }
    public int Quantity { get; set; }
}
