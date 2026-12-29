# Cost and governance guardrails

## Resource-group budget

The optional `budget.bicep` creates a monthly Cost Management budget filtered to this resource group. The budget amount is expressed in the subscription's billing currency; it is not a service quota and does not stop resources when the amount is exceeded.

The parameter example uses a purely illustrative amount. Replace it with an approved forecast before deployment. Add approved email recipients to `contactEmails` to enable 80% actual, 100% actual and 120% forecasted notifications. An empty recipient list creates the budget without notifications.

Deploy separately from the workload resources:

```bash
az deployment group validate \
  --resource-group <resource-group> \
  --template-file architectures/industrial-rfq-order-intake-intelligence/infra/budget.bicep \
  --parameters architectures/industrial-rfq-order-intake-intelligence/infra/parameters/budget.bicepparam

az deployment group what-if \
  --resource-group <resource-group> \
  --template-file architectures/industrial-rfq-order-intake-intelligence/infra/budget.bicep \
  --parameters architectures/industrial-rfq-order-intake-intelligence/infra/parameters/budget.bicepparam

az deployment group create \
  --resource-group <resource-group> \
  --template-file architectures/industrial-rfq-order-intake-intelligence/infra/budget.bicep \
  --parameters architectures/industrial-rfq-order-intake-intelligence/infra/parameters/budget.bicepparam
```

Copy `budget.bicepparam.example` to `budget.bicepparam` and update the amount, period and notification recipients. Do not commit real email addresses or billing assumptions to a public portfolio repository.

## Operational alert design

Log Analytics and Application Insights diagnostics are provisioned by `main.bicep`. Create metric alerts in the target Azure environment after establishing workload baselines. At minimum, alert on:
- Service Bus dead-letter growth and oldest active message age.
- Function App execution failures, HTTP 5xx, throttling and dependency latency.
- Azure AI Search query latency, throttling and indexing failures.
- Azure Managed Redis memory pressure, evictions, server load and connection failures.
- Storage authorization failures and unexpected transaction growth.
- Key Vault denied requests and administrative changes.

Set severity, evaluation frequency, threshold and action group recipients according to operational SLOs and the enterprise on-call model. Do not copy generic thresholds into production without load testing. The Action Group and notification endpoints are intentionally tenant-specific.

## Policy and production controls

Apply these through the subscription or management-group governance landing zone rather than embedding arbitrary policy assignments in the workload resource group:
- Allowed locations and approved SKUs.
- Require private endpoints for supported PaaS resources.
- Deny public network access where private access is required.
- Require managed identities and diagnostic settings.
- Enforce resource tags and ownership metadata.
- Require approved TLS versions and secure transfer.
- Restrict deployment identities and privileged role assignments.
- Protect production resources with locks and change approval.
- Set retention, data residency, backup and recovery controls.

GitHub Environment `prod` must have required reviewers, restricted deployment branches and a separate federated subject. The deployment workflow's production step is manual and opt-in.
