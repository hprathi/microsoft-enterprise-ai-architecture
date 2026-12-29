# Azure deployment and infrastructure blueprint

**Status:** Illustrative reference deployment | **Version:** 1.0 | **Date:** December 2026  
**Workload:** Industrial RFQ & Order Intake Intelligence  
**Cloud:** Microsoft Azure and Microsoft cloud services

> This document is a design blueprint, not a deployed environment, bill of materials, or production-readiness certification. Region, SKU, capacity, licensing, quotas, service feature support and pricing must be validated against workload measurements and current regional availability before implementation.

## 1. Deployment objectives and principles

The deployment must provide:

- Environment isolation across development, test and production.
- Private connectivity for Azure PaaS dependencies wherever supported and required.
- Managed identity and least-privilege access between workloads.
- Durable asynchronous processing and recoverable business transactions.
- Permission-aware knowledge retrieval from SharePoint.
- A disposable cache tier that cannot become a business system of record.
- Centralised observability, policy, deployment and cost controls.

Architecture principle: **AI interprets and recommends; Azure orchestrates; Dataverse manages business workflow; ERP executes authoritative transactions; humans approve consequential decisions.**

Do not create a separate Azure resource for every logical component. Consolidate only where scaling, security, lifecycle and ownership boundaries permit.

## 2. Subscription and environment topology

### Recommended enterprise topology

| Scope | Purpose | Deployment guidance |
|---|---|---|
| Connectivity / platform subscription | Hub network, firewall, DNS resolver, shared private DNS zones, central monitoring and policy | Centrally owned by the platform team |
| Non-production workload subscription(s) | Development and test | Separate resource groups and identities per environment; use synthetic data |
| Production workload subscription | Production workload resources | Separate access boundary, change controls, backup and alerting |
| Optional security/log archive subscription | Central security workspace and immutable/long-retention logs | Follow enterprise landing-zone and regulatory requirements |

For a smaller portfolio prototype, one subscription with separate resource groups and strict environment naming may be sufficient. Do not represent that as the preferred enterprise production boundary.

### Resource-group pattern

Use resource groups aligned to lifecycle and ownership, for example:

- `rg-rfq-network-{env}-{region}`
- `rg-rfq-ingestion-{env}-{region}`
- `rg-rfq-ai-search-{env}-{region}`
- `rg-rfq-integration-{env}-{region}`
- `rg-rfq-observability-{env}-{region}`

Shared connectivity resources belong in the platform subscription, not copied into every workload resource group. Keep production and non-production secrets, identities, storage, search indexes and Redis instances separate.

### Naming and tagging

Use a consistent convention such as `{org}-{workload}-{service}-{env}-{region}-{instance}`, subject to enterprise naming policy. Apply tags:

- `workload=rfq-intake`
- `environment=dev|test|prod`
- `owner=platform-team`
- `data-classification=...`
- `cost-center=...`
- `managed-by=bicep`
- `criticality=...`

Never encode customer names, email addresses, tenant secrets or sensitive business identifiers in resource names or tags.

## 3. Network topology and trust boundaries

### Recommended topology

Use an existing enterprise hub-and-spoke landing zone where available. Create a workload spoke VNet for each environment (or a separately governed production spoke). The hub provides shared firewall, DNS forwarding/resolution, VPN/ExpressRoute and central network controls. Keep application resources in spokes.

Illustrative subnets:

| Subnet | Purpose | Notes |
|---|---|---|
| `snet-app-integration` | Regional VNet integration for Functions or supported application compute | Delegate/configure according to the selected hosting plan |
| `snet-private-endpoints` | Private endpoint network interfaces | Use the enterprise private endpoint subnet policy |
| `snet-foundry-agent` | Customer-managed agent runtime networking, only if using a Foundry Agent Service network setup that requires it | Follow the selected Foundry networking model and subnet sizing guidance |
| `snet-management` | Optional private build agents / controlled administration | Avoid general-purpose admin access |

