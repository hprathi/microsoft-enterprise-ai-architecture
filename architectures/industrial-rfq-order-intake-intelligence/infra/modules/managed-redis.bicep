targetScope = 'resourceGroup'
param location string
param clusterName string
param skuName string
param functionPrincipalId string
@allowed(['dev', 'test', 'prod'])
param environment string
param tags object = {}

resource redis 'Microsoft.Cache/redisEnterprise@2025-07-01' = {
  name: clusterName
  location: location
  tags: tags
  sku: {
    name: skuName
  }
  properties: {
    minimumTlsVersion: '1.2'
    highAvailability: environment == 'prod' ? 'Enabled' : 'Disabled'
    publicNetworkAccess: 'Disabled'
    encryption: {}
  }
}

resource database 'Microsoft.Cache/redisEnterprise/databases@2025-07-01' = {
  parent: redis
  name: 'default'
  properties: {
    accessKeysAuthentication: 'Disabled'
    clientProtocol: 'Encrypted'
    port: 10000
    clusteringPolicy: 'OSSCluster'
    evictionPolicy: 'VolatileLRU'
    modules: []
    persistence: {
      aofEnabled: false
      rdbEnabled: false
    }
  }
}

resource functionCacheAccess 'Microsoft.Cache/redisEnterprise/databases/accessPolicyAssignments@2025-07-01' = {
  parent: database
  name: 'functionapp'
  properties: {
    accessPolicyName: 'default'
    user: {
      objectId: functionPrincipalId
    }
  }
}

output clusterName string = redis.name
output clusterId string = redis.id
output databaseId string = database.id
