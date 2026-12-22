# Prepare the Product Catalog API for Azure SQL

## Context

This repository contains an existing ASP.NET Core Minimal API named ProductCatalog.Api. The application currently retrieves products from an in-memory collection.

We are preparing the application to use Entity Framework Core with Azure SQL Database.

Inspect the existing solution, project files, Product model, Program.cs, global.json, and repository instructions before making changes.

## Implementation requirements

### 1. Create a data access project

Create a C# class library named `ProductCatalog.Data` in the repository root.

- Match the target framework of the existing API project.
- Enable nullable reference types and implicit usings.
- Add the project to the existing solution.
- Add a project reference from ProductCatalog.Api to ProductCatalog.Data.
- Do not introduce a reverse project reference.
- Remove any unused template-generated classes.

Because the API project is located at the repository root, configure its default item exclusions to exclude the ProductCatalog.Data directory from implicit source and content inclusion. Ensure that the class library is consumed through its project reference.

Preserve the existing API project location and GitHub Actions workflow paths.

### 2. Configure Entity Framework Core dependencies

Inspect the existing target framework and select a stable, supported, compatible version of Entity Framework Core.

Install the following NuGet packages:

**ProductCatalog.Data:**

- Microsoft.EntityFrameworkCore

**ProductCatalog.Api:**

- Microsoft.EntityFrameworkCore.SqlServer
- Microsoft.EntityFrameworkCore.Design

Use the same explicit version for all EF Core packages. Configure the Design package as a private development dependency.

Do not use preview packages, floating versions, or upgrade the existing .NET SDK.

### 3. Relocate the existing Product entity

Move the existing Product record from the API project's Models directory into the Entities directory of ProductCatalog.Data.

Update its namespace to `ProductCatalog.Data.Entities`.

Preserve its existing record declaration, property names, property types and constructor:

- Id: int
- Name: string
- Category: string
- Price: decimal
- IsAvailable: bool

Update the namespace references in the API project and remove the original model file.

Do not create a duplicate Product class or introduce additional entities.

### 4. Create the database context

Create a public class named `ProductCatalogDbContext` in the ProductCatalog.Data project.

The context must:

- Inherit from DbContext.
- Accept DbContextOptions&lt;ProductCatalogDbContext&gt; through its constructor and pass those options to the base constructor.
- Expose a DbSet&lt;Product&gt; named Products.
- Configure Id as the primary key.
- Configure Name as required with a maximum length of 200 characters.
- Configure Category as required with a maximum length of 100 characters.
- Configure Price with a precision of 18 and a scale of 2.
- Map the entity to a table named Products.

Use the Fluent API in OnModelCreating for the entity configuration.

Keep the database context independent of connection strings and database credentials.

### 5. Preserve existing application behavior

The API must continue using its existing in-memory product collection.

Do not change the existing endpoint routes, response structures, sample product values, release version, or health endpoint behavior.

Only modify Program.cs as necessary to reference the relocated Product entity.

## Implementation boundaries

Do not:

- Configure a database connection string.
- Register the DbContext in the dependency injection container yet.
- Create or apply database migrations.
- Create or connect to an Azure SQL database.
- Implement database seeding.
- Replace the existing in-memory collection.
- Add CRUD endpoints.
- Add repository patterns, service layers, DTOs, mapping libraries or additional architectural abstractions.
- Modify deployment workflows or deploy the application.
- Commit or push changes automatically.

## Verification

Restore the NuGet packages and build the entire solution.

Run the API locally and verify that:

- GET /api/products returns the original six products.
- GET /api/info returns the existing application information.
- GET /health returns a healthy response.
- The application does not require a database connection.

If a verification step cannot be performed, report it explicitly rather than assuming it passed.

When finished, summarize:

1. Files created, moved and modified.
2. NuGet packages and exact versions installed.
3. Project dependencies introduced.
4. Build and endpoint verification results.
5. Any remaining issues.

Stop after completing these requirements. Database connectivity and migrations will be implemented in the next lesson.