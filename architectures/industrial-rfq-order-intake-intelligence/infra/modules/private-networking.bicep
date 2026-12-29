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
  'privatelink.blob.core.windows.net'
  'privatelink.queue.core.windows.net'
  'privatelink.table.core.windows.net'
  'privatelink.servicebus.windows.net'
  'privatelink.search.windows.net'
  'privatelink.redis.azure.net'
  'privatelink.vaultcore.azure.net'
  'privatelink.azurewebsites.net'
]

resource dnsZones 'Microsoft.Network/privateDnsZones@2020-06-01' = [for zoneName in zones: {
  name: zoneName
  location: 'global'
  tags: tags
}]

resource dnsLinks 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2020-06-01' = [for (zoneName, i) in zones: {
  parent: dnsZones[i]
  name: 'link-${uniqueString(vnetId, zoneName)}'
  location: 'global'
  properties: {
    virtualNetwork: {
      id: vnetId
    }
    registrationEnabled: false
  }
}]

resource storageBlobPe 'Microsoft.Network/privateEndpoints@2024-05-01' = {
  name: 'pe-stblob-${uniqueString(storageId)}'
  location: location
  tags: tags
  properties: {
    subnet: { id: privateEndpointSubnetId }
    privateLinkServiceConnections: [
      {
        name: 'storage-blob'
        properties: {
          privateLinkServiceId: storageId
          groupIds: ['blob']
        }
      }
    ]
  }
}
resource storageBlobDns 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: storageBlobPe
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

resource storageQueuePe 'Microsoft.Network/privateEndpoints@2024-05-01' = {
  name: 'pe-stqueue-${uniqueString(storageId)}'
  location: location
  tags: tags
  properties: {
    subnet: { id: privateEndpointSubnetId }
    privateLinkServiceConnections: [
      {
        name: 'storage-queue'
        properties: {
          privateLinkServiceId: storageId
          groupIds: ['queue']
        }
      }
    ]
  }
}
resource storageQueueDns 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: storageQueuePe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'queue'
        properties: { privateDnsZoneId: dnsZones[1].id }
      }
    ]
  }
}

resource storageTablePe 'Microsoft.Network/privateEndpoints@2024-05-01' = {
  name: 'pe-sttable-${uniqueString(storageId)}'
  location: location
  tags: tags
  properties: {
    subnet: { id: privateEndpointSubnetId }
    privateLinkServiceConnections: [
      {
        name: 'storage-table'
        properties: {
          privateLinkServiceId: storageId
          groupIds: ['table']
        }
      }
    ]
  }
}
resource storageTableDns 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: storageTablePe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'table'
        properties: { privateDnsZoneId: dnsZones[2].id }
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
          groupIds: ['namespace']
        }
      }
    ]
  }
}
resource serviceBusDns 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: serviceBusPe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'servicebus'
        properties: { privateDnsZoneId: dnsZones[3].id }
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
          groupIds: ['searchService']
        }
      }
    ]
  }
}
resource searchDns 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: searchPe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'search'
        properties: { privateDnsZoneId: dnsZones[4].id }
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
          groupIds: ['redisEnterprise']
        }
      }
    ]
  }
}
resource redisDns 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: redisPe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'redis'
        properties: { privateDnsZoneId: dnsZones[5].id }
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
          groupIds: ['vault']
        }
      }
    ]
  }
}
resource keyVaultDns 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: keyVaultPe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'vault'
        properties: { privateDnsZoneId: dnsZones[6].id }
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
          groupIds: ['sites']
        }
      }
    ]
  }
}
resource functionDns 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01' = {
  parent: functionPe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'web'
        properties: { privateDnsZoneId: dnsZones[7].id }
      }
    ]
  }
}
