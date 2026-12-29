targetScope = 'resourceGroup'

@description('Short workload identifier used in resource names.')
@minLength(3)
@maxLength(10)
param workload string = 'rfq'

@description('Environment name: dev, test or prod.')
@allowed([
  'dev'
  'test'
  'prod'
])
param environment string

@description('Azure region. Confirm regional availability for every selected service.')
param location string = resourceGroup().location

@description('Unique suffix to avoid global naming collisions.')
@minLength(3)
@maxLength(8)
param uniqueSuffix string

@description('Deploy Azure AI Search.')
param deploySearch bool = true

@description('Deploy Azure Managed Redis. Use a workload-validated SKU before production.')
param deployRedis bool = true

@description('Search SKU. Basic is a cost-conscious non-production starting point; validate features and capacity.')
@allowed([
  'basic'
  'standard'
  'standard2'
])
param searchSku string = environment == 'prod' ? 'standard' : 'basic'

@description('Azure Managed Redis SKU. Validate capacity, availability and price in the target region.')
@allowed([
  'Balanced_B0'
  'Balanced_B5'
  'Balanced_B10'
])
param redisSku string = environment == 'prod' ? 'Balanced_B5' : 'Balanced_B0'

@description('Tags applied to resources.')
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

module search './modules/ai-search.bicep' = if (deploySearch) {
  name: 'search-${baseName}'
  params: {
    location: location
    serviceName: 'srch-${baseName}'
    sku: searchSku
    tags: commonTags
  }
}

module redis './modules/managed-redis.bicep' = if (deployRedis) {
  name: 'redis-${baseName}'
  params: {
    location: location
    clusterName: 'redis-${baseName}'
    skuName: redisSku
    environment: environment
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
    environment: environment
    tags: commonTags
  }
}

output resourceNames object = {
  network: network.outputs.vnetName
  storage: storage.outputs.storageAccountName
  serviceBus: messaging.outputs.namespaceName
  search: deploySearch ? search.outputs.serviceName : ''
  managedRedis: deployRedis ? redis.outputs.clusterName : ''
  functionApp: functionApp.outputs.functionAppName
}
