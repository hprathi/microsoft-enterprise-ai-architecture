# TOGAF 10 ADM Implementation — Industrial RFQ & Order Intake Intelligence

**Status:** Tailored reference architecture method and working baseline  
**Version:** 1.0 | December 2026  
**Conformance:** Practical application of the TOGAF Standard, 10th Edition; not a claim of formal certification, conformance assessment or Open Group approval.

## 1. Purpose and architecture intent

Use the TOGAF Architecture Development Method (ADM) as an iterative lifecycle for developing, governing and changing this architecture—not as a document-production exercise.

Project 07 addresses multi-channel, multilingual intake of RFQs, purchase orders, amendments and technical enquiries. It connects channel intake, document intelligence, enterprise knowledge, Dynamics 365/Dataverse and downstream ERP processes.

**Intent:** convert customer communications into correctly classified, validated and traceable business work while preserving human accountability for consequential commercial decisions.

**Design tenets**
- AI interprets and recommends; deterministic services enforce business rules; authorised people approve consequential decisions.
- Dataverse/Dynamics 365 manages the relevant business workflow; ERP remains authoritative for order execution and financial transactions.
- SharePoint remains the governed source for approved reference content; Azure AI Search provides retrieval.
- Azure orchestration manages durable process state, retries, timeouts, idempotency and integration.
- Azure Managed Redis is a disposable performance cache, never a system of record or authorisation authority.
- Every material requirement traces to architecture, decisions, implementation and verification.

## 2. Preliminary — architecture capability and governance

### Scope
**In scope:** business intake capabilities; channel adapters; document storage and processing; classification and extraction; customer/product resolution; knowledge retrieval; validation; exception and approval workflow; Dynamics 365/Dataverse integration; ERP integration boundary; security, operations and cost controls.

**Out of scope unless separately approved:** autonomous order acceptance; binding quotations or pricing commitments; unrestricted ERP writes; replacement of ERP master data; legal interpretation; production rollout for any named organisation.

### Stakeholders and concerns
| Stakeholder | Primary concerns |
|---|---|
| Business process owner | Cycle time, accuracy, ownership, customer experience |
| Sales/RFQ team | Opportunity context, quotation completeness, commercial control |
| Customer Service | Correct case routing, SLA and technical enquiries |
| Order management | PO completeness, product validity, amendments and release |
| ERP/product master owner | Authoritative data and transaction integrity |
| Enterprise/security architect | Standards, identity, data protection and risk |
| Data/AI owner | Data quality, model evaluation, provenance, bias and drift |
| Operations/support | Availability, recovery, monitoring and cost |
| Channel owner | Submission acknowledgement, status and clarification |

### Architecture principles
| ID | Principle | Required implication |
|---|---|---|
| AP-01 | Business value first | Each capability and technology choice traces to a business outcome. |
| AP-02 | Controlled AI autonomy | AI output is advisory until validated; consequential decisions require deterministic controls and authorised approval. |
| AP-03 | Authoritative data ownership | Each master and transaction has an identified system of record; caches are never authoritative. |
| AP-04 | Secure by design | Entra ID, managed identities, least privilege, private connectivity and data classification are designed in. |
| AP-05 | API/event-led integration | Use governed contracts, correlation, idempotency and asynchronous decoupling where appropriate. |
| AP-06 | Reuse before build | Reuse enterprise capabilities when fit, secure and supportable. |
| AP-07 | Human accountability | Named business roles own approvals, exceptions and commercial commitments. |
| AP-08 | Resilience and recoverability | Durable state, bounded retries, dead-letter handling, replay controls and manual fallback. |
| AP-09 | Observable and auditable | Record provenance, decisions, approvals, failures, quality, latency and cost. |
| AP-10 | Cost-aware lifecycle | Select capacity and service tiers from measured workload, SLOs and total cost. |

Every material architecture decision records the principles it supports, any conflict, rationale and approving authority for an exception.

### Governance model
- Architecture owner: Principal/Solution Architect for this reference design.
- Business decision owner: generic process-owner role; actual authority must be assigned in a real implementation.
- Architecture Design Authority (ADA): reviews material cross-domain decisions and principle exceptions.
- Domain reviewers: business, data/AI, application, integration, security and operations.
- Repository: this GitHub project; models, requirements, ADRs, implementation artefacts and review records are version controlled.
- Modelling convention: label baseline, target and transition states; use stable IDs; show system-of-record boundaries, trust boundaries, ownership and data flows.

