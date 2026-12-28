@description('Location for the App Service plan and web app.')
param location string = resourceGroup().location

@description('Globally unique web app name.')
@minLength(2)
@maxLength(60)
param appName string

@description('Name of the App Service plan.')
param planName string = '${appName}-plan'

@description('Windows runtime value. Check az webapp list-runtimes --os windows before deploying.')
param windowsDotnetVersion string = 'v11.0'

@description('This template provisions a billed App Service plan. Pass true only after checking prices.')
@allowed([
  true
])
param acceptPaidPlan bool

@description('B1 for manual scale-out; P0v3 for the later Premium demonstration.')
@allowed([
  'B1'
  'P0v3'
])
param skuName string = 'B1'

@description('Keep one instance by default. This lab supports up to three manual instances.')
@minValue(1)
@maxValue(3)
param instanceCount int = 1

resource plan 'Microsoft.Web/serverfarms@2024-11-01' = {
  name: planName
  location: location
  kind: 'app'
  sku: {
    name: skuName
    tier: skuName == 'B1' ? 'Basic' : 'PremiumV3'
    capacity: instanceCount
  }
}

resource app 'Microsoft.Web/sites@2024-11-01' = {
  name: appName
  location: location
  kind: 'app'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      netFrameworkVersion: windowsDotnetVersion
      healthCheckPath: '/health'
      minTlsVersion: '1.2'
      ftpsState: 'Disabled'
      alwaysOn: true
    }
  }
}

output paidPlanAcknowledged bool = acceptPaidPlan
output appUrl string = 'https://${app.properties.defaultHostName}'
