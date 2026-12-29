targetScope = 'resourceGroup'

param location string
param serviceName string
@allowed([
  'basic'
  'standard'
  'standard2'
])
param sku string
param tags object = {}

resource search 'Microsoft.Search/searchServices@2025-05-01' = {
  name: serviceName
  location: location
  tags: tags
  sku: {
    name: sku
  }
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    replicaCount: 1
    partitionCount: 1
    hostingMode: 'default'
    publicNetworkAccess: 'Disabled'
    disableLocalAuth: true
    authOptions: {
      aadOrApiKey: {
        aadAuthFailureMode: 'http401WithBearerChallenge'
      }
    }
    semanticSearch: 'free'
  }
}

output serviceName string = search.name
output serviceId string = search.id
output principalId string = search.identity.principalId
