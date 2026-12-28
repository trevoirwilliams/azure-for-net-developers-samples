# Course infrastructure (Bicep)

Run these in a new lab resource group in your own Azure subscription. Check regional availability and current pricing before deploying. These templates provision infrastructure only; they do not publish the app, run migrations, enable CI/CD, shift traffic, or deploy automatically.

| Course section | Template | What it provisions |
| --- | --- | --- |
| 05 – Azure App Service | [Free App Service](section-05-app-service/main.bicep) | F1 and .NET web app; Windows portal demo or Linux variation |
| 05 – Azure App Service | [Paid scaling](section-05-app-service/scaling.bicep) | Windows B1 or P0v3 and a web app with a health probe |
| 05 – Azure App Service | [Paid staging](section-05-app-service/staging.bicep) | Linux Premium v3 and a staging slot; no traffic shift or swap |
| 06 – Azure SQL | [Free App Service + Azure SQL Basic](section-06-azure-sql/main.bicep) | F1 with managed identity, Basic DTU database, and targeted firewall rules |

See the [Section 05 walkthrough](section-05-app-service/README.md) and [Section 06 walkthrough](section-06-azure-sql/README.md). Use the corresponding code branches when reproducing recorded checkpoints. A paid template requires a deliberate opt-in and is not referenced by the SQL template.
