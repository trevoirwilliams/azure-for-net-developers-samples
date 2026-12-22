# Product Catalog API: Azure SQL

This ASP.NET Core Minimal API uses Entity Framework Core and Azure SQL for persistent product operations. Release 1.3.0 keeps startup and liveness independent of database availability.

## Run locally

Use a stable .NET 11 SDK matching [global.json](global.json).

```sh
git clone --branch azure-sql-start https://github.com/trevoirwilliams/azure-for-net-developers-samples.git
cd azure-for-net-developers-samples
dotnet run --project ./ProductCatalog.Api.csproj
```

Use [ProductCatalog.Api.http](ProductCatalog.Api.http) with the local profile at http://localhost:5080. Expect HTTP 200 for /api/products (six products), /api/info (version 1.1.0), and /health (healthy). The section will introduce Azure SQL and persistence; do not provision a database until the lesson requires it.

The previous App Service workflow files are retained for reference, with push filters for their App Service lesson branches and opt-in deployment. They do not automatically deploy this SQL starter. Stop the app when you finish; delete only resources you create in a later lab.

## Course checkpoints

| Concept | Branch | Purpose |
| --- | --- | --- |
| Product Catalog API | [main](https://github.com/trevoirwilliams/azure-for-net-developers-samples/tree/main) | Clean local baseline |
| Azure App Service | [azure-app-service-start](https://github.com/trevoirwilliams/azure-for-net-developers-samples/tree/azure-app-service-start) | Starter API, first deployment, configuration and logging |
| Azure App Service | [azure-app-service-pipeline-complete](https://github.com/trevoirwilliams/azure-for-net-developers-samples/tree/azure-app-service-pipeline-complete) | CI/CD and configuration error exercise |
| Azure App Service | [azure-app-service-complete](https://github.com/trevoirwilliams/azure-for-net-developers-samples/tree/azure-app-service-complete) | Staging candidate, health verification and no-swap decision |
| Azure SQL | [azure-sql-start](https://github.com/trevoirwilliams/azure-for-net-developers-samples/tree/azure-sql-start) | Healthy API; no database required yet |

Each checkpoint can be cloned independently. Azure SQL completion will be added after implementation. The original demos repository remains available for existing course links.

### Configure deployment in your own repository

Azure deployment is opt-in: set repository variable `AZURE_DEPLOY_ENABLED` to `true` and `AZURE_WEBAPP_NAME` to your own demo App Service name. Configure OIDC federation for the intended branch in your own repository and create GitHub Actions secrets `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_SUBSCRIPTION_ID`. Never commit credentials. Use a dedicated demo app; leave deployment disabled while cloning or experimenting locally. Remove the opt-in variable to stop deployment. Remove only Azure resources created for this exercise. The staging workflow never swaps slots.

## Database configuration

Set `ConnectionStrings:ProductCatalogConnection` for local development. The project has been initialized for .NET User Secrets:

```sh
dotnet user-secrets set "ConnectionStrings:ProductCatalogConnection" "<encrypted-azure-sql-or-localdb-connection-string>" --project ./ProductCatalog.Api.csproj
```

For Azure App Service, set `ConnectionStrings__ProductCatalogConnection` in Application Settings. Configure staging and production database values separately on their slots. Preserve encryption and certificate validation:

```text
Encrypt=True;TrustServerCertificate=False
```

Never commit credentials. Managed identity connection strings require corresponding Azure SQL contained database users and permissions.

## Migrations

Migrations are stored in `ProductCatalog.Data/Migrations`. Generate and inspect migrations with:

```sh
dotnet ef migrations add <MigrationName> --project ./ProductCatalog.Data/ProductCatalog.Data.csproj --startup-project ./ProductCatalog.Api.csproj --context ProductCatalog.Data.ProductCatalogDbContext
dotnet ef migrations list --project ./ProductCatalog.Data/ProductCatalog.Data.csproj --startup-project ./ProductCatalog.Api.csproj --context ProductCatalog.Data.ProductCatalogDbContext
```

Apply migrations manually:

```sh
dotnet ef database update --project ./ProductCatalog.Data/ProductCatalog.Data.csproj --startup-project ./ProductCatalog.Api.csproj --context ProductCatalog.Data.ProductCatalogDbContext
```

The idempotent deployment script is [scripts/Migrate.sql](scripts/Migrate.sql). Generate it again after migration changes:

```sh
dotnet ef migrations script --idempotent --project ./ProductCatalog.Data/ProductCatalog.Data.csproj --startup-project ./ProductCatalog.Api.csproj --context ProductCatalog.Data.ProductCatalogDbContext --output ./scripts/Migrate.sql
```

The application never applies migrations or initializes data during startup.

## Initial product data

After schema deployment, run [scripts/InitializeProducts.sql](scripts/InitializeProducts.sql) separately against the target database. It adds IDs 1 through 6 only when absent and does not overwrite existing data.

## Health and troubleshooting

- `GET /health/live` remains healthy whenever the application responds, even if SQL is unavailable.
- `GET /health` performs a bounded read-only database and table check. It returns HTTP 200 when ready and HTTP 503 otherwise.
- `GET /api/info` remains available for application release and environment information.

Database failures return HTTP 503. Unexpected failures return HTTP 500. Responses do not expose credentials, connection strings, or exception details.

CRUD endpoints are currently unauthenticated. Expose them only in trusted development or testing environments until authentication and authorization are implemented.

## Database permissions

Migration operations require permissions to create and update tables and migration history. Runtime operations require `SELECT`, `INSERT`, `UPDATE`, and `DELETE` permissions on `dbo.Products`. Managed identities must be Azure SQL contained database users with the required permissions.

Keep schema deployment separate from application startup and deployment. Existing workflows remain opt-in and do not modify Azure resources or apply database migrations automatically.
