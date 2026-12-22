# Product Catalogue API: GitHub Actions: deploy to the production slot

This is the continuous deployment checkpoint for **Azure App Service for ASP.NET Core**. The workflow builds and publishes `ProductCatalog.Api.csproj`, uploads the publish output as an artifact, and deploys it to the **production slot** of the demo web app.

## Pick the branch for your lesson

| Branch | Use it for |
| --- | --- |
| [`azure-app-service-start`](https://github.com/trevoirwilliams/azure-for-net-developers-samples/tree/azure-app-service-start) | Run the starter API, publish it to App Service, and practise configuration and logging. |
| `azure-app-service-pipeline-complete` (you are here) | Build and deploy from GitHub Actions to the demo app’s production slot. |
| [`azure-app-service-complete`](https://github.com/trevoirwilliams/azure-for-net-developers-samples/tree/azure-app-service-complete) | Deploy a candidate to staging and verify it before deciding whether to swap. |

## Run this branch locally

Use a stable .NET 11 SDK in the 11.0.1xx feature band, as specified in [`global.json`](global.json). Open [`ProductCatalog.slnx`](ProductCatalog.slnx) in Visual Studio 2026 (18.12 or later), or run:

```sh
git clone --branch azure-app-service-pipeline-complete https://github.com/trevoirwilliams/azure-for-net-developers-samples.git
cd azure-for-net-developers-samples
dotnet --version
dotnet run --project ./ProductCatalog.Api.csproj
```

If you’ve already cloned the repository, fetch and switch to this branch instead. Save or commit any work you want to keep before switching.

The local launch profile uses `http://localhost:5080`. Use [`ProductCatalog.Api.http`](ProductCatalog.Api.http) for local requests. In Azure, use the HTTPS hostname of the app or slot you intend to verify. The root URL has no endpoint.

| Request | Expected result on this branch without setting overrides |
| --- | --- |
| `GET /api/products` | 503 with the checked-in mode `error`; 200 with five products once the mode is `standard` or `maintenance` |
| `GET /api/info` | 200; `releaseVersion` is `1.0.0` |
| `GET /health` | 200, even when the product route returns 503 |

## Reproduce the workflow in your own Azure environment

Open [the production workflow](.github/workflows/azure-app-service-production.yml). It runs on pushes to `azure-app-service-pipeline-complete` and uses GitHub OpenID Connect to sign in to Azure. The target and identity are configured per learner repository; see deployment setup below.

1. Use a repository you control, a demo App Service app, and a runtime that supports this project. Set up GitHub Actions through Azure Deployment Center or configure federated credentials for your repository and the intended branch. Store the required identifiers in GitHub Actions secrets as shown in the Microsoft walkthrough; never commit credentials.
2. Inspect the workflow’s branch filter and destination before pushing. It targets **Production** on the named app. For this lesson, that should be the production slot of your **demo** app, not a live workload.
3. In GitHub Actions, check that both jobs succeeded. Then request the three routes on your demo app’s HTTPS hostname. If `/api/products` returns 503 while `/health` returns 200, check `Catalog__Mode` and look for `CATALOG_MODE_INVALID` in the application logs. Set the App Service setting to `standard` for a healthy baseline, and verify `/api/products` returns 200.

Keep the workflow’s explicit `./ProductCatalog.Api.csproj` arguments in the build and publish commands. The repository root contains both a solution and a project; naming the project avoids MSBuild ambiguity.

## Microsoft Learn

- [Deploy to App Service with GitHub Actions](https://learn.microsoft.com/en-us/azure/app-service/deploy-github-actions)
- [Configure ASP.NET Core on Azure App Service](https://learn.microsoft.com/en-us/azure/app-service/configure-language-dotnetcore)
- [Enable App Service diagnostic logging](https://learn.microsoft.com/en-us/azure/app-service/troubleshoot-diagnostic-logs)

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
