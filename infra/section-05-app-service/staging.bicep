@description('Location for the Linux plan and app.')
param location string = resourceGroup().location

@description('Globally unique web app name.')
@minLength(2)
@maxLength(60)
param appName string

@description('Name of the App Service plan.')
param planName string = '${appName}-plan'

@description('The slots demo uses Premium v3. Check this SKU in the deployment region.')
@allowed([
  'P0v3'
  'P1v3'
  'P2v3'
  'P3v3'
])
param skuName string = 'P0v3'

@description('This template provisions a billed plan. Pass true only after checking prices.')
@allowed([
  true
])
param acceptPaidPlan bool

@description('Linux .NET stack. Confirm with az webapp list-runtimes --os linux.')
param linuxFxVersion string = 'DOTNETCORE|11.0'

@description('Setting name to mark sticky for both slots. Provide values separately.')
param stickySettingName string = 'ConnectionStrings__ProductCatalogConnection'

resource plan 'Microsoft.Web/serverfarms@2024-11-01' = {
  name: planName
  location: location
  kind: 'linux'
  sku: {
    name: skuName
    tier: 'PremiumV3'
    capacity: 1
  }
  properties: {
    reserved: true
  }
}

resource app 'Microsoft.Web/sites@2024-11-01' = {
  name: appName
  location: location
  kind: 'app,linux'
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: linuxFxVersion
      minTlsVersion: '1.2'
      ftpsState: 'Disabled'
      alwaysOn: true
    }
  }
}

resource stage 'Microsoft.Web/sites/slots@2024-11-01' = {
  parent: app
  name: 'staging'
  location: location
  kind: 'app,linux'
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: linuxFxVersion
      healthCheckPath: '/health'
      minTlsVersion: '1.2'
      ftpsState: 'Disabled'
      alwaysOn: true
    }
  }
}

resource sticky 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: app
  name: 'slotConfigNames'
  properties: {
    appSettingNames: [
      stickySettingName
    ]
  }
}

output paidPlanAcknowledged bool = acceptPaidPlan
output productionUrl string = 'https://${app.properties.defaultHostName}'
output stagingUrl string = 'https://${stage.properties.defaultHostName}'
