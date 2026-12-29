using '../main.bicep'

param environment = 'prod'
param location = 'swedencentral'
param uniqueSuffix = 'prd01'
param deploySearch = true
param deployRedis = true
param searchSku = 'standard'
param redisSku = 'Balanced_B5'