**Preliminary exit:** scope, principles, stakeholders, roles, repository conventions and governance approach are documented.

## 3. Phase A — Architecture Vision

### Vision
Provide secure, multilingual, multi-channel intake that understands RFQs, POs, amendments and technical enquiries; extracts evidence-backed information; validates it against enterprise data and rules; and routes it into the correct business process with human oversight.

### Outcomes and measures
Targets are hypotheses, not achieved results. Establish baselines and agree thresholds with business owners before treating them as commitments.

| Outcome | Candidate measure |
|---|---|
| Faster intake | Median and p95 receipt-to-triage time |
| Less manual work | Human handling minutes per submission |
| Better understanding | Classification precision/recall by language and document type |
| Accurate data | Field-level extraction accuracy for critical fields |
| Safe execution | Invalid or unauthorised ERP releases (target: zero) |
| Better service | Time to first acknowledgement and process completion |
| Trustworthy retrieval | Citation correctness and permission-leakage test results |
| Cost control | Cost per submission and per successfully processed document |

### Scope boundaries
- RFQ: route to the defined Sales/RFQ process and opportunity context.
- Technical enquiry: create or route to a Customer Service case when Service owns the process.
- Purchase order: create a dedicated intake/order-validation record; do not turn every PO into a service case.
- Amendment: link to the original transaction and invoke a controlled amendment process.
- Unknown/ambiguous: preserve and route to an exception queue.
- ERP: receive only validated, authorised and idempotent business commands.

### Risks and assumptions to validate
Risks include poor source quality, ambiguous product references, retrieval permission leakage, prompt injection, duplicate submissions, model drift, integration outages, regional data-residency constraints, unclear exception ownership and uncontrolled model/tool cost.

Validate channels, volumes, languages, document types, ERP/API capabilities, Dynamics 365 licensing/configuration, SharePoint permissions, retention, regulatory requirements, hosting constraints and SLOs.

### Statement of Architecture Work
Develop and validate business, data, application and technology architecture; define integration and security patterns; specify transition states and governance; produce a costed implementation plan after discovery.

**Phase A exit:** vision, scope, stakeholders, measurable outcomes, constraints, risks and work scope are reviewable.

## 4. Phase B — Business Architecture

### Capability map
| Capability | Sub-capabilities | Accountable role |
|---|---|---|
| Channel intake | Receive, authenticate, acknowledge, preserve source | Channel/process owner |
| Document understanding | Detect language, classify intent, extract fields/evidence | Intake owner |
| Business validation | Resolve customer/product, check completeness and rules | Master-data/process owner |
| Decision and routing | Prioritise, route, assign, manage exceptions | Sales/Service/Order Management |
| Business execution | Create/update CRM workflow; submit approved ERP command | Process owner |
| Governance and insight | Audit, quality, SLA, cost and performance | Business owner/operations |

### Value stream
**Receive → Preserve → Understand → Validate → Decide → Review/Approve where needed → Execute → Confirm → Learn.**

Each stage has an owner, entry/exit conditions, status, evidence and exception path. Retain the original submission and correlation identifier throughout.

### Business rules
1. Classify intent independently from the channel.
2. Model confidence is not business validity.
3. Validate customer, product, quantity, dates and mandatory fields against authoritative sources and deterministic rules.
4. Unmatched or ambiguous critical product references block order release.
5. Candidate product matches are recommendations, not approved substitutions.
6. Partial-line processing is allowed only where explicit business policy permits it.
7. Commercial terms, order acceptance, price/delivery commitments and consequential changes require authorised approval.
8. Duplicate submissions must not create duplicate transactions.
9. Every exception has an owner, reason, ageing/SLA and resolution outcome.

The baseline is the current manual or existing automated process and must be measured during discovery. Do not claim quantified benefits until baseline and pilot evidence exist.

**Phase B exit:** capabilities, value stream, roles, rules, baseline measures, target outcomes and business ownership are agreed.

## 5. Phase C — Information Systems Architecture

Phase C covers Data Architecture and Application Architecture.

