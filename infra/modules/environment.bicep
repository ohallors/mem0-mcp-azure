@description('Location for the environment')
param location string

@description('Name of the Container Apps environment')
param environmentName string

resource environment 'Microsoft.App/managedEnvironments@2024-03-01' = {
  name: environmentName
  location: location
  properties: {
    appLogsConfiguration: {
      destination: '' // No log storage — avoids Log Analytics charges
    }
  }
}

@description('Resource ID of the managed environment')
output environmentId string = environment.id
