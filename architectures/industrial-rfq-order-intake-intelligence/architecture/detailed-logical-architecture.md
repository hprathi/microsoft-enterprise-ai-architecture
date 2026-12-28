# Detailed logical architecture and hybrid orchestration blueprint

**Status:** Reference design | **Scope:** Industrial RFQ and order intake | **Technology baseline:** Microsoft ecosystem

## 1. Architecture intent

Provide a secure, multilingual, multi-channel intake capability that captures RFQs, purchase orders, amendments and technical enquiries; interprets documents; enriches them with authorised enterprise knowledge; routes work to the correct business process; and hands approved transactions to authoritative downstream systems.

Core principle: **AI interprets and recommends; Azure orchestrates; Dataverse manages business workflow; ERP executes authoritative transactions; humans approve consequential decisions.**

## 2. Logical service boundaries

| Service boundary | Responsibilities | Candidate Microsoft services |
|---|---|---|
| Channel intake | Email/API/portal capture, sender validation, source metadata, acknowledgement | Microsoft Graph, API Management, Logic Apps, Functions |
| Submission persistence | Original document references, metadata, correlation and retention | Approved Blob/ADLS or SharePoint repository, Dataverse metadata |
| Document intelligence | File validation, OCR, layout, tables, language and extraction | Document Intelligence, Content Understanding, Foundry models where justified |
| Knowledge ingestion | SharePoint change detection, metadata, ACL-aware indexing, chunking and embeddings | Microsoft Graph / supported SharePoint ingestion, Functions, Azure AI Search |
| Knowledge retrieval | Hybrid/vector retrieval, authorization, citations and freshness | Azure AI Search behind a retrieval API |
| AI interpretation | Classification, structured interpretation, ambiguity explanation and recommendations | Microsoft Foundry |
| Business orchestration | State transitions, durable processing, deterministic routing, retries and idempotency | Functions, Durable Functions where justified, Service Bus |
| Business interaction | Guided review, explanation, clarification and human interaction | Copilot Studio |
| Business workflow | Intake, case, opportunity, ownership, queue and approval | Dataverse, Dynamics 365 Customer Service, Dynamics 365 Sales, Power Automate |
| Enterprise integration | Contract-based CRM/ERP API and messaging | API Management, Functions, Service Bus |
| Cache service | Low-latency, shared, disposable derived-data cache | Azure Managed Redis |
| Governance/operations | Identity, secrets, policy, telemetry, audit, evaluation and cost | Entra ID, Key Vault, Purview, Azure Monitor, Application Insights |

These are logical boundaries. Do not deploy one microservice per row without a measurable reason.

## 3. Hybrid orchestration responsibility model

### Copilot Studio
Owns business-facing conversational experiences, guided exception review and user interaction. It may invoke approved business capabilities through authenticated connectors or APIs. It does not own authoritative process state or unrestricted ERP execution.

### Microsoft Foundry
Owns specialised model-backed capabilities: classification, interpretation, summarisation, exception explanation, agent/tool execution where justified, evaluations and AI tracing. It returns schema-constrained proposals with evidence and model/version metadata.

### Azure orchestration
Owns process state, event consumption, deterministic routing, retries, timeouts, idempotency, cache access and controlled API invocation. It verifies AI output and business rules before requesting Dataverse or ERP actions.

### Dataverse and Dynamics 365
Own business workflow state, record ownership, queues, review tasks, approval history and business-facing work surfaces. Record type is chosen by business process; not every submission becomes a Customer Service case.

### ERP
Remains authoritative for accepted orders, fulfilment, inventory and financial transactions according to the enterprise's system-of-record design.

No platform should independently orchestrate the same business transaction. Define a single owner for each state transition.

## 4. Intake state machine

`Received → Persisted → Validating → ReadyForProcessing → Classified → Extracted → Enriched → BusinessValidation`

From BusinessValidation:
- `ReadyForRecord` when deterministic rules pass and no approval is required.
- `HumanReview` for ambiguity, low confidence, conflicting master data or consequential decisions.
- `Rejected` for invalid, unsafe or out-of-scope submissions.

Then:
`ReadyForRecord → RecordCreated → DownstreamPending → Completed`

Integration failures move to `IntegrationException` and may be replayed through a controlled, idempotent path. Preserve the original submission and all state transitions.

## 5. End-to-end sequence