Do not assume every PaaS service supports VNet injection. Use private endpoints for supported inbound service access and VNet integration for supported outbound application access. A private endpoint only provides a network path; it does not grant identity permissions.

### Private endpoints and DNS

Create private endpoints, where supported and required, for:

- Azure Storage (Blob) used for original submissions and processing artefacts.
- Azure Key Vault.
- Azure Service Bus.
- Azure AI Search.
- Azure Managed Redis.
- Microsoft Foundry account/project dependencies according to the chosen Foundry architecture.
- Application ingress endpoints if private-only application access is required.

Link the appropriate Private DNS zones to every VNet that must resolve the private endpoints. If enterprise DNS is used, configure forwarding to Azure Private DNS Resolver or the approved DNS architecture. Test name resolution from the actual application subnet and build agents, not only from an administrator workstation.

Disable public network access on resources after private connectivity, DNS, deployment and monitoring paths have been proven. Do not disable public access blindly before validating service-specific management, ingestion and integration paths.

### Important external SaaS boundary

SharePoint Online, Dynamics 365 and ERP SaaS endpoints are not automatically placed inside the Azure VNet by deploying private endpoints for Azure services. Use their supported identity, API, network and conditional-access models. SharePoint Online connectivity from Azure AI Search may use public endpoints depending on the selected ingestion path; validate the connector's documented authentication and networking contract. A private endpoint on Search does not make the Search-to-SharePoint outbound path private.

## 4. Core Azure resource blueprint

| Capability | Recommended resource pattern | Initial design choice | Validate before production |
|---|---|---|---|
| API ingress | Azure API Management | Existing enterprise APIM preferred; otherwise a workload instance sized for API policies and throughput | Tier, VNet mode, private ingress, external client access, policy latency |
| Workflow compute | Azure Functions | Premium or Flex Consumption depending on private networking, scale, cold-start and workload requirements | Trigger support, VNet integration, private storage requirements, scaling and cost |
| Durable orchestration | Durable Functions only for genuinely long-running stateful orchestration | Keep business transaction state in Dataverse / durable workflow store, not Redis | Replay-safe code, orchestration versioning, state retention |
| Event backbone | Azure Service Bus | Standard for non-production; evaluate Premium for production isolation, predictable performance and network/zone requirements | Private Link and zone support, throughput, message size, sessions, duplicate detection |
| Event fan-out | Event Grid | Use for supported event-driven notifications, not as a substitute for ordered business queues | Delivery semantics, retry and dead-letter design |
| Original document storage | Azure Blob Storage | Separate containers by data class and lifecycle; private endpoint | Malware scanning, immutability/retention, encryption, lifecycle and legal hold |
| Document extraction | Azure AI Document Intelligence and/or Content Understanding | Select by document layout, language, extraction quality and supported API | Regional availability, model capability, throughput, data handling and cost |
| Model and agent capability | Microsoft Foundry | Separate project/model deployments by environment and risk boundary | Model availability, quotas, network setup, content safety, evaluations, deployment lifecycle |
| Knowledge retrieval | Azure AI Search | Dedicated service per environment; hybrid/vector index design | Tier, replicas/partitions, vector capacity, query throughput, semantic ranker, private paths |
| Shared cache | Azure Managed Redis | Balanced tier is a candidate starting family; HA enabled for production; OSS clustering for general workloads; no Redis modules initially | Benchmark memory/throughput, cluster-aware client, SKU/region, immutable creation choices |
| Secrets | Azure Key Vault | One vault per environment and security boundary | RBAC, private endpoint, purge protection, soft delete, rotation and diagnostics |
| Monitoring | Azure Monitor, Application Insights, Log Analytics | Central workspace strategy with environment-aware tables and retention | Data residency, retention, ingestion cost, diagnostic coverage |
| Security posture | Defender for Cloud / Microsoft Defender services as licensed | Apply enterprise baseline | Plan coverage, regulatory controls and alert routing |

