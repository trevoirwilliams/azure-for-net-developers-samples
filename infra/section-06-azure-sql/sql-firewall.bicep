param sqlServerName string
param learnerPublicIp string
param appOutboundIps array

resource server 'Microsoft.Sql/servers@2023-08-01' existing = {
  name: sqlServerName
}

resource learnerIp 'Microsoft.Sql/servers/firewallRules@2023-08-01' = if (!empty(learnerPublicIp) && trim(learnerPublicIp) != '0.0.0.0') {
  parent: server
  name: 'course-learner-ip'
  properties: {
    startIpAddress: trim(learnerPublicIp)
    endIpAddress: trim(learnerPublicIp)
  }
}

var filteredIps = filter(map(appOutboundIps, ip => trim(ip)), ip => !empty(ip) && ip != '0.0.0.0')

resource appIps 'Microsoft.Sql/servers/firewallRules@2023-08-01' = [for ip in union(filteredIps, []): {
  parent: server
  name: 'course-app-${replace(ip, '.', '-')}'
  properties: {
    startIpAddress: ip
    endIpAddress: ip
  }
}]
