# Section 05: Azure App Service

Run examples from the repository root in Bash or Azure Cloud Shell. Use a **new** lab resource group and unique names. These definitions own the configuration they declare; don't use them to retrofit the instructor's shared app or a live service.

## F1: first portal lab and Linux variation

The portal lesson creates a Windows .NET App Service on F1 in East US 2. The VS Code and GitHub Actions walkthroughs also show a Linux variation. Use a region supported by your own subscription, and check that .NET 11 is offered for your chosen OS and plan:

~~~bash
az webapp list-runtimes --os windows
az webapp list-runtimes --os linux
az bicep build --file infra/section-05-app-service/main.bicep --stdout > /dev/null
az deployment group what-if -g "$LAB_RG" -f infra/section-05-app-service/main.bicep \
  -p appName="$APP_NAME" location=eastus2
az deployment group create -g "$LAB_RG" -f infra/section-05-app-service/main.bicep \
  -p appName="$APP_NAME" location=eastus2
~~~

Pass `appOs=linux` for the Linux variation. Windows uses the `netFrameworkVersion` platform field; Linux uses `linuxFxVersion`. The defaults target .NET 11; if your region or plan doesn't offer it, verify the runtime or change region rather than silently deploying incompatible code. The app is initially empty. Deploy the branch matching your lesson from VS, VS Code, CLI, or your own configured pipeline. Verify `/api/info` and `/health` after deployment. App logs, deployments and OIDC federation are separate lesson activities, not installed by the template.

## Paid: manual scaling and Premium options

The Windows scaling demo goes from Free to Basic for manual scale-out (the caption says “P1” once, but describes Basic and the three-instance limit), then explicitly to **P0v3**. `scaling.bicep` defaults to **B1 / one instance**; choose `instanceCount=2` or `3` to reproduce manual scale-out. Select `skuName=P0v3` for the Premium portal exercise. Both presets provision `/health` as the health check. Automatic HTTP scaling, rules-based autoscale and custom auto-heal are separate exercises: no thresholds or recycle actions are imposed by this starting point.

~~~bash
az deployment group what-if -g "$LAB_RG" -f infra/section-05-app-service/scaling.bicep \
  -p appName="$PAID_APP_NAME" acceptPaidPlan=true skuName=B1 instanceCount=1
~~~

The `create` version of this command creates a billed plan. Check pricing, delete lab resources afterward, and use a name different from the F1 app to avoid an accidental upgrade.

## Paid: Linux staging slot

`staging.bicep` provisions the Linux App Service on **Premium v3**, one instance, and a `staging` slot with `/health`. Verify the Premium v3 size supported in your region. P0v3 is the starter size for the template; the slots captions establish the family but not the exact size. Pass `acceptPaidPlan=true` and distinct lab names. No traffic is routed to the slot and nothing swaps. Slot names and flags are configured; publish production and staging code separately. The App Service completion branch deliberately includes an unhealthy candidate. Compare `/api/info` and `/health` on both endpoints and do **not** swap a failing candidate. For sticky settings, set different values separately per slot if needed; the template only marks the name, not the values.

References: [App Service Bicep quickstart](https://learn.microsoft.com/azure/app-service/provision-resource-bicep) · [Scale an App Service plan](https://learn.microsoft.com/azure/app-service/manage-scale-up) · [Set up deployment slots](https://learn.microsoft.com/azure/app-service/deploy-staging-slots) · [Health check](https://learn.microsoft.com/azure/app-service/monitor-instances-health-check)
