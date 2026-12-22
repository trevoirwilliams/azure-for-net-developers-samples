namespace ProductCatalog.Data.Entities;

public sealed class Product
{
    public Product()
    {
    }

    public Product(int id, string name, string category, decimal price, bool isAvailable)
    {
        Id = id;
        Name = name;
        Category = category;
        Price = price;
        IsAvailable = isAvailable;
    }

    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Category { get; set; } = string.Empty;
    public decimal Price { get; set; }
    public bool IsAvailable { get; set; }
}
