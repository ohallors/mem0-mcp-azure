targetScope = 'resourceGroup'

@description('Location for all resources')
param location string = 'northeurope'

@description('Base name for resources')
param appName string = 'mem0-mcp'

@description('Container image to deploy (full ghcr.io path with tag)')
param containerImage string

@secure()
@description('Mem0 API key from app.mem0.ai')
param mem0ApiKey string

@description('Default user ID for Mem0 memories')
param mem0DefaultUserId string

module environment 'modules/environment.bicep' = {
  name: 'environment'
  params: {
    location: location
    environmentName: '${appName}-env'
  }
}

module containerApp 'modules/container-app.bicep' = {
  name: 'container-app'
  params: {
    location: location
    appName: appName
    environmentId: environment.outputs.environmentId
    containerImage: containerImage
    mem0ApiKey: mem0ApiKey
    mem0DefaultUserId: mem0DefaultUserId
  }
}

@description('The full URL of the deployed MCP server')
output appUrl string = containerApp.outputs.appUrl

@description('The FQDN of the deployed container app')
output fqdn string = containerApp.outputs.fqdn
