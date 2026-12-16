@description('Environment name')
param env string = 'dev'
param location string = resourceGroup().location

resource storage 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: 'lakehouse${env}${uniqueString(resourceGroup().id)}'
  location: location
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
  properties: { isHnsEnabled: true }   // ADLS Gen2
}

resource adf 'Microsoft.DataFactory/factories@2018-06-01' = {
  name: 'adf-lakehouse-${env}'
  location: location
  identity: { type: 'SystemAssigned' }
}

resource synapse 'Microsoft.Synapse/workspaces@2021-06-01' = {
  name: 'syn-lakehouse-${env}'
  location: location
  properties: {
    defaultDataLakeStorage: {
      accountUrl: 'https://${storage.name}.dfs.core.windows.net'
      filesystem: 'gold'
    }
  }
}
