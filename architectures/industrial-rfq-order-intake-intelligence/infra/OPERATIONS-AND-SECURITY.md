# Operations, security and deployment controls

## GitHub Actions OIDC setup

Create an Entra application or user-assigned managed identity for GitHub Actions. Configure a federated identity credential with:

- Issuer: `https://token.actions.githubusercontent.com`
- Audience: `api://AzureADTokenExchange`
- Subject for Dev: `repo:<owner>/<repo>:environment:dev`
- Subject for Prod: `repo:<owner>/<repo>:environment:prod`

Grant the deployment identity only the permissions needed at the target resource group. Resource creation and role assignment require appropriate control-plane permissions; use a separately controlled deployment identity and review the exact permissions with your cloud security team. Do not grant subscription-wide Owner merely to make the pipeline work.

Configure GitHub Environments named `dev` and `prod`. Add environment secret `AZURE_CLIENT_ID` and variables `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, and `AZURE_RESOURCE_GROUP`. Protect Prod with required reviewers and branch restrictions.

The workflow runs Bicep build, ARM validation and what-if. Deployment is opt-in through the manual workflow input. The workflow does not create Entra applications, federated credentials, subscriptions, or resource groups.

## Function hosting and networking

The Function App uses Flex Consumption (FC1), .NET isolated 8.0, a Blob package deployment container and system-assigned managed identity. Flex Consumption is the current recommended serverless Functions hosting model and supports both inbound private endpoints and outbound VNet integration.

The integration subnet is delegated to `Microsoft.App/environments`; it is not the private endpoint subnet. The private endpoint subnet is separate. The Function App uses VNet integration for outbound calls to private PaaS endpoints and a private endpoint for inbound access.

The Functions host storage connection uses identity-based configuration. The host uses Blob, Queue and Table services; private endpoints/DNS and the corresponding data roles are included. Flex code deployment uses a private Blob container and system-assigned identity.

## Network and DNS validation

The deployment creates private endpoints for Blob Storage, Queue Storage, Table Storage, Service Bus, Azure AI Search, Azure Managed Redis, Key Vault and the Function App. It creates private DNS zones and links them to the workload VNet.

From a VM or test runner inside the VNet, verify each normal service hostname resolves to a private IP. Use normal service FQDNs in application configuration; do not hard-code private IP addresses or use `privatelink` hostnames as application endpoints.

For Azure Managed Redis, connect using the documented regional cache hostname and TLS port 10000. Confirm private DNS resolution and Entra authentication from the Function App.

Add NSG/UDR rules only after mapping required service endpoints, platform dependencies and DNS flows. Test private DNS from the actual Functions runtime, not only from an administrator workstation.

## Azure Managed Redis identity bootstrap

The Bicep deployment creates a Redis database, disables access-key authentication, and adds the Function App's system-assigned managed identity through a database access-policy assignment. This uses the stable default Redis access policy, which grants broad command/key access to that identity. The Redis instance is dedicated to this workload; do not share it across unrelated applications or trust boundaries.

For stricter key-pattern permissions, evaluate the current custom Redis ACL access-string API and its support status for the selected region/SKU. The custom access-string capability is currently documented on preview API versions; do not silently make a preview API a production dependency. A dedicated cache per application/security boundary is the conservative baseline.

Configure the .NET Redis client to obtain an Entra token for `https://redis.azure.com/.default`, connect over TLS on port 10000, and refresh/re-authenticate before token expiry. Test token renewal, connection pooling, fail-open cache bypass, and Redis unavailability.

## Identity and RBAC

The Function App uses a system-assigned managed identity. The starter RBAC module grants:
- Blob Data Owner, Queue Data Contributor and Table Data Contributor on the dedicated host/deployment storage account, matching the Functions host and package deployment needs.
- Service Bus Data Sender and Receiver on the namespace.
- Search Index Data Contributor on the Search service.
- Key Vault Secrets User on the vault.
- Monitoring Metrics Publisher on Application Insights for Entra-authenticated telemetry.

Review and reduce permissions to queue, container and index scope where feasible. In a mature production design, split ingestion, retrieval, business-write and deployment identities rather than giving one Function App identity every capability. Search Index Data Contributor is included for a combined prototype ingestion/query worker; use Search Index Data Reader for query-only workloads.

## Observability

Log Analytics and Application Insights are provisioned. Diagnostic settings send supported service logs and metrics to Log Analytics. Validate category names against the selected service API/region during ARM validation; service diagnostic categories can change.

Create operational alerts for:
- Service Bus dead-letter count and active message age.
- Function failures, throttling, execution duration and dependency failures.
- Search throttling, latency and query failures.
- Redis memory pressure, evictions, server load, connections and timeouts.
- Storage authorization failures and unexpected transaction spikes.
- Key Vault denied access and administrative changes.

Alert thresholds must be baselined from workload tests. Configure an Action Group with approved email/Teams/SIEM destinations in the target tenant; notification endpoints are intentionally not invented in this reference.

## Production assurance gates

- Threat model and data classification approved.
- Private endpoint and DNS tests pass from every runtime subnet.
- Public network access is disabled and negative tests confirm public paths fail.
- Managed identity authorization tests prove least privilege.
- SharePoint retrieval enforces user and document ACLs independently of cache.
- Cache outage, stale cache, ACL revocation and Redis eviction tests pass.
- Service Bus retry, duplicate, poison-message and dead-letter replay tests pass.
- Function cold-start, concurrency and scale tests pass.
- Backup, restore, retention and regional recovery objectives are approved.
- Cost forecast and budget alerts are configured.
- Production environment requires a reviewer and deployment change record.
