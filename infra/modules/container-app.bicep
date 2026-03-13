@description('Location for the container app')
param location string

@description('Name of the container app')
param appName string

@description('Resource ID of the Container Apps Environment')
param environmentId string

@description('Container image with tag (e.g. ghcr.io/owner/repo:latest)')
param containerImage string

@secure()
@description('Mem0 API key')
param mem0ApiKey string

@description('Default user ID for Mem0 memories')
param mem0DefaultUserId string

resource containerApp 'Microsoft.App/containerApps@2024-03-01' = {
  name: appName
  location: location
  properties: {
    managedEnvironmentId: environmentId
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        targetPort: 8081
        transport: 'http'
        allowInsecure: false
      }
      secrets: [
        {
          name: 'mem0-api-key'
          value: mem0ApiKey
        }
      ]
    }
    template: {
      containers: [
        {
          name: appName
          image: containerImage
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: [
            {
              name: 'MEM0_API_KEY'
              secretRef: 'mem0-api-key'
            }
            {
              name: 'MEM0_DEFAULT_USER_ID'
              value: mem0DefaultUserId
            }
            {
              name: 'PORT'
              value: '8081'
            }
          ]
        }
      ]
      scale: {
        minReplicas: 0
        maxReplicas: 1
        rules: [
          {
            name: 'http-scale'
            http: {
              metadata: {
                concurrentRequests: '10'
              }
            }
          }
        ]
      }
    }
  }
}

@description('The FQDN of the deployed container app')
output fqdn string = containerApp.properties.configuration.ingress.fqdn

@description('The full URL of the deployed container app')
output appUrl string = 'https://${containerApp.properties.configuration.ingress.fqdn}'
