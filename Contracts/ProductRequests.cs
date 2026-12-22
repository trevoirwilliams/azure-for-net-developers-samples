using System.ComponentModel.DataAnnotations;

namespace ProductCatalog.Api.Contracts;

public sealed class CreateProductRequest : IValidatableObject
{
    [Required]
    [StringLength(200)]
    public string Name { get; set; } = string.Empty;

    [Required]
    [StringLength(100)]
    public string Category { get; set; } = string.Empty;

    [Range(typeof(decimal), "0", "9999999999999999.99")]
    public decimal Price { get; set; }

    [Required]
    public bool? IsAvailable { get; set; }

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        foreach (var result in ValidateCommon())
        {
            yield return result;
        }
    }

    private IEnumerable<ValidationResult> ValidateCommon()
    {
        if (string.IsNullOrWhiteSpace(Name))
        {
            yield return new ValidationResult("Name is required.", [nameof(Name)]);
        }

        if (string.IsNullOrWhiteSpace(Category))
        {
            yield return new ValidationResult("Category is required.", [nameof(Category)]);
        }

        if (Price < 0)
        {
            yield return new ValidationResult("Price must be non-negative.", [nameof(Price)]);
        }

        if (Price > 9999999999999999.99m)
        {
            yield return new ValidationResult("Price exceeds the supported decimal precision.", [nameof(Price)]);
        }

        var decimalBits = decimal.GetBits(Price);
        var scale = (decimalBits[3] >> 16) & 0xFF;
        if (scale > 2)
        {
            yield return new ValidationResult("Price supports no more than 2 decimal places.", [nameof(Price)]);
        }

        if (IsAvailable is null)
        {
            yield return new ValidationResult("IsAvailable is required.", [nameof(IsAvailable)]);
        }
    }
}

public sealed class UpdateProductRequest : IValidatableObject
{
    [Required]
    [StringLength(200)]
    public string Name { get; set; } = string.Empty;

    [Required]
    [StringLength(100)]
    public string Category { get; set; } = string.Empty;

    [Range(typeof(decimal), "0", "9999999999999999.99")]
    public decimal Price { get; set; }

    [Required]
    public bool? IsAvailable { get; set; }

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (string.IsNullOrWhiteSpace(Name))
        {
            yield return new ValidationResult("Name is required.", [nameof(Name)]);
        }

        if (string.IsNullOrWhiteSpace(Category))
        {
            yield return new ValidationResult("Category is required.", [nameof(Category)]);
        }

        if (Price < 0)
        {
            yield return new ValidationResult("Price must be non-negative.", [nameof(Price)]);
        }

        if (Price > 9999999999999999.99m)
        {
            yield return new ValidationResult("Price exceeds the supported decimal precision.", [nameof(Price)]);
        }

        var decimalBits = decimal.GetBits(Price);
        var scale = (decimalBits[3] >> 16) & 0xFF;
        if (scale > 2)
        {
            yield return new ValidationResult("Price supports no more than 2 decimal places.", [nameof(Price)]);
        }

        if (IsAvailable is null)
        {
            yield return new ValidationResult("IsAvailable is required.", [nameof(IsAvailable)]);
        }
    }
}
