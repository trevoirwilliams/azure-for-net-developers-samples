# Product Catalog API: Azure SQL starter

This is the healthy starting point for the Azure SQL section. It retains the six-product in-memory catalog and release 1.1.0 from the App Service completion checkpoint, with the intentional staging health failure corrected. No Azure account, deployed web app, or database is required to begin locally.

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