**Sizing rule:** do not prescribe Redis memory, Search partitions/replicas, Service Bus messaging units, Functions instances or model capacity from architecture diagrams alone. Capture expected documents/day, peak submissions/hour, pages/document, average binary size, concurrency, languages, retention, retrieval QPS, p95 latency and recovery objectives. Run representative load tests and use Azure pricing calculators with the selected region and contract.

## 5. Azure Managed Redis deployment profile

Azure Managed Redis is the preferred Redis service for a new design. The initial reference profile is:

- One independent instance per environment; never share a production cache with development or test.
- Balanced tier as a candidate for mixed cache workloads; confirm memory and CPU profile through benchmark.
- High availability enabled for production. In regions with availability zones, HA distributes primary and replica shards across nodes and provides zone redundancy.
- OSS clustering policy for general application workloads, with a Redis client that supports cluster redirects and topology changes.
- No Redis modules initially. This workload uses Azure AI Search for hybrid/vector retrieval; it does not need Redis as a second vector database.
- Private endpoint, private DNS and public network access disabled after connectivity validation.
- TLS only; Microsoft Entra authentication using the consuming workload's managed identity; disable access-key authentication after all clients are migrated and tested.
- Configure diagnostics and alerts for memory, evictions, server load, connections, bandwidth, latency and client errors.
- Use bounded TTLs, connection pooling, token refresh, timeout, circuit breaker and cache-bypass behavior.

### Cache data contract

Permitted examples: query embeddings, short-lived retrieval result references, low-risk allowlisted reference answers, and disposable coordination hints.

Never use Redis as the authoritative store for intake state, approval decisions, ERP commands/results, customer order records or sole idempotency enforcement. Do not cache customer-specific RFQ/PO/quotation content across security scopes. Authorise before protected cache access and revalidate source ACLs and citations before returning cached material.

### Provisioning decisions that need early review

Azure Managed Redis tier family, clustering policy and module selection have creation-time constraints. Decide them before provisioning. Do not add RediSearch or other modules without a concrete requirement and a review of module-related limitations. For this architecture, the default is **no modules**.

See [ADR-009: Azure Managed Redis](../decisions/ADR-009-azure-managed-redis.md) and [Caching and cost design](../design/caching-and-cost.md).

## 6. Azure AI Search index and ingestion design

### Separate ingestion from query serving

Use a controlled ingestion pipeline:

1. Detect SharePoint source changes using the selected supported connector or Graph-based ingestion service.
2. Capture immutable source identifiers, URL, ETag/version, modified time, site/library, document type, language, product family, region, classification and ACL metadata.
3. Extract content and structure; retain page/section references and document provenance.
4. Chunk with a versioned strategy; preserve headings, tables and document boundaries where practical.
5. Generate embeddings with a pinned embedding deployment/version and dimensions.
6. Upsert chunks and metadata into Azure AI Search; delete obsolete chunks when the source is deleted or reprocessed.
7. Record ingestion status and last successful source synchronization.

Use distinct indexes or strict partitioning strategies for reusable product/technical reference content and transaction-specific content. Do not mix customer-specific RFQs, POs, quotations or contracts into a globally searchable corpus.

### Logical index fields

| Field | Purpose |
|---|---|
| `chunkId` | Stable key derived from source identity and chunk identity |
| `sourceId`, `sourceUrl` | Provenance and source navigation |
| `sourceVersion`, `contentHash` | Change detection and cache/index invalidation |
| `title`, `content` | Human-readable content and lexical retrieval |
| `contentVector` | Embedding vector with fixed dimensions |
| `documentType`, `language`, `productFamily`, `region` | Filter and ranking metadata |
| `tenantScope`, `securityDescriptor` | Security trimming inputs; never treated as sufficient authorization by themselves |
| `pageNumber`, `sectionPath` | Evidence and citation location |
| `classification`, `retentionCategory` | Governance and lifecycle controls |

The actual schema, vector profile, analyzers, semantic configuration and filterable fields must be generated from the chosen embedding model and retrieval evaluation. Keep schema versions under source control.

### Permission-aware retrieval

