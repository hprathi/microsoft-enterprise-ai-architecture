targetScope = 'resourceGroup'
param location string
param vnetId string
param privateEndpointSubnetId string
param storageId string
param serviceBusId string
param searchId string
param redisId string
param keyVaultId string
param functionAppId string
param tags object = {}

var zones = [
  { name: 'privatelink.blob.core.windows.net', key: 'blob' }
  { name: 'privatelink.servicebus.windows.net', key: 'servicebus' }
  { name: 'privatelink.search.windows.net', key: 'search' }
  { name: 'privatelink.redis.azure.net', key: 'redis' }
  { name: 'privatelink.vaultcore.azure.net', key: 'vault' }
  { name: 'privatelink.azurewebsites.net', key: 'web' }
]

resource dnsZones 'Microsoft.Network/privateDnsZones@2020-06-01' = [for zone in zones: {
  name: zone.name
  location: 'global'
  tags: tags
}]

resource dnsLinks 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2020-06-01' = [for (zone, i) in zones: {
  parent: dnsZones[i]
  name: 'link-${uniqueString(vnetId, zone.key)}'
  location: 'global'
  properties: {
    virtualNetwork: {
      id: vnetId
    }
    registrationEnabled: false
  }
}]

resource storagePe 'Microsoft.Network/privateEndpoints@2024-05-01' = {
  name: 'pe-storage-${uniqueString(storageId)}'
  location: location
  tags: tags
  properties: {
    subnet: { id: privateEndpointSubnetId }
    privateLinkServiceConnections: [
      {
        name: 'storage-blob'
        properties: {
          privateLinkServiceId: storageId
          groupIds: [ 'blob' ]
        }
      }
    ]
  }
}

resource storageDnsGroup 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: storagePe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'blob'
        properties: { privateDnsZoneId: dnsZones[0].id }
      }
    ]
  }
}

resource serviceBusPe 'Microsoft.Network/privateEndpoints@2024-05-01' = {
  name: 'pe-sb-${uniqueString(serviceBusId)}'
  location: location
  tags: tags
  properties: {
    subnet: { id: privateEndpointSubnetId }
    privateLinkServiceConnections: [
      {
        name: 'servicebus'
        properties: {
          privateLinkServiceId: serviceBusId
          groupIds: [ 'namespace' ]
        }
      }
    ]
  }
}

resource serviceBusDnsGroup 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: serviceBusPe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'servicebus'
        properties: { privateDnsZoneId: dnsZones[1].id }
      }
    ]
  }
}

resource searchPe 'Microsoft.Network/privateEndpoints@2024-05-01' = {
  name: 'pe-search-${uniqueString(searchId)}'
  location: location
  tags: tags
  properties: {
    subnet: { id: privateEndpointSubnetId }
    privateLinkServiceConnections: [
      {
        name: 'search'
        properties: {
          privateLinkServiceId: searchId
          groupIds: [ 'searchService' ]
        }
      }
    ]
  }
}

resource searchDnsGroup 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: searchPe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'search'
        properties: { privateDnsZoneId: dnsZones[2].id }
      }
    ]
  }
}

resource redisPe 'Microsoft.Network/privateEndpoints@2024-05-01' = {
  name: 'pe-redis-${uniqueString(redisId)}'
  location: location
  tags: tags
  properties: {
    subnet: { id: privateEndpointSubnetId }
    privateLinkServiceConnections: [
      {
        name: 'redisEnterprise'
        properties: {
          privateLinkServiceId: redisId
          groupIds: [ 'redisEnterprise' ]
        }
      }
    ]
  }
}

resource redisDnsGroup 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: redisPe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'redis'
        properties: { privateDnsZoneId: dnsZones[3].id }
      }
    ]
  }
}

resource keyVaultPe 'Microsoft.Network/privateEndpoints@2024-05-01' = {
  name: 'pe-kv-${uniqueString(keyVaultId)}'
  location: location
  tags: tags
  properties: {
    subnet: { id: privateEndpointSubnetId }
    privateLinkServiceConnections: [
      {
        name: 'vault'
        properties: {
          privateLinkServiceId: keyVaultId
          groupIds: [ 'vault' ]
        }
      }
    ]
  }
}

resource keyVaultDnsGroup 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: keyVaultPe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'vault'
        properties: { privateDnsZoneId: dnsZones[4].id }
      }
    ]
  }
}

resource functionPe 'Microsoft.Network/privateEndpoints@2024-05-01' = {
  name: 'pe-function-${uniqueString(functionAppId)}'
  location: location
  tags: tags
  properties: {
    subnet: { id: privateEndpointSubnetId }
    privateLinkServiceConnections: [
      {
        name: 'sites'
        properties: {
          privateLinkServiceId: functionAppId
          groupIds: [ 'sites' ]
        }
      }
    ]
  }
}

resource functionDnsGroup 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: functionPe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'web'
        properties: { privateDnsZoneId: dnsZones[5].id }
      }
    ]
  }
}
