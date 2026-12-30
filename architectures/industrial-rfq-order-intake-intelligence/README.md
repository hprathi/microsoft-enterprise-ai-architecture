# Industrial RFQ & Order Intake Intelligence
**Reference architecture | Portfolio project | v1.0 | December 2026**

## Executive proposition
Design a secure, multilingual, multi-channel intake capability that classifies inbound RFQs, purchase orders and related customer correspondence; extracts structured information from documents; enriches analysis with permission-aware SharePoint knowledge; and routes validated work into the appropriate business process.

The solution demonstrates enterprise AI architecture across channel integration, document intelligence, knowledge retrieval, agent orchestration, Dynamics 365 and downstream ERP integration. It is an illustrative portfolio case study based on a generic industrial-equipment business scenario. It is not a representation of a named customer's production environment, implementation or confidential architecture.

**Status:** Reference design only. No production deployment or customer implementation is claimed.

## Business context and problem statement
Industrial businesses receive RFQs, orders, amendments and technical enquiries through email, portals, web forms, partner channels and structured integrations. Content arrives in different languages and formats, with varying completeness and quality. Relevant supporting information is distributed across SharePoint libraries, including product documentation, technical manuals, policies, historical reference material and approved commercial guidance.

Manual intake creates delays, inconsistent classification, repeated document searches, avoidable rekeying and limited visibility into exceptions.

## Target business outcomes
- Consolidate intake events across supported channels without losing source identity or traceability.
- Classify each submission as RFQ, purchase order, amendment, technical enquiry, general correspondence or exception.
- Extract structured fields with confidence and source evidence.
- Enrich analysis using authorised, current SharePoint knowledge.
- Create or update the correct Dynamics 365 business record and route exceptions for human review.
- Reduce repeated document processing, embedding generation and model calls through incremental ingestion and carefully scoped caching.
- Provide measurable quality, security, latency and cost controls.

## Scope and autonomy boundaries
**In scope:** channel adapters; document and attachment processing; language detection; classification; extraction; SharePoint knowledge retrieval; validation; duplicate detection; case/intake record creation; human review; status tracking; downstream integration patterns.

**Human approval by default:** ambiguous classification; low-confidence extraction; conflicting customer or product identity; commercial terms; price, delivery or contractual commitments; order acceptance; changes to authoritative ERP records.

**Out of scope by default:** autonomous acceptance of orders, binding quotations, price commitments, contract interpretation as legal advice, payment changes, unrestricted ERP writes or sending customer-facing commitments without authorised approval.

## Recommended Microsoft architecture
| Capability | Preferred technology | Responsibility |
|---|---|---|
| Channel connectivity | Exchange Online/Graph, portal APIs, supported connectors, integration adapters | Capture submissions and preserve channel/source metadata |
| Integration backbone | Azure API Management, Logic Apps, Functions, Service Bus, Event Grid where justified | Secure ingress, routing, retries, buffering and decoupling |
| Document processing | Azure AI Document Intelligence and/or Azure AI Content Understanding, subject to format and capability validation | OCR, layout and structured extraction |
| Custom AI intelligence | Microsoft Foundry | Model access, custom agent/application capabilities, evaluation and specialised reasoning |
| Business-facing orchestration | Copilot Studio where its orchestration and connector capabilities fit; otherwise a custom orchestrator | Guided business interaction, approvals and workflow coordination |
| Enterprise knowledge | SharePoint Online + Azure AI Search | Governed source content, hybrid/vector retrieval and citations |
| Distributed cache | Azure Managed Redis | Shared, low-latency cache for query embeddings, short-lived retrieval references and allowlisted semantic responses; never a system of record |
| Business record | Dynamics 365 Customer Service / Dataverse | Intake/case management, ownership, queueing and audit |
| Commercial/order execution | Existing ERP and/or Dynamics 365 Sales, according to system-of-record boundaries | Opportunity, quotation and order lifecycle |
| Identity and security | Microsoft Entra ID, managed identities, Key Vault, Purview and platform DLP controls | Identity, secrets, data protection and governance |
| Operations | Azure Monitor, Application Insights and security monitoring | Tracing, quality, cost, failures and security events |

The platform choices are deliberately conditional. Do not introduce Foundry, Copilot Studio or multiple agents merely to make the architecture appear more advanced. Select the smallest design that meets the verified business, security and operational requirements.

## Core processing flow
1. Receive a message or file through an approved channel and assign a correlation ID.
2. Persist the original submission in an approved store; capture sender, channel, timestamp, tenant, attachment references and consent/retention context.
3. Validate file type, size, malware status and processing eligibility.
4. Detect language and classify the business intent.
5. Extract fields and evidence from each document; retain confidence and page/section references.
6. Resolve customer, product and order references using authorised enterprise data.
7. Retrieve relevant SharePoint knowledge through a permission-aware retrieval service.
8. Apply deterministic business validation and duplicate checks; do not delegate authoritative validation solely to an LLM.
9. Route high-confidence, low-risk work to the appropriate process; send exceptions and consequential decisions to an authorised human.
10. Create/update the appropriate Dynamics 365 intake/case record and, after business validation, invoke the approved downstream CRM/ERP process.
11. Record decisions, provenance, approvals, model/version information and operational telemetry.

## SharePoint knowledge and RAG strategy
Treat SharePoint as a governed source, not as a flat document dump. Build an ingestion pipeline that captures source item ID/URL, version or ETag, modified timestamp, owner, classification, language, product family, region, document type and permission information.