1. Channel adapter authenticates the source, validates request shape and creates an intake/correlation ID.
2. Original content is persisted in approved storage; queue messages carry references and metadata, not large binaries.
3. Service Bus publishes durable processing work.
4. Document processing validates the file and extracts text, layout and candidate fields.
5. Foundry interprets the extracted content and returns a versioned structured result.
6. Retrieval service queries authorised SharePoint-derived knowledge through Azure AI Search.
7. Deterministic validation checks required fields, master-data matches, duplicates and business rules.
8. Orchestrator chooses the business record type and creates or updates the Dataverse record.
9. Human reviewer corrects or approves work when required through the appropriate Dynamics 365 experience.
10. An approval-aware integration API submits the authorised transaction to ERP.
11. ERP response and external transaction ID are persisted in the integration transaction record and reflected in Dataverse.
12. Telemetry records correlation, processing versions, decisions, failures, latency and cost without unnecessarily logging sensitive content.

## 6. Dynamics 365 routing boundary

| Submission type | Business destination | Rationale |
|---|---|---|
| RFQ | Dataverse intake + Dynamics 365 Sales opportunity/RFQ process | Commercial qualification and quotation lifecycle |
| Technical enquiry | Dynamics 365 Customer Service case | Service ownership, queue, SLA and knowledge-assisted response |
| Purchase order | Custom Dataverse order-intake record pending validation | Controlled PO validation and ERP handoff |
| Amendment | Custom amendment workflow linked to original transaction | Change control and traceability |
| General correspondence | Classification-based routing or exception queue | Avoid creating unnecessary cases |

Use standard Dynamics 365 tables and capabilities where they fit; extend with custom Dataverse tables only for genuine process-specific needs. Confirm existing Sales/Customer Service configuration, licensing and system-of-record ownership before implementation.

## 7. Business and integration contracts

Every submission carries:
- Intake ID, submission ID and correlation ID.
- Source channel and immutable source reference.
- Received timestamp and sender identity/reference.
- Original document reference and content fingerprint.
- Classification and extraction schema version.
- AI model/deployment and prompt/template version where relevant.
- Validation results, review state and approval evidence.
- Downstream transaction ID and integration status.

All events are versioned. Consumers are idempotent. Large document binaries are stored outside the message broker.

## 8. Caching architecture

Use a tiered approach:
- L0 in-process memory for small, immutable configuration with short TTL.
- L1 Azure Managed Redis for query embeddings, short-lived retrieval references, carefully allowlisted semantic responses and disposable coordination data.
- L2 Azure AI Search and governed ingestion artefacts for durable derived knowledge.
- Source-of-truth systems for original documents, business workflow and transactions.

Redis is not the vector search engine, source of truth, durable workflow store or sole idempotency authority. See [Caching and cost optimisation](../design/caching-and-cost.md).

## 9. Reliability and failure design

- Durable Service Bus queues, bounded retries, dead-letter queues and controlled replay.
- Idempotency at intake, Dataverse creation and ERP transaction boundaries.
- Circuit breakers and timeouts for model, search, cache and downstream APIs.
- Redis outage causes cache bypass, not business-process failure.
- Azure AI Search or model outage routes work to a retry or manual exception path.
- Non-AI manual intake remains available.
- Correlation IDs connect channel, Azure, Dataverse and ERP telemetry.

## 10. Architecture guardrails

1. No autonomous order acceptance, price commitment or contractually binding response.
2. No model-only validation of business rules.
3. No direct unrestricted ERP tools exposed to agents.
4. No retrieval without authorization enforcement and source provenance.
5. No cross-customer caching of transaction-specific content.
6. No business transaction state stored only in Redis.
7. No production rollout without permission-revocation, replay, failure and approval-bypass tests.
8. No assumption that a product capability, connector or license is available without validation.

## 11. Implementation sequence

1. Confirm business process, document types, source channels and system-of-record boundaries.
2. Implement secure intake, storage references, correlation and durable events.
3. Implement document processing and structured extraction.
4. Implement Foundry interpretation and evaluation.
5. Implement SharePoint ingestion and permission-aware retrieval.
6. Implement Dataverse data model and Dynamics routing.
7. Implement human review and approval.
8. Implement ERP contract and controlled integration.
9. Add Azure Managed Redis caching, measure and tune.
10. Complete security, performance, resilience and operational readiness tests.
