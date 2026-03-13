# Mem0 MCP Server on Azure Container Apps

A personal [Mem0](https://mem0.ai) MCP server deployed to Azure Container Apps, giving Claude persistent memory across web, desktop, and mobile.

## Architecture

```
Claude (web/desktop/mobile)
  → Claude.ai Custom Connector (HTTPS)
    → Azure Container Apps (mem0-mcp-server)
      → Mem0 Cloud API (app.mem0.ai)
        → Memory storage & semantic search
```

- **Container image**: Built from PyPI `mem0-mcp-server`, hosted on ghcr.io
- **Infrastructure**: Azure Bicep, deployed via GitHub Actions with OIDC auth
- **Scale**: 0–1 replicas (scale-to-zero when idle, no charges)
- **Region**: North Europe (Dublin)

## Prerequisites

1. **Azure account** with an active subscription ([sign up](https://azure.microsoft.com))
2. **Mem0 account** — get an API key from [app.mem0.ai/settings/api-keys](https://app.mem0.ai/settings/api-keys)
3. **Azure CLI** — `brew install azure-cli`
4. **GitHub account** with this repo (public, for free ghcr.io image pulls)

## Setup

### 1. Azure AD App Registration (OIDC for GitHub Actions)

```bash
az login

# Create app registration
az ad app create --display-name "mem0-mcp-github-deploy"
# Note the appId (CLIENT_ID) and id (OBJECT_ID) from output

# Create service principal
az ad sp create --id <APP_ID>

# Assign Contributor role
az role assignment create \
  --assignee <APP_ID> \
  --role Contributor \
  --scope /subscriptions/<SUBSCRIPTION_ID>

# Create federated credential for GitHub Actions
az ad app federated-credential create \
  --id <OBJECT_ID> \
  --parameters '{
    "name": "github-main-branch",
    "issuer": "https://token.actions.githubusercontent.com",
    "subject": "repo:<GITHUB_USERNAME>/mem0-mcp-azure:ref:refs/heads/main",
    "audiences": ["api://AzureADTokenExchange"]
  }'
```

### 2. GitHub Secrets and Variables

Add **secrets** under **Settings → Secrets and variables → Actions → Secrets tab**:

| Secret | Value |
|--------|-------|
| `AZURE_CLIENT_ID` | `appId` from step 1 |
| `AZURE_TENANT_ID` | `az account show --query tenantId -o tsv` |
| `AZURE_SUBSCRIPTION_ID` | `az account show --query id -o tsv` |
| `MEM0_API_KEY` | Your Mem0 API key |

Add **variables** under **Settings → Secrets and variables → Actions → Variables tab**:

| Variable | Value |
|----------|-------|
| `MEM0_DEFAULT_USER_ID` | Your preferred user ID (e.g. `sheamus`) |

### 3. Deploy

Push to `main` — GitHub Actions will build the image, push to ghcr.io, and deploy the Bicep templates.

```bash
git push origin main
```

The workflow outputs the app URL. You can also find it in the Azure portal under your Container App's ingress settings.

### 4. Connect to Claude

**Claude.ai (web/mobile):**
Settings → Connectors → Add Custom Connector → enter your app URL

**Claude Desktop:**
Add to `~/Library/Application Support/Claude/claude_desktop_config.json`:
```json
{
  "mcpServers": {
    "mem0": {
      "url": "https://<YOUR_APP_FQDN>/mcp/"
    }
  }
}
```

## Local Development

```bash
# Copy env template and fill in your values
cp env.example .env

# Run with Docker
docker build -t mem0-mcp .
docker run --env-file .env -p 8081:8081 mem0-mcp
```

## Project Structure

```
├── .github/workflows/deploy.yml    # CI/CD: build → ghcr.io → Azure
├── infra/
│   ├── main.bicep                  # Orchestrator
│   ├── main.bicepparam             # Default parameters
│   └── modules/
│       ├── environment.bicep       # Container Apps Environment (no Log Analytics)
│       └── container-app.bicep     # Container App with scale-to-zero
├── Dockerfile                      # Installs mem0-mcp-server from PyPI
└── env.example                     # Environment variable template
```

## Cost

Stays within Azure Container Apps free tier:
- 180,000 vCPU-seconds/month (~50 hours compute)
- 360,000 GiB-seconds/month (~100 hours memory)
- 2 million HTTP requests/month
- Scale-to-zero means no charges when idle
- Log Analytics disabled to avoid storage charges

## Phase 2 (Future)

- Add authentication (Azure Easy Auth or API key middleware)
- Custom domain
- Monitoring/alerting within free tier limits