### Data Architecture
| Data domain | Authoritative owner | Project use |
|---|---|---|
| Original inbound document | Approved document store/channel archive | Source evidence, subject to retention |
| Intake and exception state | Dataverse | Workflow, ownership, review and audit references |
| Customer/product master | Existing CRM/ERP master per enterprise ownership | Validation and candidate resolution |
| Order/fulfilment transaction | ERP | Authoritative transaction and execution status |
| Approved reference knowledge | SharePoint | Source documents and governed content |
| Search index/chunks/embeddings | Azure AI Search and governed ingestion artefacts | Derived, rebuildable retrieval representation |
| Cache entries | Azure Managed Redis | Ephemeral, scoped performance data only |
| Audit/telemetry | Approved monitoring/audit platforms | Operational and compliance evidence |

Classify information; define retention/deletion; minimise copied data; preserve source IDs, version and provenance; track model/prompt/index versions; enforce tenant and permission boundaries; propagate source deletion and ACL changes to derived indexes and caches.

### Application Architecture
Logical building blocks:
- Channel adapters and secure intake API.
- Document processing and classification.
- Extraction and evidence service.
- Customer/product resolution and deterministic validation.
- Knowledge ingestion and permission-aware retrieval.
- Process orchestrator and durable event handling.
- Human review and approval experience.
- Dataverse/Dynamics 365 business workflow.
- ERP integration adapter.
- Evaluation, monitoring, audit and administration.

Use Copilot Studio for business-facing guided experiences where suitable; Microsoft Foundry for specialised model/agent capabilities and evaluation; Azure Functions/Service Bus for deterministic orchestration and integration. Avoid duplicating orchestration across agents and workflows.

### Integration contracts
Every contract defines schema/version, producer/consumer, authentication, correlation ID, idempotency key, timeout, retry policy, error taxonomy, data classification and ownership. Events communicate facts; commands request actions. Consumers tolerate duplicate delivery. ERP writes require ERP-side idempotency or equivalent authoritative duplicate controls.

**Phase C exit:** systems of record, data flows, information classifications, application responsibilities, interfaces and data lifecycle controls are documented.

## 6. Phase D — Technology Architecture

### Technology domains
- Identity: Entra ID, managed identities, least privilege and workload separation.
- Network: private endpoints/private DNS where supported, controlled egress, segmentation and approved enterprise connectivity.
- Integration: API Management, Functions, Service Bus and Logic Apps/Event Grid where justified.
- AI/document: Azure AI Document Intelligence and/or Content Understanding; Microsoft Foundry for model and agent capabilities.
- Retrieval: SharePoint source, Azure AI Search index and permission-aware retrieval API.
- Cache: Azure Managed Redis for short-lived, non-authoritative data; cache failure bypasses cache.
- Business applications: Dataverse/Dynamics 365 and ERP through governed interfaces.
- Secrets: Key Vault and managed identity; no embedded credentials.
- Operations: Azure Monitor, Application Insights, security monitoring, alerting and audit.

### Quality attributes
| Attribute | Required design response |
|---|---|
| Availability | Defined SLOs, dependency health and manual fallback |
| Performance | p95/p99 latency budgets by stage; bounded model/retrieval calls |
| Scalability | Queue buffering, concurrency limits, load testing and capacity planning |
| Security | Threat model, least privilege, private networking, data classification and tool allowlists |
| Privacy | Data minimisation, retention, redaction and regional processing assessment |
| Resilience | Timeouts, bounded retries, DLQ, replay, circuit breakers and idempotency |
| Observability | End-to-end correlation, business metrics, traces, logs and alerts |
| Recoverability | Backup/restore, infrastructure redeployment, replay and recovery tests |
| Cost | Unit economics, budgets, token controls, cache effectiveness and workload sizing |

### AI assurance
Evaluate classification, extraction, product matching, retrieval relevance, citation accuracy, groundedness, prompt-injection resistance and abstention behaviour. Segment results by language, document type and critical field. Use representative synthetic or appropriately governed test data. Version prompts, models, schemas and evaluation datasets. Model changes require regression evaluation and risk-based approval.

**Phase D exit:** target technology, deployment, identity, network, security, operations, AI assurance and quality-attribute designs are reviewable.

## 7. Phase E — Opportunities and Solutions

### Candidate gap analysis
These are hypotheses to validate, not assertions about a real organisation.

