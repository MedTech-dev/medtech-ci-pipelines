@description('Deployment location')
param location string = 'westeurope'
@description('Function App name')
param functionAppName string = 'vdf-rca-get-redmine-tickets-func'
@description('Storage account name (must be globally unique)')
param storageAccountName string = toLower('${functionAppName}sa')
@description('Create Service Bus namespace?')
param createServiceBus bool = true
@description('Service Bus namespace name')
param serviceBusName string = '${functionAppName}-sb'
@description('Create Key Vault?')
param createKeyVault bool = true
@description('Key Vault name')
param keyVaultName string = '${functionAppName}-kv'
@description('Comma-separated queue names (if createServiceBus and createQueues true)')
param queues array = []

// Storage Account
resource storage 'Microsoft.Storage/storageAccounts@2021-09-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: true
  }
}

// Application Insights
resource appInsights 'microsoft.insights/components@2020-02-02' = {
  name: '${functionAppName}-ai'
  location: location
  kind: 'web'
  properties: {
    Application_Type: 'web'
  }
}

// Consumption plan (Dynamic/Y1)
resource plan 'Microsoft.Web/serverfarms@2021-02-01' = {
  name: '${functionAppName}-plan'
  location: location
  sku: {
    name: 'Y1'
    tier: 'Dynamic'
  }
  kind: 'functionapp'
  properties: {}
}

// Function App (Linux, Python 3.9)
resource functionApp 'Microsoft.Web/sites@2021-02-01' = {
  name: functionAppName
  location: location
  kind: 'functionapp,linux'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: plan.id
    siteConfig: {
      linuxFxVersion: 'Python|3.9'
      alwaysOn: false
      appSettings: [
        {
          name: 'FUNCTIONS_WORKER_RUNTIME'
          value: 'python'
        }
        {
          name: 'WEBSITE_RUN_FROM_PACKAGE'
          value: '1'
        }
        {
          name: 'APPINSIGHTS_INSTRUMENTATIONKEY'
          value: appInsights.properties.InstrumentationKey
        }
      ]
    }
  }
  dependsOn: [plan, appInsights, storage]
}

// Optional: Service Bus namespace and queues
resource sbNamespace 'Microsoft.ServiceBus/namespaces@2021-06-01-preview' = if (createServiceBus) {
  name: serviceBusName
  location: location
  sku: {
    name: 'Standard'
    tier: 'Standard'
  }
  properties: {}
}

resource defaultSbKey 'Microsoft.ServiceBus/namespaces/authorizationRules@2021-06-01-preview' = if (createServiceBus) {
  name: '${sbNamespace.name}/RootManageSharedAccessKey'
  properties: {
    rights: [ 'Listen', 'Send', 'Manage' ]
  }
  dependsOn: [sbNamespace]
}

// Queues (optional) - create any names passed in 'queues' array
var queueResources = [for q in queues: {
  name: q
}]

resource sbQueues 'Microsoft.ServiceBus/namespaces/queues@2021-06-01-preview' = if (createServiceBus && length(queues) > 0) [for q in queueResources: {
  name: '${sbNamespace.name}/${q.name}'
  properties: {}
  dependsOn: [sbNamespace]
}]

// Optional: Key Vault (basic, with access policy for Function identity)
resource keyVault 'Microsoft.KeyVault/vaults@2021-06-01-preview' = if (createKeyVault) {
  name: keyVaultName
  location: location
  properties: {
    tenantId: subscription().tenantId
    sku: {
      family: 'A'
      name: 'standard'
    }
    enablePurgeProtection: false
    accessPolicies: [
      {
        tenantId: subscription().tenantId
        objectId: functionApp.identity.principalId
        permissions: {
          secrets: [ 'get', 'list', 'set' ]
        }
      }
    ]
  }
  dependsOn: [functionApp]
}

output functionAppName string = functionApp.name
output functionAppPrincipalId string = functionApp.identity.principalId
output storageAccountName string = storage.name
output appInsightsName string = appInsights.name
output serviceBusNamespaceName string = createServiceBus ? sbNamespace.name : ''
output keyVaultUri string = createKeyVault ? keyVault.properties.vaultUri : ''

// Notes output
output deploymentNotes string = 'After deployment: set REDMINE_API_KEY in Key Vault (if created) and add app setting REDMINE_API_KEY with reference to the Key Vault secret or use Managed Identity to fetch at runtime. The workflow will deploy code package to the Function App.'
