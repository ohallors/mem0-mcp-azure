using './main.bicep'

param location = 'northeurope'
param appName = 'mem0-mcp'

// containerImage, mem0ApiKey, and mem0DefaultUserId are passed via CLI at deployment time.
// See .github/workflows/deploy.yml — they come from GitHub secrets and variables.