| Gap | Capability gap to validate | Solution building block |
|---|---|---|
| GAP-01 | Fragmented channel capture/tracking | Secure intake API and channel adapters |
| GAP-02 | Inconsistent classification/extraction | Document intelligence and evaluated AI |
| GAP-03 | Missing product/customer resolution | Master-data lookup and deterministic validation |
| GAP-04 | Disconnected exceptions/approvals | Dataverse intake, queues and human review |
| GAP-05 | Uncontrolled knowledge access | SharePoint ingestion and permission-aware Search |
| GAP-06 | Fragile point-to-point processing | Durable orchestration and event contracts |
| GAP-07 | Limited end-to-end insight | Correlation, telemetry and KPI dashboards |
| GAP-08 | Unmeasured AI cost/quality | Evaluation, FinOps and model governance |

### Solution building blocks
- Business: intake, validation, exception handling, approval, routing, audit and insight.
- Application: intake API, document processor, validation service, orchestrator, retrieval API, Dataverse workflow and ERP adapter.
- Technology: Entra, Functions, Service Bus, Storage, Foundry, AI Search, Managed Redis, Key Vault and Monitor.

### Transition architectures
1. **TA-1 Foundation:** one channel and limited document types; secure capture, document preservation, correlation and manual fallback.
2. **TA-2 Controlled intelligence:** classification, extraction, field-level confidence, deterministic validation and human exception review.
3. **TA-3 Business integration:** Dataverse workflow, Dynamics 365 routing and governed ERP integration with idempotency.
4. **TA-4 Knowledge and optimisation:** permission-aware RAG, product-matching assistance, incremental indexing, cache and evaluation dashboards.
5. **TA-5 Enterprise scale:** more channels, languages and regions after security, quality, capacity and operational gates pass.

**Phase E exit:** gaps, options, dependencies, solution building blocks and viable transition states are documented.

## 8. Phase F — Migration Planning

### Work packages
| Work package | Dependencies | Exit evidence |
|---|---|---|
| WP-01 Discovery and baseline | Sponsorship/process access | Scope, baseline, requirements and constraints |
| WP-02 Secure intake foundation | WP-01 | Tested capture, preservation and traceability |
| WP-03 AI understanding | WP-02 | Classification/extraction evaluation and human fallback |
| WP-04 Validation and exception workflow | WP-03; master-data interfaces | Tested rules, exception ownership and revalidation |
| WP-05 Dynamics 365/ERP integration | WP-04; API/process owners | Contract tests, idempotency and authorised flow |
| WP-06 Knowledge retrieval | WP-01/02; SharePoint permissions | Retrieval quality and permission-leakage evidence |
| WP-07 Operational assurance | WP-02 onward | SLO dashboards, alerting, runbooks and recovery |
| WP-08 Scale and optimisation | WP-03 to WP-07 | Pilot evidence, capacity plan and rollout decision |

Work packages can overlap where dependencies permit. Do not commit dates until resources, procurement, licensing, integration access and business availability are confirmed.

### Business case and prioritisation
Estimate delivery, licences, Azure consumption, model/token usage, Search, Redis, networking, monitoring, support, security assurance and change management. Compare cost per submission and cost per successfully processed submission against baseline. Model low/base/high volume and sensitivity to pages, model calls, retries, retention and regions. Record assumptions and exclusions.

Prioritise by business value, risk reduction, dependency, delivery complexity and evidence confidence. Security, data ownership, auditability and human approval controls are release prerequisites.

**Phase F exit:** sequenced roadmap, dependencies, cost assumptions, benefit measures, resource assumptions, risks and transition criteria are documented.

## 9. Phase G — Implementation Governance

### Architecture gates
1. **Vision:** business outcomes, scope, owners and constraints accepted.
2. **Target design:** business/data/application/technology designs and material ADRs reviewed.
3. **Implementation readiness:** threat model, privacy, integration contracts, test strategy, operations and cost controls reviewed.
4. **Production acceptance:** security, AI evaluation, performance, resilience/recovery, monitoring, runbooks and support ownership evidenced.

### Compliance checklist
- Does implementation trace to approved requirements and principles?
- Are system-of-record and data ownership boundaries preserved?
- Are AI outputs validated and consequential actions authorised?
- Are permissions enforced at retrieval and tool/API boundaries?
- Are duplicate handling, idempotency, retries, DLQ and replay tested?
- Are retention, deletion and cache/index invalidation addressed?
- Are model/prompt/index versions and evaluation results traceable?
- Are SLOs, alerts, runbooks, recovery and cost controls in place?

