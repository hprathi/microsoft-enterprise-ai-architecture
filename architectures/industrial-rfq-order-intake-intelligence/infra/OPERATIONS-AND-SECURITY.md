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

## Network and DNS validation

The deployment creates private endpoints for Blob Storage, Service Bus, Azure AI Search, Azure Managed Redis, Key Vault and the Function App. It creates private DNS zones and links them to the workload VNet.

From a VM or test runner inside the VNet, verify each normal service hostname resolves to a private IP. Use normal service FQDNs in application configuration; do not hard-code private IP addresses or use `privatelink` hostnames as application endpoints.

For Azure Managed Redis, connect using the documented regional cache hostname and TLS port 10000. Confirm the private DNS resolution and Entra authentication path from the Function App subnet.

The Function App uses regional VNet integration for outbound connectivity and a private endpoint for inbound access. Confirm the integration subnet is delegated to `Microsoft.Web/serverFarms`, has sufficient address capacity, and can resolve private DNS zones. Add NSG/UDR rules only after mapping required service endpoints, platform dependencies and DNS flows.

## Identity and RBAC

The Function App uses a system-assigned managed identity. The starter RBAC module grants:
- Blob data access and host-storage queue/table permissions on the dedicated storage account.
- Service Bus Data Sender and Receiver on the namespace.
- Search Index Data Contributor on the Search service.
- Key Vault Secrets User on the vault.

Review and reduce permissions to queue, container and index scope where feasible. In a mature production design, split ingestion, retrieval, business-write and deployment identities rather than giving one Function App identity every capability. Search Index Data Contributor is included for a combined prototype ingestion/query worker; use Search Index Data Reader for query-only workloads.

Azure Managed Redis Entra data-plane authentication must be explicitly configured and tested for the workload identity according to the current service guidance. The Bicep resource declaration alone does not grant Redis data-plane permissions. Do not enable access keys as a workaround without a reviewed exception.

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