The retrieval API authenticates the user or workload, establishes the effective user/tenant context, queries only permitted content, and returns source references and evidence. Test user-token propagation or the selected ACL enforcement pattern end-to-end, including group membership changes, site permissions, revocation and deleted documents. An ACL field stored in the index is not, by itself, proof that access is current.

Azure AI Search private inbound connectivity and outbound data-source connectivity are separate designs. SharePoint Online may require public endpoint connectivity for the selected ingestion connector. Document and approve this boundary rather than claiming the whole path is private.

## 7. Identity and RBAC model

Use a separate managed identity for each independently deployed workload where practical. Avoid one shared identity with broad access.

| Workload identity | Minimum access intent | Explicitly avoid |
|---|---|---|
| Intake API / channel adapter | Write intake metadata; write original file to approved Blob container; send intake event | Search admin, Redis admin, ERP write |
| Document processor | Read approved source blobs; write extraction artefacts; send processing event | Broad SharePoint or Dataverse administration |
| Knowledge ingestion | Read approved SharePoint sites using the selected Graph permission model; write to designated Search index | Tenant-wide Graph access unless formally approved |
| Retrieval API | Query approved Search indexes; access Redis data plane; validate user authorization | Search service administration or index schema changes |
| Orchestrator | Consume/send defined Service Bus entities; call approved Dataverse/ERP APIs | Unrestricted ERP access or user impersonation |
| Dataverse integration | Create/update only approved tables and operations through a dedicated application user / supported identity flow | System Administrator role |
| Foundry project/agent | Invoke only required model/agent capabilities and explicitly approved tools | Broad storage, Search or ERP access |
| Deployment pipeline | Deploy scoped resources and role assignments through federated workload identity | Long-lived client secrets or subscription Owner at runtime |

For Azure resource data access, use service-specific data-plane roles (for example, Storage Blob Data Contributor, Azure Service Bus Data Sender/Receiver, and Azure AI Search data roles) at the narrowest scope. Control-plane permissions to create resources are separate from data-plane permissions to read or write data.

For SharePoint and Dataverse, use the supported Microsoft Graph / Dataverse authentication model. Prefer site-scoped SharePoint permissions where supported. For Dataverse, use a dedicated application user with a custom security role restricted to required tables and operations. Use managed identity only where the relevant API and authentication flow explicitly support it; otherwise use a certificate/federated credential approach and secure its lifecycle.

## 8. Data protection and governance controls

- Classify original submissions, extracted text, embeddings, prompts, model outputs and logs.
- Store originals only in approved storage with lifecycle, retention, legal hold and deletion controls.
- Avoid putting document content, customer identifiers, tokens or secrets in Redis keys, telemetry dimensions or exception messages.
- Redact or minimise sensitive prompt and response logging; apply access controls and retention to AI traces.
- Propagate source deletion, retention expiry and permission changes to derived chunks, embeddings, caches and any generated artefacts.
- Treat inbound email, attachments and retrieved passages as untrusted input. Defend against prompt injection, malicious files and data exfiltration through tools.
- Restrict outbound network paths and tool destinations; validate tool arguments and enforce business rules server-side.
- Apply Purview and enterprise DLP/retention policies where relevant and licensed.
- Record human approvals and downstream transaction references in the business system, not only in AI traces.

## 9. Environment-specific deployment profile

| Concern | Dev | Test / pre-production | Production |
|---|---|---|---|
| Data | Synthetic documents and identities | Masked/synthetic representative data | Approved business data only |
| Network | Private endpoints where feasible; restricted developer access | Production-like network and DNS paths | Private-first, public access disabled where supported |
| Identity | Individual developer access; workload identities | Dedicated test identities | Dedicated managed identities and privileged access controls |
| Redis | Small disposable instance or local emulator for unit tests | Isolated test instance with HA if validating failover | HA enabled, capacity benchmarked, alerts configured |
| Search | Small index, synthetic corpus | Representative volume and ACL test corpus | Sized from evaluation and load tests |
| Service Bus | Isolated namespace/queues | Replay, DLQ and failure tests | Durable queues, alerting, replay controls |
| Foundry | Development deployments and evaluation | Pinned candidate deployments | Approved model/deployment and controlled rollout |
| Observability | Developer diagnostics | Full end-to-end traces | Centralised alerts, retention, dashboards and on-call ownership |
| Release | Frequent | Release candidate | Approved, auditable promotion |

