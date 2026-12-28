# Section 06: Azure SQL Database

The default path mirrors the section: one **Free (F1)** App Service and a single **Basic DTU** Azure SQL database (**5 DTUs, 2 GB**, locally redundant backups, no elastic pool). Basic SQL is billed. It isn't the Azure SQL free serverless offer. Use a dedicated lab resource group and your own globally unique app and SQL server names.

## 1. Review and provision

From the repo root, use Bash or Azure Cloud Shell. Create a resource group in your subscription, populate the named shell variables below, and verify .NET 11 availability with `az webapp list-runtimes --os windows` (or Linux). Select `appOs=linux` if continuing the Linux App Service variant. Pass `sqlLocation` if the App Service region cannot host Basic SQL in your subscription. Use the object ID of the Entra admin **in the SQL server's tenant** (`entraAdminType=User` for a person, `Group` for a group). Supply the SQL admin password only at the Azure CLI secure prompt, or via a protected deployment input, never as a literal in a committed file or shell command.

~~~bash
az bicep build --file infra/section-06-azure-sql/main.bicep --stdout > /dev/null

args=(appName="$APP_NAME" sqlServerName="$SQL_SERVER" \
  sqlAdminLogin="$SQL_ADMIN" entraAdminLogin="$ENTRA_ADMIN_NAME" \
  entraAdminObjectId="$ENTRA_ADMIN_OBJECT_ID" entraAdminType=User \
  learnerPublicIp="$MY_PUBLIC_IPV4")

az deployment group what-if -g "$LAB_RG" -f infra/section-06-azure-sql/main.bicep -p "${args[@]}"
az deployment group create -g "$LAB_RG" -f infra/section-06-azure-sql/main.bicep -p "${args[@]}"
~~~

This opens the SQL public endpoint for the learner's current public IPv4 address and the app's reported outbound addresses only. It does **not** allow all IPs or all Azure services. App Service outbound IPs can change, and addresses on shared plans are not unique to your app. Recheck the rules when the app moves or changes plan: an incremental Bicep deployment adds current addresses but does not automatically remove old generated rules. Remove only stale `course-app-*` rules for your lab. Network admission never substitutes for authentication.

## 2. Demonstrate the authentication progression and initialize the database

- **SQL-auth lesson:** for the early local connection exercise, use the SQL login in VS Code or use .NET User Secrets for `ConnectionStrings:ProductCatalogConnection`. This lab supports SQL auth and Entra auth; do not put admin credentials in the hosted app. Use the encrypted connection string, with certificate validation on.
- **Entra lesson:** reconnect using Microsoft Entra interactive authentication as the configured admin (or a member of the configured admin group). Local application development uses the local developer's identity and its own permissions; it is not the App Service identity.
- Target **`catalog-s06`** (or your `databaseName`), not `master`. Apply [Migrate.sql](../../scripts/Migrate.sql), then [InitializeProducts.sql](../../scripts/InitializeProducts.sql) using the authorized migration/admin connection. Do not give the managed identity permission to apply migrations.
- In that same database, run the following as the Entra administrator. Replace the placeholder in **both** places with your exact App Service name:

~~~sql
CREATE USER [YOUR-APP-NAME] FROM EXTERNAL PROVIDER;
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.Products TO [YOUR-APP-NAME];
~~~

Run `CREATE USER` only if that principal is not already present. If Azure SQL cannot resolve the managed identity, verify the server and app share the same tenant, the name and principal ID match the deployment and the administrator connected **using Entra**, not the SQL password. Do not grant broad database roles to make the lab work. These data-plane grants cannot be done by the ARM resource declarations in this template.

## 3. Deploy and verify the app

Publish the Product Catalog API from the **`azure-sql-complete`** code to your own app. Prefer a direct ZIP or IDE deploy for this lab. The historical GitHub workflow on the branch is wired to the instructor's deployment; do not enable it in your fork as-is. The Bicep deployment configures the credential-free `ConnectionStrings__ProductCatalogConnection` application setting to use the app's system-assigned identity. If you configure deployment automation, ensure it doesn't overwrite that app setting with SQL credentials.

Verify `/health/live` (app running), `/health` (database and Products table available), and `/api/products` (seed data readable). After checking your own resources, remove the lab resource group if it is dedicated to this exercise; otherwise remove only the resources you created. Backup/restore and scaling decisions are separate exercises; this template doesn't create extra database copies or change tuning settings.

References: [DTU limits](https://learn.microsoft.com/azure/azure-sql/database/service-tiers-dtu) · [SQL firewall rules](https://learn.microsoft.com/azure/azure-sql/database/firewall-configure) · [App Service outbound IPs](https://learn.microsoft.com/azure/app-service/overview-inbound-outbound-ips) · [Connect App Service to Azure SQL with managed identity](https://learn.microsoft.com/azure/app-service/tutorial-connect-msi-sql-database)