### Architecture exceptions
Record exception ID, affected principle/requirement, rationale, risk/impact, compensating controls, owner, approver, expiry/review date and remediation plan. No silent deviation from security or transaction-integrity controls.

**Phase G exit:** review records, compliance evidence, accepted exceptions and operational handover are maintained.

## 10. Phase H — Architecture Change Management

Trigger an impact assessment when business processes, channels, document types, languages, regulations, data residency, ERP/CRM interfaces, AI models, platform capabilities, volumes, SLOs or security threats materially change.

Process: log change and driver; assess impacted requirements, principles, capabilities, data, applications, technology, ADRs, risks and costs; classify routine change versus architecture change/new ADM cycle; obtain proportionate domain/ADA review; update models, requirements, ADRs, roadmap, tests and operations; verify implementation and close with evidence.

Review architecture health periodically using business KPIs, service SLOs, AI quality/drift, security findings, cost per submission, exceptions and technical debt.

**Phase H exit:** change triggers, impact assessment, decision rights, review cadence and repository responsibilities are defined.

## 11. Requirements Management — continuous across ADM

Maintain stable requirement IDs in a single source of truth.

| ID | Requirement | Type | Priority | Verification |
|---|---|---|---|---|
| BR-001 | Classify supported inbound business intent | Business | Must | Precision/recall by class and language |
| BR-002 | Preserve original submission and provenance | Business/data | Must | End-to-end traceability test |
| BR-003 | Validate customer and product references | Business | Must | Deterministic validation tests |
| BR-004 | Block order release for unresolved critical fields | Control | Must | Negative ERP release test |
| BR-005 | Route exceptions to authorised owners | Business | Must | Workflow and access test |
| NFR-001 | Prevent unauthorised cross-tenant/customer retrieval | Security | Must | Adversarial permission test |
| NFR-002 | Support duplicate delivery safely | Reliability | Must | Replay/idempotency test |
| NFR-003 | Provide end-to-end correlation and audit | Operations | Must | Trace reconstruction test |
| NFR-004 | Meet agreed latency and availability SLOs | Quality | To baseline | Load and resilience tests |
| NFR-005 | Measure and control unit cost | FinOps | Should | Cost-per-submission report |

**Traceability example:** BR-004 → AP-02 → Business validation capability → Dataverse intake + Azure Functions validation + controlled ERP adapter → decision that unresolved product blocks release → WP-04/WP-05 → acceptance test proving ERP release is rejected while a critical product line remains unresolved.

The full matrix should include owner, source, rationale, acceptance criteria, architecture component, ADR, work package, test case, status and change history.

## 12. Architecture repository map

| TOGAF area | Project 07 canonical artefacts |
|---|---|
| Preliminary / A | This ADM implementation; project README and scope |
| B | Capability map, value stream and business processes (to be elaborated as baseline is validated) |
| C | Detailed logical architecture; Dataverse schema/workflow; API/event contracts |
| D | Infrastructure README, operations/security guide, Bicep modules and deployment blueprint |
| E / F | Gap analysis, transition states and work package roadmap in this document; cost assumptions to be baselined |
| G / H | Review gates, exception process and change process in this document |
| Requirements | Initial catalog and traceability example in this document |
| Decisions | Existing ADRs, including ADR-009 for Azure Managed Redis |

## 13. Tailoring and validation still required

This is a proportionate, portfolio-oriented tailoring of TOGAF ADM. It does not instantiate every TOGAF content metamodel entity, catalog, matrix, view or formal governance board. Add architecture views when they answer a stakeholder concern or support a decision.

Before calling the architecture implementation-ready, validate:
1. Business baseline, volumes, languages, document types and target KPIs.
2. Dynamics 365/Dataverse configuration, licences, ownership and case-versus-intake boundaries.
3. ERP API/transaction capabilities and authoritative idempotency.
4. SharePoint permissions, indexing, deletion propagation and regional constraints.
5. Security, privacy, retention, threat model and responsible-AI obligations.
6. Azure service availability, SKU/region suitability, networking and total cost.
7. SLOs, recovery objectives, support model, operating ownership and production acceptance evidence.

**Portfolio integrity:** Independently developed illustrative reference material for a generic industrial enterprise. It does not describe or imply a named customer, employer, production deployment or confidential implementation. Business targets and gap statements are hypotheses until validated with real stakeholders and evidence.
