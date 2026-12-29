targetScope = 'resourceGroup'

param location string
param namespaceName string
@allowed([
  'dev'
  'test'
  'prod'
])
param environment string
param tags object = {}

resource namespace 'Microsoft.ServiceBus/namespaces@2024-01-01' = {
  name: namespaceName
  location: location
  tags: tags
  sku: {
    name: environment == 'prod' ? 'Premium' : 'Standard'
    tier: environment == 'prod' ? 'Premium' : 'Standard'
  }
  properties: {
    minimumTlsVersion: '1.2'
    publicNetworkAccess: 'Disabled'
    disableLocalAuth: true
  }
}

resource intakeQueue 'Microsoft.ServiceBus/namespaces/queues@2024-01-01' = {
  parent: namespace
  name: 'intake-submissions'
  properties: {
    lockDuration: 'PT2M'
    maxDeliveryCount: 10
    deadLetteringOnMessageExpiration: true
    requiresDuplicateDetection: true
    duplicateDetectionHistoryTimeWindow: 'PT10M'
    defaultMessageTimeToLive: 'P7D'
    enablePartitioning: false
  }
}

resource processingQueue 'Microsoft.ServiceBus/namespaces/queues@2024-01-01' = {
  parent: namespace
  name: 'document-processing'
  properties: {
    lockDuration: 'PT5M'
    maxDeliveryCount: 8
    deadLetteringOnMessageExpiration: true
    defaultMessageTimeToLive: 'P3D'
  }
}

output namespaceName string = namespace.name
output namespaceId string = namespace.id
output intakeQueueId string = intakeQueue.id
output processingQueueId string = processingQueue.id