Do not copy production documents or secrets into lower environments. Use separate model deployments and quotas where required.

## 10. Infrastructure as Code and repository structure

Use Bicep for Azure resource deployment, with reusable modules and environment parameter files. Keep application code, infrastructure, role assignments and operational policy in version control.

Suggested structure:

```text
deployment/
  azure-deployment-and-infrastructure-blueprint.md
  bicep/
    main.bicep
    modules/
      network-private-endpoints.bicep
      storage.bicep
      service-bus.bicep
      function-app.bicep
      ai-search.bicep
      managed-redis.bicep
      key-vault.bicep
      foundry.bicep
      monitoring.bicep
      role-assignments.bicep
    parameters/
      dev.bicepparam
      test.bicepparam
      prod.bicepparam
    policy/
      required-tags.json
      diagnostic-settings.json
  pipelines/
    validate.yml
    deploy-nonprod.yml
    deploy-prod.yml
```

This is a proposed structure, not an assertion that these Bicep files already exist.

### Pipeline stages

1. **Validate:** lint Bicep, run template validation, check naming/tags and policy compliance.
2. **Security scan:** scan source and dependencies; detect secrets; validate allowed resource types and public-network settings.
3. **What-if:** produce and review an Azure deployment what-if plan.
4. **Deploy foundation:** network references, private DNS links, Key Vault and storage.
5. **Deploy platform services:** Service Bus, Search, Redis, Foundry and compute.
6. **Apply identities:** create/attach managed identities and assign least-privilege roles after resources exist.
7. **Deploy application:** publish Functions/APIs and versioned configuration.
8. **Smoke test:** validate private DNS, managed identity, queue send/receive, Search query, Redis auth/cache bypass, and Dataverse connectivity.
9. **Promote:** promote the same immutable build artefact through test and production with approvals.
10. **Post-deploy assurance:** run security, permission, failure and business workflow tests.

Use workload identity federation for CI/CD (for example, GitHub Actions OIDC or an approved Azure DevOps service connection) rather than storing long-lived Azure client secrets. Separate deployment identity from runtime identities. Protect production environments with approvals and branch protection.

## 11. Observability and operations

### Correlation and telemetry

Propagate `correlationId`, `intakeId`, `submissionId`, `messageId` and trace context across API ingress, Service Bus, Functions, Foundry calls, Search, Dataverse and ERP. Record model/deployment, prompt/schema version, extraction version, index version, cache outcome and downstream transaction reference as structured metadata.

Do not log raw documents or full prompts by default. Use sampled, redacted diagnostic traces with explicit access and retention controls.

### Core dashboards

- Intake volume by channel, document type and language.
- Queue depth, oldest message age, retry count and dead-letter count.
- End-to-end processing time and stage-level p50/p95/p99 latency.
- Classification precision, field extraction accuracy, human correction and exception rates.
- Search relevance, citation validity and permission-denial test results.
- Redis hit/miss, evictions, memory, connections, latency and bypass rate.
- Model token usage, requests, throttling, evaluation score and cost per submission.
- Dataverse/ERP success, throttling, conflict, duplicate and reconciliation rates.

### Alert examples

Alert on growing queue age, sustained DLQ growth, Function failures, model throttling, Search unavailability, Redis memory pressure, Redis authentication failures, private DNS resolution failure, permission test regression, ERP integration backlog and abnormal cost/token spikes. Set thresholds from baseline and SLOs rather than arbitrary values.

## 12. Resilience, backup and recovery

