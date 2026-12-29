# Infrastructure as Code — Bicep starter kit

**Status:** illustrative starter kit; not yet validated by an Azure deployment.  
**Scope:** resource-group deployment for the Industrial RFQ & Order Intake Intelligence reference architecture.

## Structure

- `main.bicep` — composes workload modules.
- `modules/network.bicep` — VNet and delegated Functions integration subnet.
- `modules/storage.bicep` — private-by-default storage account and intake container.
- `modules/service-bus.bicep` — namespace and durable processing queues.
- `modules/ai-search.bicep` — Azure AI Search with managed identity and Entra authentication.
- `modules/managed-redis.bicep` — Azure Managed Redis cluster and default database.
- `modules/function-app.bicep` — Linux Functions on Elastic Premium.
- `parameters/dev.bicepparam`, `parameters/prod.bicepparam` — environment examples.

## Prerequisites

- Azure CLI and current Bicep CLI.
- An Azure subscription and a resource group in a region supporting every selected SKU.
- Required resource providers registered: Microsoft.Network, Microsoft.Storage, Microsoft.ServiceBus, Microsoft.Search, Microsoft.Cache and Microsoft.Web.
- Permissions to create resources and role assignments where required.

## Validate before deployment

Run from this directory:

```bash
az bicep version
az bicep build --file main.bicep
az deployment group validate \
  --resource-group <resource-group> \
  --template-file main.bicep \
  --parameters parameters/dev.bicepparam
```

Then review the what-if result:

```bash
az deployment group what-if \
  --resource-group <resource-group> \
  --template-file main.bicep \
  --parameters parameters/dev.bicepparam
```

Deploy only after validation and review:

```bash
az deployment group create \
  --resource-group <resource-group> \
  --template-file main.bicep \
  --parameters parameters/dev.bicepparam
```

## Important implementation gaps — do not treat this as production-ready

1. **Private endpoints and DNS:** the VNet module creates subnets only. Add private endpoints and private DNS zones for Storage, Service Bus, Search, Redis and Functions as appropriate. Confirm each service's supported private-link subresource and DNS zone.
2. **Functions networking:** attach the Function App to the delegated integration subnet and configure its private endpoint/inbound path. Confirm the selected hosting plan and regional networking constraints.
3. **Managed identity RBAC:** grant the Function App only the required data-plane roles for Blob Storage, Service Bus, Search and Key Vault. Add role assignments only after confirming the precise operations required.
4. **Redis access:** validate the selected SKU, zone/HA support, database configuration, Entra authentication, private endpoint and DNS requirements for the target region. Redis is a cache, not a workflow or business system of record.
5. **Service Bus private access:** private networking is not completed by setting public access to Disabled; deploy the private endpoint, DNS and client network path before expecting connectivity.
6. **Storage network access:** public access is disabled. A private endpoint and DNS are required for workloads to reach Blob Storage.
7. **Search network access:** public access is disabled. Configure private endpoint/DNS and the approved indexer or ingestion network path. Search is the retrieval service; do not use Redis as a replacement vector store.
8. **Observability:** add Log Analytics, Application Insights, diagnostic settings, alerts and dashboards.
9. **Secrets and deployment:** use GitHub Actions OIDC/federated credentials, not long-lived client secrets. Keep environment approvals and production deployment permissions separate.
10. **Data protection:** define retention, immutability/legal hold where applicable, malware scanning, backup/recovery and data residency requirements.

## Design notes

- The example uses Elastic Premium for Functions as a predictable VNet-capable starting point. Validate the runtime, scale limits, zone support and cost against the actual workload.
- The example uses system-assigned identity for the Function App and Azure AI Search. Role assignments are intentionally not guessed in this initial cut.
- Storage uses shared-key access disabled. Configure identity-based access and role assignments before application deployment.
- Service Bus local authentication is disabled. Configure Entra ID authentication and role assignments for publishers and consumers.
- Search local authentication is disabled. Use Entra ID data-plane roles.
- Redis uses OSS clustering and no persistence because this architecture treats it as a rebuildable cache. Confirm supported eviction policy and authentication configuration before deployment.
- Dev and Prod parameter files are examples, not a sizing recommendation. Validate SKU availability, quotas, service limits, and cost in the target subscription and region.

## Next infrastructure increments

1. Add private endpoints and private DNS zones.
2. Add Function subnet integration and identity-based RBAC modules.
3. Add Key Vault, Log Analytics, Application Insights and diagnostic settings.
4. Add GitHub Actions validation/what-if/deployment workflow with OIDC.
5. Add environment-specific policy, budgets, alerts and production approval gates.
