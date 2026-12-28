@description('App Service region.')
param location string = resourceGroup().location

@description('SQL region. Use a region where your subscription permits Basic SQL.')
param sqlLocation string = location

@description('Globally unique App Service name.')
param appName string

@description('Name of the Free App Service plan.')
param planName string = '${appName}-plan'

@description('Use the host OS from the App Service lab you are continuing.')
@allowed([
  'windows'
  'linux'
])
param appOs string = 'windows'

param windowsDotnetVersion string = 'v11.0'
param linuxFxVersion string = 'DOTNETCORE|11.0'

@description('Globally unique Azure SQL logical server name.')
param sqlServerName string

@description('Single database name from the Azure SQL lab.')
param databaseName string = 'catalog-s06'

@description('Temporary SQL admin login needed for the SQL-auth lesson. Do not use it in production.')
param sqlAdminLogin string

@description('Strong SQL admin password, supplied securely at deployment time. Never commit it.')
@secure()
param sqlAdminPassword string

@description('Display name (user or group) for the SQL server Entra administrator.')
param entraAdminLogin string

@description('Type of the Entra administrator.')
@allowed([
  'User'
  'Group'
])
param entraAdminType string = 'Group'

@description('Object ID (not the application/client ID) of the Entra administrator in this tenant.')
param entraAdminObjectId string

@description('Public IPv4 address of the learner’s machine for the initial SQL connection.')
param learnerPublicIp string

resource server 'Microsoft.Sql/servers@2023-08-01' = {
  name: sqlServerName
  location: sqlLocation
  properties: {
    administratorLogin: sqlAdminLogin
    administratorLoginPassword: sqlAdminPassword
    version: '12.0'
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    administrators: {
      administratorType: 'ActiveDirectory'
      principalType: entraAdminType
      login: entraAdminLogin
      sid: entraAdminObjectId
      tenantId: tenant().tenantId
      azureADOnlyAuthentication: false
    }
  }
}

resource database 'Microsoft.Sql/servers/databases@2023-08-01' = {
  parent: server
  name: databaseName
  location: sqlLocation
  sku: {
    name: 'Basic'
    tier: 'Basic'
    capacity: 5
  }
  properties: {
    maxSizeBytes: 2147483648
    requestedBackupStorageRedundancy: 'Local'
    zoneRedundant: false
  }
}

module app '../section-05-app-service/main.bicep' = {
  name: 'section06-app-${uniqueString(resourceGroup().id, appName)}'
  params: {
    location: location
    appName: appName
    planName: planName
    appOs: appOs
    windowsDotnetVersion: windowsDotnetVersion
    linuxFxVersion: linuxFxVersion
    appSettings: {
      ConnectionStrings__ProductCatalogConnection: 'Server=tcp:${server.properties.fullyQualifiedDomainName},1433;Database=${database.name};Authentication=Active Directory Managed Identity;Encrypt=True;TrustServerCertificate=False;'
    }
  }
}

module firewall 'sql-firewall.bicep' = {
  name: 'section06-firewall-${uniqueString(resourceGroup().id, sqlServerName)}'
  params: {
    sqlServerName: server.name
    learnerPublicIp: learnerPublicIp
    appOutboundIps: split(app.outputs.outboundIpAddresses, ',')
  }
}

output appUrl string = app.outputs.appUrl
output managedIdentityPrincipalId string = app.outputs.principalId
output sqlServerFqdn string = server.properties.fullyQualifiedDomainName
output sqlDatabaseName string = database.name
