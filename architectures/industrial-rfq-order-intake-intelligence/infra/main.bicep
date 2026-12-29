targetScope = 'resourceGroup'

@description('Short workload identifier used in resource names.')
@minLength(3)
@maxLength(10)
param workload string = 'rfq'

@description('Environment name.')
@allowed(['dev', 'test', 'prod'])
param environment string

@description('Azure region. Confirm regional availability and SKU support.')
param location string = resourceGroup().location

@description('Unique suffix; must keep resource names globally unique.')
@minLength(3)
@maxLength(8)
param uniqueSuffix string

@description('Azure AI Search SKU. Validate capacity and feature requirements.')
@allowed(['basic', 'standard', 'standard2'])
param searchSku string = environment == 'prod' ? 'standard' : 'basic'

@description('Azure Managed Redis SKU. Validate availability and workload capacity.')
@allowed(['Balanced_B0', 'Balanced_B5', 'Balanced_B10'])
param redisSku string = environment == 'prod' ? 'Balanced_B5' : 'Balanced_B0'

param tags object = {
  workload: 'industrial-rfq-order-intake'
  environment: environment
  managedBy: 'bicep'
  portfolio: 'reference-architecture'
}

var baseName = '${workload}-${environment}-${uniqueSuffix}'
var commonTags = union(tags, {
  workload: 'industrial-rfq-order-intake'
  environment: environment
})

module network './modules/network.bicep' = {
  name: 'network-${baseName}'
  params: {
    location: location
    vnetName: 'vnet-${baseName}'
    tags: commonTags
  }
}

module storage './modules/storage.bicep' = {
  name: 'storage-${baseName}'
  params: {
    location: location
    storageName: take(replace('st${workload}${environment}${uniqueSuffix}', '-', ''), 24)
    tags: commonTags
  }
}

module messaging './modules/service-bus.bicep' = {
  name: 'messaging-${baseName}'
  params: {
    location: location
    namespaceName: 'sb-${baseName}'
    environment: environment
    tags: commonTags
  }
}

module search './modules/ai-search.bicep' = {
  name: 'search-${baseName}'
  params: {
    location: location
    serviceName: 'srch-${baseName}'
    sku: searchSku
    tags: commonTags
  }
}

module redis './modules/managed-redis.bicep' = {
  name: 'redis-${baseName}'
  params: {
    location: location
    clusterName: 'redis-${baseName}'
    skuName: redisSku
    functionPrincipalId: functionApp.outputs.principalId
    environment: environment
    tags: commonTags
  }
}

module vault './modules/key-vault.bicep' = {
  name: 'vault-${baseName}'
  params: {
    location: location
    vaultName: 'kv-${baseName}'
    tags: commonTags
  }
}

module monitoring './modules/monitoring.bicep' = {
  name: 'monitoring-${baseName}'
  params: {
    location: location
    workspaceName: 'log-${baseName}'
    appInsightsName: 'appi-${baseName}'
    tags: commonTags
  }
}

module functionApp './modules/function-app.bicep' = {
  name: 'function-${baseName}'
  params: {
    location: location
    functionAppName: 'func-${baseName}'
    planName: 'plan-${baseName}'
    storageAccountName: storage.outputs.storageAccountName
    deploymentContainerUrl: '${storage.outputs.blobEndpoint}${storage.outputs.deploymentContainerName}'
    functionIntegrationSubnetId: network.outputs.functionIntegrationSubnetId
    appInsightsConnectionString: monitoring.outputs.appInsightsConnectionString
    keyVaultUri: vault.outputs.vaultUri
    environment: environment
    tags: commonTags
  }
}

module privateNetworking './modules/private-networking.bicep' = {
  name: 'private-networking-${baseName}'
  params: {
    location: location
    vnetId: network.outputs.vnetId
    privateEndpointSubnetId: network.outputs.privateEndpointSubnetId
    storageId: storage.outputs.storageAccountId
    serviceBusId: messaging.outputs.namespaceId
    searchId: search.outputs.serviceId
    redisId: redis.outputs.clusterId
    keyVaultId: vault.outputs.vaultId
    functionAppId: functionApp.outputs.functionAppId
    tags: commonTags
  }
}

module rbac './modules/role-assignments.bicep' = {
  name: 'rbac-${baseName}'
  params: {
    functionPrincipalId: functionApp.outputs.principalId
    storageName: storage.outputs.storageAccountName
    serviceBusNamespaceName: messaging.outputs.namespaceName
    searchServiceName: search.outputs.serviceName
    keyVaultName: vault.outputs.vaultName
    appInsightsName: monitoring.outputs.appInsightsName
  }
}

module diagnostics './modules/diagnostics.bicep' = {
  name: 'diagnostics-${baseName}'
  params: {
    workspaceId: monitoring.outputs.workspaceId
    storageName: storage.outputs.storageAccountName
    serviceBusNamespaceName: messaging.outputs.namespaceName
    searchServiceName: search.outputs.serviceName
    redisClusterName: redis.outputs.clusterName
    keyVaultName: vault.outputs.vaultName
    functionAppName: functionApp.outputs.functionAppName
  }
}

output deploymentSummary object = {
  environment: environment
  region: location
  virtualNetwork: network.outputs.vnetName
  storageAccount: storage.outputs.storageAccountName
  serviceBusNamespace: messaging.outputs.namespaceName
  searchService: search.outputs.serviceName
  managedRedis: redis.outputs.clusterName
  keyVault: vault.outputs.vaultName
  logAnalyticsWorkspace: monitoring.outputs.workspaceName
  applicationInsights: monitoring.outputs.appInsightsName
  functionApp: functionApp.outputs.functionAppName
  functionManagedIdentityPrincipalId: functionApp.outputs.principalId
}
