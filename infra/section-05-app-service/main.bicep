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

@description('Windows for the portal lab; Linux for the VS Code and GitHub Actions variation.')
@allowed([
  'windows'
  'linux'
])
param appOs string = 'windows'

@description('Linux .NET stack. Check az webapp list-runtimes --os linux.')
param linuxFxVersion string = 'DOTNETCORE|11.0'

@description('Nonsecret application settings for this fresh lab app.')
param appSettings object = {}

var isLinux = appOs == 'linux'
var siteAppSettings = [for entry in items(appSettings): {
  name: entry.key
  value: entry.value
}]

resource plan 'Microsoft.Web/serverfarms@2024-11-01' = {
  name: planName
  location: location
  kind: isLinux ? 'linux' : 'app'
  sku: {
    name: 'F1'
    tier: 'Free'
    capacity: 1
  }
  properties: {
    reserved: isLinux
  }
}

resource app 'Microsoft.Web/sites@2024-11-01' = {
  name: appName
  location: location
  kind: isLinux ? 'app,linux' : 'app'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: union({
      minTlsVersion: '1.2'
      ftpsState: 'Disabled'
      appSettings: siteAppSettings
    }, isLinux ? { linuxFxVersion: linuxFxVersion } : { netFrameworkVersion: windowsDotnetVersion })
  }
}

output appResourceId string = app.id
output appUrl string = 'https://${app.properties.defaultHostName}'
output principalId string = app.identity.principalId
output outboundIpAddresses string = app.properties.outboundIpAddresses
