# Implement Azure SQL Database Connectivity and Product Management

Extend the existing Product Catalog API to use Azure SQL Database through Entity Framework Core. Replace the in-memory product collection with persistent database operations, implement CRUD endpoints, and enhance application health monitoring.

Review the existing codebase before making changes. Reuse the current entities, database context, dependencies and project structure.

## 1. Database Connectivity

- Register `ProductCatalogDbContext` with the dependency injection container using `AddDbContext` and `UseSqlServer`.
- Retrieve the connection string from configuration using the name `ProductCatalogConnection`.
- Enable transient failure handling using `EnableRetryOnFailure`.
- Configure .NET User Secrets for local development.
- Support environment-specific connection string configuration for deployed environments.
- Keep database credentials out of source-controlled files.
- Preserve connection encryption and certificate validation.

The application must be able to start and report its liveness independently of database availability.

## 2. Product Management

Replace the in-memory product collection with database-backed operations using `ProductCatalogDbContext`.

Implement the following REST API endpoints:

| Method | Endpoint | Operation |
|---|---|---|
| GET | `/api/products` | Retrieve all products |
| GET | `/api/products/{id}` | Retrieve a product |
| POST | `/api/products` | Create a product |
| PUT | `/api/products/{id}` | Update a product |
| DELETE | `/api/products/{id}` | Delete a product |

Use the following implementation conventions:

- Organize endpoints using Minimal API route groups.
- Use asynchronous EF Core operations and cancellation tokens.
- Use `AsNoTracking` for read-only queries.
- Order product collections by ID.
- Preserve the existing product collection response structure, including the configured store name.
- Use request DTOs for create and update operations.
- Allow the database to generate product IDs.
- Return appropriate HTTP status codes, including `201 Created`, `204 No Content`, `400 Bad Request` and `404 Not Found`.
- Include a Location header when creating a product.

Do not fall back to in-memory data when the database is unavailable.

## 3. Request Validation

Validate incoming create and update requests against the existing entity constraints:

- Name is required and limited to 200 characters.
- Category is required and limited to 100 characters.
- Price must be non-negative and fit the configured decimal precision and scale.
- IsAvailable must be explicitly supplied.
- Primary keys must not be assignable or modifiable through request DTOs.

Return meaningful validation responses using the built-in ASP.NET Core validation and Problem Details capabilities where appropriate.

## 4. Database Schema and Initial Data

Prepare an initial EF Core migration using the existing entity mappings.

- Store migrations in `ProductCatalog.Data`.
- Use `ProductCatalog.Api` as the startup project.
- Use EF Core CLI tooling compatible with the installed package versions.
- Provide commands to generate, inspect and apply migrations.
- Provide an idempotent migration script for controlled database deployment.

Preserve the existing six sample products through an explicit, repeatable data initialization script that avoids duplicate records and does not overwrite existing data.

Do not automatically apply migrations or initialize data during application startup.

## 5. Application Health Checks

Replace the existing unconditional health endpoint with the built-in ASP.NET Core Health Checks infrastructure.

Implement the following endpoints:

### `/health/live`

Reports whether the application is running and responding to requests.

- Must remain independent of database availability.
- Returns HTTP 200 when the application is responsive.

### `/health`

Reports whether the application is ready to serve database-backed requests.

- Verifies database connectivity and access to the Products table using a lightweight, read-only query.
- Treats an empty Products table as healthy.
- Returns HTTP 200 when the application is ready.
- Returns HTTP 503 when database configuration, connectivity or schema access fails.

Use bounded health check timeouts and cancellation tokens.

Preserve a simple JSON health response without exposing internal infrastructure details, credentials or exception messages.

## 6. Error Handling and Logging

Configure centralized exception handling using ASP.NET Core's built-in middleware and Problem Details.

- Return consistent error responses.
- Return HTTP 503 for recognized database availability failures.
- Return HTTP 500 for unexpected server errors.
- Use structured logging to support troubleshooting.
- Do not expose stack traces, connection strings or credentials.
- Do not enable sensitive data logging.

## 7. Application Structure

Maintain the existing API and data access projects.

Organize the new functionality into appropriate folders:

- `Endpoints` — product endpoint definitions.
- `Contracts` — request DTOs.
- `HealthChecks` — database readiness check.
- `ProductCatalog.Data/Migrations` — EF Core migrations.
- `scripts` — database initialization scripts.

Keep `Program.cs` focused on application configuration, service registration and endpoint registration.

Preserve the existing application information endpoint and configuration settings. Advance the application release version to `1.3.0`.

Avoid unnecessary repositories, service abstractions, mapping libraries and additional architectural layers.

## 8. Deployment Readiness

Ensure the application supports environment-specific database configuration without requiring source code changes.

- Support Azure App Service configuration and deployment slot-specific settings.
- Keep staging and production database configuration isolated.
- Preserve existing deployment workflows and safeguards.
- Keep database schema deployment separate from application startup and deployment.
- Document the database permissions required by the application and migration operations.
- Support managed identity authentication through connection string configuration where applicable.

Do not automatically deploy the application, modify Azure resources or apply database migrations.

Document the security requirements for exposing CRUD endpoints. Until authentication and authorization are implemented, restrict access to trusted development and testing environments.

## 9. Verification

Update the existing `.http` file with requests covering all CRUD operations, validation failures and health endpoints.

Restore dependencies, build the solution and verify the following acceptance criteria:

- Products are retrieved from the database.
- Products can be created, updated and deleted.
- Invalid requests return appropriate validation errors.
- Nonexistent products return HTTP 404.
- Product data persists after application restarts.
- Liveness remains healthy when the database is unavailable.
- Readiness reports database and schema availability accurately.
- Application information remains accessible.
- No credentials are stored in source-controlled files.
- No database schema changes occur automatically during application startup.

Update the README with configuration, migration, initialization, execution, deployment and troubleshooting instructions.

Summarize the implementation, modified files, verification results and any outstanding issues. Clearly identify tests that could not be performed.

Do not commit, push or deploy changes automatically.