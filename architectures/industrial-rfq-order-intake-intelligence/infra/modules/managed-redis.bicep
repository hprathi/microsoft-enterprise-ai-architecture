targetScope = 'resourceGroup'

param location string
param clusterName string
param skuName string
@allowed([
  'dev'
  'test'
  'prod'
])
param environment string
param tags object = {}

resource redis 'Microsoft.Cache/redisEnterprise@2025-04-01' = {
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

resource database 'Microsoft.Cache/redisEnterprise/databases@2025-04-01' = {
  parent: redis
  name: 'default'
  properties: {
    clientProtocol: 'Encrypted'
    port: 10000
    clusteringPolicy: 'OSSCluster'
    evictionPolicy: 'VolatileLRU'
    persistence: {
      aofEnabled: false
      rdbEnabled: false
    }
  }
}

output clusterName string = redis.name
output clusterId string = redis.id
output databaseId string = database.id
