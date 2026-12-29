# Infrastructure as Code — Bicep deployment foundation

**Status:** reference implementation committed; Bicep build and Azure ARM validation are delegated to GitHub Actions / the target subscription. No Azure resources have been deployed by this repository update.
**Scope:** resource-group deployment for the Industrial RFQ & Order Intake Intelligence reference architecture.

## Structure

- `main.bicep` — composes the environment deployment.
- `modules/network.bicep` — workload VNet, private endpoint subnet and Flex Consumption integration subnet.
- `modules/storage.bicep` — private StorageV2 account, intake originals container and Flex deployment package container.
- `modules/service-bus.bicep` — Entra-only namespace and durable processing queues.
- `modules/ai-search.bicep` — Azure AI Search with managed identity and Entra authentication.
- `modules/managed-redis.bicep` — Azure Managed Redis, HA for Prod, TLS, OSS clustering and cache eviction.
- `modules/key-vault.bicep` — RBAC-authorized Key Vault, soft delete and purge protection.
- `modules/monitoring.bicep` — Log Analytics and Application Insights.
- `modules/function-app.bicep` — Linux Azure Functions on Flex Consumption, private networking, managed identity and package deployment storage.
- `modules/private-networking.bicep` — private endpoints and private DNS for Storage Blob/Queue/Table, Service Bus, Search, Redis, Key Vault and Functions.
- `modules/role-assignments.bicep` — workload identity data-plane role assignments.
- `modules/diagnostics.bicep` — service diagnostic settings to Log Analytics.
- `OPERATIONS-AND-SECURITY.md` — OIDC, network tests, identity configuration and operational assurance.
- `budget.bicep` and `COST-AND-GOVERNANCE.md` — optional resource-group monthly budget and governance guidance.
- `parameters/dev.bicepparam`, `parameters/prod.bicepparam` — environment examples.

## Prerequisites

- Azure CLI with current Bicep support.
- Subscription and pre-created resource group.
- Region with availability for all selected service SKUs and private networking features.
- Register resource providers before deployment:

```bash
az provider register --namespace Microsoft.Network
az provider register --namespace Microsoft.Storage
az provider register --namespace Microsoft.ServiceBus
az provider register --namespace Microsoft.Search
az provider register --namespace Microsoft.Cache
az provider register --namespace Microsoft.KeyVault
az provider register --namespace Microsoft.OperationalInsights
az provider register --namespace Microsoft.Insights
az provider register --namespace Microsoft.Web
az provider register --namespace Microsoft.App
```

The Flex Consumption integration subnet is delegated to `Microsoft.App/environments` and must be sized for the expected number of apps. A /24 is used here as a conservative reference subnet. The private endpoint subnet is separate.

## Local validation

Run from the repository root:

```bash
az bicep version
az bicep build --file architectures/industrial-rfq-order-intake-intelligence/infra/main.bicep
az deployment group validate \
  --resource-group <resource-group> \
  --template-file architectures/industrial-rfq-order-intake-intelligence/infra/main.bicep \
  --parameters architectures/industrial-rfq-order-intake-intelligence/infra/parameters/dev.bicepparam
```

Review the what-if plan before deploying:

```bash
az deployment group what-if \
  --resource-group <resource-group> \
  --template-file architectures/industrial-rfq-order-intake-intelligence/infra/main.bicep \
  --parameters architectures/industrial-rfq-order-intake-intelligence/infra/parameters/dev.bicepparam
```

## GitHub Actions

- `.github/workflows/project-07-bicep-build.yml` compiles the main Bicep template on infrastructure pushes.
- `.github/workflows/project-07-infra-deploy.yml` supports manual Dev/Prod ARM validation and what-if, with optional deployment.
- Configure GitHub Environments `dev` and `prod`, OIDC federation and environment secrets/variables as described in [Operations and Security](OPERATIONS-AND-SECURITY.md).
- Production must require reviewers. The pipeline does not create Entra applications, federated credentials, subscriptions or resource groups.

## Important service-specific considerations

1. **Flex Consumption:** uses FC1, .NET isolated 8.0, a Blob deployment container and system-assigned identity. This avoids the Azure Files content-share dependency of an Elastic Premium design. Flex VNet integration uses the `Microsoft.App/environments` delegated subnet; private endpoint is for inbound access.
2. **Functions host storage:** the Functions runtime requires Blob, Queue and Table endpoints. Private endpoints and private DNS zones are created for all three. Identity-based host storage permissions are assigned.
3. **Azure Managed Redis:** Entra authentication is enabled by default for new caches, but the Function App identity must still be added as a Redis user on the cache's Authentication blade. The service's Redis user assignment is a separate data-plane authorization step and is documented in Operations and Security. Use TLS and refresh tokens before expiry.
4. **Search:** Search Index Data Contributor is assigned to the combined prototype worker to support indexing and query operations. A production design should separate index ingestion and query identities; query-only workers should use Search Index Data Reader.
5. **Private endpoints:** public network access is disabled on the supported resources. Validate DNS resolution from the Function integration subnet. For Redis, use the standard cache FQDN and port 10000; do not hard-code the private-link hostname.
6. **Observability:** Log Analytics, Application Insights, and diagnostic settings are provisioned. Validate service log category availability during ARM validation. Configure alert thresholds and an Action Group with approved notification destinations in the target tenant.
7. **Governance:** apply subscription/management-group policies, resource locks, cost budgets, retention, data residency and backup controls in alignment with the target organisation. The reference does not assign arbitrary cost budgets or alert recipients.

## Optional cost budget

Use `budget.bicep` separately after replacing the illustrative amount and dates in `parameters/budget.bicepparam.example`. Add approved notification recipients to enable budget emails. The amount is interpreted in the subscription billing currency. See [Cost and Governance](COST-AND-GOVERNANCE.md).

## Deployment commands

```bash
az deployment group create \
  --resource-group <resource-group> \
  --template-file architectures/industrial-rfq-order-intake-intelligence/infra/main.bicep \
  --parameters architectures/industrial-rfq-order-intake-intelligence/infra/parameters/dev.bicepparam
```

Deploy only after Bicep build, ARM validation, what-if review, and target-region SKU/price validation.

## What this does not deploy

This is a platform foundation, not a complete running AI solution. It does not create the Foundry project/model deployment, Copilot Studio environment/bot, SharePoint connectors and permission-aware ingestion pipeline, Azure AI Search index schema, Dataverse solution, ERP integration, application code, or a customer-specific network hub. Those are separate application and platform workstreams and must be connected through approved identities and API contracts.

It also does not create Entra federated credentials, GitHub Environment variables/secrets, a Redis user assignment, an alert Action Group with a real recipient, or subscription-level budgets/policy assignments. These require tenant-specific administrator decisions and are explicitly documented rather than guessed.
