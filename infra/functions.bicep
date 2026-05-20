@description('リソースの名前に付けるユニークな文字列。英数字のみで入力。')
@maxLength(14)
param namePrefix string

var location = resourceGroup().location
var storageAccountName = 'st${toLower(namePrefix)}${substring(uniqueString(toLower(namePrefix), resourceGroup().id, deployment().name), 0, 5)}'
var appServicePlanName = 'plan-${toLower(namePrefix)}-${substring(uniqueString(toLower(namePrefix), resourceGroup().id, deployment().name), 0, 5)}'
var functionAppName = 'func-${toLower(namePrefix)}-${substring(uniqueString(toLower(namePrefix), resourceGroup().id, deployment().name), 0, 5)}'
var deploymentContainer = 'function-deployments'
var accessTier = 'Hot'
var allowBlobPublicAccess = false
var allowCrossTenantReplication = true
var allowSharedKeyAccess = true
var containers = [
  {
    name: deploymentContainer
    publicAccess: 'None'
  }
]
var defaultToOAuthAuthentication = false
var deleteRetentionPolicy = {}
var dnsEndpointType = 'Standard'
var kind = 'StorageV2'
var minimumTlsVersion = 'TLS1_2'
var networkAcls = {
  bypass: 'AzureServices'
  defaultAction: 'Allow'
}
var publicNetworkAccess = 'Enabled'
var sku = { name: 'Standard_LRS' }

resource storage 'Microsoft.Storage/storageAccounts@2024-01-01' = {
  name: storageAccountName
  location: location
  kind: kind
  sku: sku
  properties: {
    accessTier: accessTier
    allowBlobPublicAccess: allowBlobPublicAccess
    allowCrossTenantReplication: allowCrossTenantReplication
    allowSharedKeyAccess: allowSharedKeyAccess
    defaultToOAuthAuthentication: defaultToOAuthAuthentication
    dnsEndpointType: dnsEndpointType
    minimumTlsVersion: minimumTlsVersion
    networkAcls: networkAcls
    publicNetworkAccess: publicNetworkAccess
  }

  resource blobServices 'blobServices' = {
    name: 'default'
    properties: {
      deleteRetentionPolicy: deleteRetentionPolicy
    }
    resource container 'containers' = [for container in containers: {
      name: container.name
      properties: {
        publicAccess: contains(container, 'publicAccess') ? container.publicAccess : 'None'
      }
    }]
  }
}


resource appServicePlan 'Microsoft.Web/serverfarms@2024-04-01' = {
  name: appServicePlanName
  location: location
  kind: 'functionapp'
  sku: {
    name: 'FC1'
    tier: 'FlexConsumption'
  }
  properties: {
    reserved: true
  }
}

resource functionApp 'Microsoft.Web/sites@2024-04-01' = {
  name: functionAppName
  location: location
  kind: 'functionapp,linux'
  properties: {
    serverFarmId: appServicePlan.id
    siteConfig: {
      appSettings: [
        {
          name: 'AzureWebJobsStorage'
          value: 'DefaultEndpointsProtocol=https;AccountName=${storageAccountName};EndpointSuffix=${environment().suffixes.storage};AccountKey=${storage.listKeys().keys[0].value}'
        }
        {
          name: 'DEPLOYMENT_STORAGE_CONNECTION_STRING'
          value: 'DefaultEndpointsProtocol=https;AccountName=${storageAccountName};EndpointSuffix=${environment().suffixes.storage};AccountKey=${storage.listKeys().keys[0].value}'
        }
      ]
    }
    functionAppConfig: {
      deployment: {
        storage: {
          type: 'blobContainer'
          value: '${storage.properties.primaryEndpoints.blob}${deploymentContainer}'
          authentication: {
            type: 'storageaccountconnectionstring'
            storageAccountConnectionStringName: 'DEPLOYMENT_STORAGE_CONNECTION_STRING'
          }
        }
      }
      runtime: {
        name: 'node'
        version: '20'
      }
      scaleAndConcurrency: {
        maximumInstanceCount: 100
        instanceMemoryMB: 2048
      }
    }
    httpsOnly: true
  }
}

