using '../main.bicep'

param environment = 'dev'
param location = 'swedencentral'
param uniqueSuffix = 'dev01'
param deploySearch = true
param deployRedis = true
param searchSku = 'basic'
param redisSku = 'Balanced_B0'