Use structure-aware chunking, preserve headings/tables where feasible, generate embeddings only for changed content, and index both lexical and vector representations where useful. Azure AI Search is the retrieval layer; SharePoint remains the source of truth.

Separate reusable reference knowledge (approved manuals, product specifications, policies and standard technical documentation) from transaction-specific RFQs, purchase orders, customer contracts and quotations. Reusable reference content can be indexed for cross-process retrieval subject to permissions. Transaction-specific material must remain scoped to its customer, transaction and authorised users.

## Cost optimisation and cache strategy
- **Incremental ingestion:** use source version/ETag and content fingerprints to avoid reprocessing unchanged items.
- **Embedding reuse:** cache or persist embeddings by content hash, embedding model/deployment version, dimensions and chunking version. Re-embed when any material input changes.
- **Query embedding cache:** reuse vectors for repeated queries only within a defined tenant and security context; apply TTL and model-version invalidation.
- **Retrieval cache:** cache candidate results only when the key includes query representation, index/version, filters, tenant and effective permission scope. Re-authorise before returning content.
- **Semantic response cache:** restrict to stable, low-risk reference questions. Include tenant, permission scope, source/index version, prompt version, model version and relevant filters in the cache key. Revalidate citations and access before reuse.
- **Do not cache** customer-specific RFQ/order analysis across customers, sensitive commercial decisions, time-critical data or responses whose source permissions cannot be revalidated.
- Measure cache hit rate, stale-hit rate, token reduction, embedding calls avoided, retrieval latency and invalidation delay. A cache hit is not a security decision.

See [Caching and cost design](design/caching-and-cost.md).

## Security and trust boundaries
- Authenticate channel senders and validate webhook/API signatures where applicable.
- Use managed identities and least privilege for workload-to-workload access.
- Preserve SharePoint ACL semantics. Permission metadata filters alone are not sufficient unless identity provenance, ACL freshness and bypass resistance are proven.
- Enforce authorization in the retrieval/API layer, not through prompt instructions.
- Treat inbound documents, email bodies and retrieved passages as untrusted input; defend against prompt injection and malicious embedded instructions.
- Keep tools allowlisted and narrowly scoped; validate arguments and business rules server-side.
- Separate read permissions from write permissions; require approval for consequential writes.
- Protect secrets in Key Vault; apply data classification, retention, redaction and audit requirements.
- Propagate deletion, permission changes and retention actions to indexes, derived chunks and caches.

## Reliability and operational design
Use durable messaging for asynchronous work, idempotency keys for record creation, bounded retries with dead-letter handling, poison-message isolation, replay controls and a human exception queue. Track an end-to-end correlation ID from channel receipt to CRM/ERP outcome. Provide a deterministic non-AI fallback for intake capture and manual processing.

## Measures of success
Establish a baseline before setting targets. Measure classification precision/recall by document type and language; field-level extraction accuracy; evidence/citation correctness; duplicate detection precision; human correction rate; exception rate; time from receipt to triage; time to create the business record; retrieval relevance; permission leakage tests; cost per submission; cache hit rate; and end-to-end availability/latency.

## Delivery increments
1. **Foundation:** select one channel and limited document types; establish secure capture, traceability and manual fallback.
2. **Intelligence:** classification, language detection, extraction, confidence and human validation.
3. **Knowledge:** SharePoint ingestion, metadata, permission-aware hybrid retrieval and citations.
4. **Business integration:** Dynamics 365 record creation, queues, approvals and downstream integration.
5. **Optimisation:** incremental indexing, embedding reuse, cache policies, evaluation and cost dashboards.
6. **Scale:** additional channels, languages, regions and document types after assurance gates pass.

## Portfolio evidence to add
- Context, logical, deployment and sequence diagrams.
- Example synthetic RFQ and purchase order documents (no real customer data).
- Sample extracted JSON schema and validation rules.
- Index schema, metadata taxonomy and permission model.
- Cache-key/invalidation design and cost model assumptions.
- Threat model, abuse cases and security test evidence.
- Evaluation dataset and measured results from a reproducible prototype.
- Architecture Decision Records documenting platform choices and trade-offs.


## Infrastructure as Code
- [Bicep starter kit and deployment instructions](infra/README.md)
- [Bicep deployment entry point](infra/main.bicep)

## Enterprise architecture method
- [TOGAF 10 ADM implementation — principles, phases A–H, requirements, governance and roadmap](togaf/TOGAF-ADM-implementation.md)

## Detailed architecture and implementation blueprint
- [Azure deployment and infrastructure blueprint](deployment/azure-deployment-and-infrastructure-blueprint.md)
- [Detailed logical architecture and hybrid orchestration](architecture/detailed-logical-architecture.md)
- [Dataverse schema and Dynamics 365 workflow](implementation/dataverse-schema-and-workflow.md)
- [API and event contracts](implementation/api-event-contracts.md)
- [Caching, embedding lifecycle and Azure Managed Redis](design/caching-and-cost.md)
- [ADR-009: Azure Managed Redis](decisions/ADR-009-azure-managed-redis.md)

## Key architecture decisions
See [Caching and cost design](design/caching-and-cost.md) and [Assurance plan](assurance/test-scenarios.md).

## Microsoft references
See [Microsoft Learn references](references/microsoft-learn.md). Verify current product capabilities, licensing, API versions, regional availability and connector limitations before implementation.

## Disclaimer
This is an independently developed, illustrative reference architecture for a public portfolio. It is an independent portfolio concept and does not describe, identify or imply work for any real-world company, client or employer. No customer data, confidential documents, proprietary process details or production implementation claims are included.