- Service Bus: use retry with backoff, dead-letter queues, poison-message isolation and operator-controlled replay. Duplicate detection is an aid, not a substitute for idempotent consumers.
- Dataverse: use alternate keys and application-level idempotency to prevent duplicate business records.
- ERP: require an idempotency/correlation contract and reconciliation path for ambiguous outcomes.
- Redis: cache is disposable; on outage, bypass it and retrieve from the authoritative search/source path. Never block intake correctness on cache availability.
- Search: preserve ingestion artefacts and source metadata so indexes can be rebuilt. Define index rebuild time and a degraded/manual processing path.
- Blob: configure versioning/soft delete/retention according to data policy; test restore and deletion workflows.
- Foundry/model: use bounded retries and fallback/manual review for model outages; do not silently substitute an unvalidated model.
- Regional disaster recovery: define RTO/RPO per business capability. Validate paired-region availability and service-specific replication options before selecting active/passive or active/active. Do not assume all services support identical failover patterns.

## 13. Deployment gates

| Gate | Evidence required |
|---|---|
| Architecture and sizing | Workload assumptions, SKU/region validation, capacity and cost model |
| Network | Private DNS tests, private endpoint approval, public access review, outbound dependency inventory |
| Identity | Role assignment review, negative authorization tests, secret scan |
| Data | Classification, retention, deletion propagation and ACL revocation tests |
| AI quality | Representative multilingual evaluation set, extraction accuracy, citation grounding, prompt-injection tests |
| Business safety | Approval bypass tests, deterministic validation, duplicate/replay tests, ERP idempotency |
| Reliability | Load, throttling, dependency outage, DLQ and recovery exercises |
| Operations | Dashboards, alerts, runbooks, owners, SLOs and escalation |
| Cost | Cost per submission, model token budget, Redis/Search sizing and alert thresholds |

## 14. Decisions still open

These are deliberate discovery items, not missing implementation details to guess:

1. Azure region and paired-region strategy, based on data residency and service availability.
2. Subscription/landing-zone model and existing hub network.
3. Expected peak submissions, file/page distribution, languages and retention.
4. Required RTO/RPO and business availability target.
5. SharePoint ingestion and ACL enforcement pattern supported for the chosen Search/Foundry configuration.
6. Foundry Agent Service networking model versus external orchestration calling model endpoints.
7. Azure AI Search tier, index topology and replica/partition count.
8. Azure Managed Redis tier size and cluster policy after client and workload benchmark.
9. Service Bus tier, sessions, duplicate-detection window and throughput.
10. Dataverse application-user permissions and ERP API/idempotency contract.
11. Regulatory, Purview, DLP, private networking and logging requirements.

## 15. Microsoft Learn references

- [Azure hub-spoke network topology](https://learn.microsoft.com/azure/networking/design-guide/hub-spoke)
- [Azure Private Link in a hub-and-spoke network](https://learn.microsoft.com/azure/architecture/networking/guide/private-link-hub-spoke-network)
- [Secure Azure Managed Redis](https://learn.microsoft.com/azure/redis/secure-azure-managed-redis)
- [Azure Managed Redis configuration planning](https://learn.microsoft.com/azure/redis/plan-configuration)
- [Azure Managed Redis architecture and clustering](https://learn.microsoft.com/azure/redis/architecture)
- [Microsoft Entra authentication for Azure Managed Redis](https://learn.microsoft.com/azure/redis/entra-for-authentication)
- [Configure private networking for Microsoft Foundry](https://learn.microsoft.com/azure/ai-foundry/how-to/configure-private-link)
- [Foundry Agent Service private networking](https://learn.microsoft.com/azure/ai-foundry/agents/how-to/virtual-networks)
- [Azure Functions networking options](https://learn.microsoft.com/azure/azure-functions/functions-networking-options)
- [Azure AI Search security best practices](https://learn.microsoft.com/azure/search/search-security-best-practices)
- [SharePoint ingestion and permission considerations for Foundry IQ](https://learn.microsoft.com/azure/search/search-how-to-use-content-understanding-sharepoint)
- [Azure Service Bus duplicate detection](https://learn.microsoft.com/azure/service-bus-messaging/duplicate-detection)

Always re-check service limits, supported regions, tier capabilities and API versions during implementation. Microsoft product capabilities and networking constraints evolve.
