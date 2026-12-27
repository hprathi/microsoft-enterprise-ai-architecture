# Platform Architecture

## 1. Architecture intent
The platform supports cross-domain enterprise requests that need more than one bounded area of expertise. The reference scenario is an employee or service operator asking for help with a customer-impacting delivery issue involving customer operations, project delivery and internal knowledge.

The platform provides a consistent entry point, authenticated user context, controlled specialist routing, permission-aware retrieval, narrow business tools, human approval for consequential changes, durable workflow state and measurable AI quality.

## 2. Logical architecture
### Experience and access
A Microsoft Teams experience or custom web application authenticates users with Microsoft Entra ID. The client obtains an access token for the application API. The API validates issuer, audience, tenant, signature, expiry and relevant claims. User identity is preserved for downstream authorization; it is not silently replaced by a generic privileged agent identity.

### API and policy boundary
Azure API Management (APIM) is the governed API entry point for supported scenarios. It can expose selected APIs as MCP tools where current protocol and gateway capabilities fit. APIM policies can apply authentication, rate limits, quotas, IP filtering and telemetry. Backend services independently validate identity, authorization, input and business rules.

### Orchestration plane
A stateless orchestration API runs in Azure Container Apps or an equivalent managed application host. The code-first option uses Microsoft Agent Framework for workflow composition and agent invocation. The orchestration layer owns request validation, correlation, policy-based routing, workflow state transitions, fan-out/fan-in, deadlines, retry budgets, output schema validation, approval checkpoints, idempotency and response composition.

The orchestrator does not invent permissions or make authoritative business decisions. It asks agents to analyse and recommend; business APIs enforce rules.

### Agent execution
Use Microsoft Foundry Agent Service for managed prompt agents or hosted agents when required tools, framework, networking and runtime behaviour are supported. Use an application-hosted Microsoft Agent Framework workflow when explicit deterministic control, custom process logic, custom protocols or specialised recovery is required. These options are complementary, not interchangeable. Validate feature availability and hosting constraints for the selected region and project.

### Specialist agents
Customer Operations, Project Delivery, Sales Intelligence and Enterprise Knowledge agents have defined purpose, input/output schema, permitted knowledge sources, tool allow-list, model policy, token/time budget and owner. Agents receive task-specific context, not the full conversation or every tool by default.

### Knowledge plane
Documents are ingested from approved repositories into Azure AI Search / Foundry IQ. Index records carry source identifiers, classification, lifecycle metadata and authorization attributes. Retrieval applies source permissions and user-context security trimming. Search results are evidence, not instructions. If access control cannot be enforced, content must not be exposed through that retrieval path.

### Integration and action plane
Business capabilities are exposed through narrow APIs and, where suitable, MCP tools. Azure Functions or containerized services implement adapters and domain operations. APIM governs supported API/MCP entry points. Azure Service Bus handles durable commands and asynchronous work; Event Grid distributes events where event notification and routing are the primary requirement. Dataverse, Dynamics 365 and other platforms remain systems of record.

Agents do not connect directly to production databases or unrestricted management APIs.

### State and evidence
Persist workflow state, approval records, idempotency keys, correlation identifiers and evidence references in an application-owned durable store. Select Azure SQL, Cosmos DB or another store only after defining consistency, query, retention, residency, recovery and cost requirements. Store minimum necessary data; conversation transcripts are subject to separate privacy and retention policies.

## 3. Deployment topology
A representative Azure deployment includes separate development, test and production environments; a hub/spoke or workload VNet design aligned to landing-zone standards; private endpoints and private DNS for supported dependencies; managed identities; Key Vault for secrets that cannot be eliminated; Container Apps for orchestration/adapters when code-first hosting is selected; Microsoft Foundry project and Agent Service; Azure AI Search; APIM; Functions; Service Bus and Event Grid where justified; Azure Monitor and Application Insights.

This is a logical target, not a requirement to deploy every service. Validate private connectivity, regional availability, DNS, egress and service-specific constraints.

## 4. Trust boundaries
| Boundary | Risk | Required control |
|---|---|---|
| User to experience | Authentication does not imply authorization | Entra ID, token validation, app authorization |
| Experience to orchestrator | Request/context tampering | API validation, audience checks, schema validation |
| Orchestrator to agent | Probabilistic and untrusted output | Authenticated calls, bounded context, output validation |
| Agent to knowledge | Malicious or over-permissioned content | ACL trimming, classification, injection handling |
| Agent to tool | Tool invocation is an untrusted request | Allow-list, schema validation, backend authorization |
| Integration to system of record | Failure or stale state | Contracts, idempotency, timeout, reconciliation |
| Telemetry and state | Sensitive data leakage | Minimisation, redaction, RBAC, retention |

## 5. Data classification
Classify information before it enters prompts, tool payloads or traces. At minimum distinguish public, internal, confidential and restricted data. Map classification to allowed models, regions, retention, logging and agent access. Do not send restricted data to a model or service until data residency, processing terms and organisational approval are confirmed.

## 6. Integration patterns
| Need | Pattern | Rationale |
|---|---|---|
| Short read or bounded command | Synchronous API | Immediate result and clear contract |
| Durable long-running action | Service Bus command + status resource | Decoupling and durable processing |
| Domain event notification | Event Grid | Event distribution and routing |
| Agent tool discovery/invocation | MCP where supported | Standardised tool interface, not a replacement for API governance |
| Cross-system business process | Explicit workflow/saga | Visible state transitions and compensation |
| Knowledge grounding | Azure AI Search / Foundry IQ | Retrieval with filters, metadata and access controls |

## 7. Quality attributes
Quantify workload-specific SLOs with business and platform owners: end-to-end completion, per-agent latency, tool success, groundedness, approval completion, recovery time and cost per completed task.

## 8. Technology selection guardrails
- Prefer a single agent with tools if it meets requirements.
- Prefer deterministic application orchestration for regulated or transactional workflows.
- Use managed agent runtime where it reduces operational burden without losing required controls.
- Introduce Service Bus only for durable asynchronous workflows, not every tool call.
- Introduce MCP only where standardised tool discovery and invocation adds value.
- Select a workflow state store only after defining consistency, retention and recovery needs.
