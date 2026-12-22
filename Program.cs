using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using System.Text.Json;
using ProductCatalog.Api.Endpoints;
using ProductCatalog.Api.HealthChecks;
using ProductCatalog.Api.Infrastructure;
using ProductCatalog.Data;

var builder = WebApplication.CreateBuilder(args);

var connectionString = builder.Configuration.GetConnectionString("ProductCatalogConnection")
    ?? builder.Configuration.GetConnectionString("ProductCatalogLocalDbConnection");

builder.Services.AddDbContext<ProductCatalogDbContext>(options =>
    options.UseSqlServer(connectionString, sqlServerOptions =>
        sqlServerOptions.EnableRetryOnFailure(
            maxRetryCount: 5,
            maxRetryDelay: TimeSpan.FromSeconds(30),
            errorNumbersToAdd: null)));

builder.Services.AddExceptionHandler<DatabaseExceptionHandler>();
builder.Services.AddProblemDetails();

builder.Services.AddHealthChecks()
    .AddCheck<DatabaseReadinessCheck>("database-readiness", tags: ["ready"]);

var app = builder.Build();

const string releaseVersion = "1.2.0";

app.UseExceptionHandler();

app.MapProductEndpoints();

app.MapGet("/api/info", (IConfiguration configuration, IWebHostEnvironment environment) =>
    Results.Ok(new
    {
        application = "product-catalog-api",
        releaseVersion,
        storeName = configuration["Catalog:StoreName"],
        environment = environment.EnvironmentName
    }));

app.MapHealthChecks("/health/live", new HealthCheckOptions
{
    Predicate = _ => false,
    ResponseWriter = WriteSimpleHealthResponse
});

app.MapHealthChecks("/health", new HealthCheckOptions
{
    Predicate = registration => registration.Tags.Contains("ready"),
    ResultStatusCodes =
    {
        [HealthStatus.Healthy] = StatusCodes.Status200OK,
        [HealthStatus.Degraded] = StatusCodes.Status503ServiceUnavailable,
        [HealthStatus.Unhealthy] = StatusCodes.Status503ServiceUnavailable
    },
    ResponseWriter = WriteSimpleHealthResponse
});

await app.RunAsync();

static Task WriteSimpleHealthResponse(HttpContext context, HealthReport report)
{
    context.Response.ContentType = "application/json";
    var status = report.Status == HealthStatus.Healthy ? "healthy" : "unhealthy";
    return context.Response.WriteAsJsonAsync(new { status });
}
