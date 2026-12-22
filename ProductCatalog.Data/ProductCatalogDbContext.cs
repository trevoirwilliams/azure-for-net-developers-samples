using Microsoft.EntityFrameworkCore;
using ProductCatalog.Data.Entities;

namespace ProductCatalog.Data;

public class ProductCatalogDbContext : DbContext
{
    public ProductCatalogDbContext(DbContextOptions<ProductCatalogDbContext> options)
        : base(options)
    {
    }

    public DbSet<Product> Products => Set<Product>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Product>(entity =>
        {
            entity.ToTable("Products");
            entity.HasKey(product => product.Id);
            entity.Property(product => product.Name)
                .IsRequired()
                .HasMaxLength(200);
            entity.Property(product => product.Category)
                .IsRequired()
                .HasMaxLength(100);
            entity.Property(product => product.Price)
                .HasPrecision(18, 2);
        });
    }
}
