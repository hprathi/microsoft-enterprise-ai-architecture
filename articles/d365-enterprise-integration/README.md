# Designing Enterprise Integration for Dynamics 365
## A 360° perspective on Azure Integration Services

**Architecture perspective | Reference article | December 2026**

Dynamics 365 rarely operates as a standalone business application. Customer, service, field operations and project processes depend on information held across ERP, product, finance, identity, document, analytics and partner systems. The integration challenge is therefore not simply how to connect two endpoints. It is how to connect business capabilities while preserving clear ownership, security, resilience, traceability and the ability to change individual systems over time.

This article looks at the integration landscape from an Enterprise Architect's perspective. It brings together the principal integration patterns, Dataverse capabilities and Azure services commonly considered in a Dynamics 365 programme. The aim is to explain where each capability fits, the trade-offs involved and how the pieces can work together.

The examples are logical reference designs. They are not descriptions of a particular customer implementation. Product capabilities, licensing, regional availability and service limits should always be validated against the target environment and current Microsoft documentation.

## 1. Start with business boundaries, not products

A useful integration design begins by identifying the business capability and the system that owns its data.

For example, Dynamics 365 Sales may own the customer engagement process, while an ERP owns financial customer accounts, credit status, inventory and order fulfilment. A product lifecycle system may own engineering specifications. A data platform may consolidate information for reporting, but it should not quietly become the transactional authority for those domains.

Before choosing a connector or Azure service, establish:

- **System of record:** Which application owns the authoritative value?
- **Business trigger:** What event or user action requires information to move?
- **Consistency expectation:** Is an immediate answer required, or is eventual consistency acceptable?
- **Direction and ownership:** Which system initiates the change, and which system is allowed to update the target?
- **Failure behaviour:** What should happen if the receiving system is unavailable?
- **Operational ownership:** Who monitors, supports and replays failed messages?

These questions prevent a common architectural problem: building point-to-point connections that work individually but create unclear ownership and operational dependencies across the enterprise.

## 2. Four integration patterns

Most enterprise integration requirements can be understood through four broad patterns. A solution will often use more than one.

### 2.1 Synchronous request and response

A calling application sends a request and waits for a response. This is appropriate when the user or calling process needs an answer to continue.

Examples include checking product availability before confirming a sales quote, retrieving a current credit status, or validating an address through an enterprise service.

Typical implementation choices include the Dataverse Web API, an API exposed through Azure API Management (APIM), and a backend service implemented with Azure Functions or another application platform.

The architectural trade-off is coupling in time: the caller depends on the availability and response time of the downstream service. Keep synchronous operations bounded, set realistic timeouts, avoid long-running work in the request path and define what the user sees when a dependency is unavailable. Do not turn a user interaction into a chain of slow calls across many systems.

### 2.2 Asynchronous messaging

The sender places a message on a broker and continues without waiting for the receiver to complete the business operation. The receiver processes the message independently.

Azure Service Bus is suited to durable enterprise messaging. Queues support competing consumers and point-to-point processing; topics and subscriptions support distribution to multiple independent consumers. Features such as dead-letter queues, message settlement, duplicate detection and sessions can help address delivery and processing requirements.

This pattern is useful for order submission, customer or account synchronisation, service case hand-off and other operations where the receiving system may be temporarily unavailable.

Messaging does not make business processing exactly-once. A message may be delivered more than once, and a consumer can fail after performing an action but before completing the message. Consumers should therefore be idempotent, use stable business identifiers and make retry and dead-letter handling part of the design. Sessions can help preserve ordering within a defined session, but they do not create global ordering across a distributed solution.

### 2.3 Event-driven integration

An event communicates that something has happened, rather than asking a particular consumer to perform a command. Producers and consumers can evolve independently, and more than one consumer can react to the same event.

Azure Event Grid is designed for event routing and publish-subscribe distribution. It is useful when an event needs to be delivered to one or more interested handlers without making the producer aware of each consumer.

An event is not automatically a complete business message. Define the event contract, its version, the business identifier, the event time and the information consumers are permitted to receive. Avoid publishing sensitive payloads unnecessarily; consumers can retrieve further details through an authorised API when appropriate.

Event Grid and Service Bus are complementary rather than interchangeable. Event Grid is primarily an event distribution service; Service Bus is a message broker for durable business messaging and commands that require broker capabilities such as competing consumers, sessions and dead-letter queues.

### 2.4 Data integration and analytical movement

Some requirements concern large volumes of data, scheduled movement, transformation or analytical replication rather than an individual business transaction.

Azure Data Factory provides data integration and pipeline orchestration for supported sources and destinations. It is a fit for batch ingestion, data movement and transformation workflows. For analytical access to Dataverse data, Azure Synapse Link for Dataverse can make selected data available in supported analytical storage patterns.

These mechanisms should not be treated as substitutes for transactional APIs or business messaging. A data pipeline is not normally the right way to validate a single sales order during a user interaction. Likewise, an analytical replica should not be mistaken for the authoritative transactional store or a general-purpose write-back channel.

## 3. The Azure integration building blocks

The following services have distinct responsibilities. Selecting a service because it is familiar, rather than because its behaviour matches the requirement, often creates avoidable complexity.

| Capability | Primary responsibility | Consider it when | Do not confuse it with |
|---|---|---|---|
| Azure API Management | API gateway, exposure, policy enforcement and API governance | APIs need a controlled entry point, consistent policies, products, versions or developer access | A complete replacement for backend identity and authorisation |
| Azure Logic Apps | Workflow orchestration and connector-based integration | A process coordinates systems, connectors, approvals or long-running workflow steps | A durable message broker |
| Azure Functions | Event-driven or request-driven custom code | Custom validation, transformation or business-specific processing is required | A complete integration platform by itself |
| Azure Service Bus | Durable enterprise messaging | Commands or messages need buffering, settlement, retries, dead-lettering or competing consumers | General event notification or high-volume telemetry streaming |
| Azure Event Grid | Event routing and distribution | Producers publish events to loosely coupled subscribers | A queue with all Service Bus broker semantics |
| Azure Event Hubs | High-throughput event ingestion and streaming | Large event streams need ingestion for telemetry, logs or streaming analytics | A business workflow queue |
| Azure Data Factory | Data movement and pipeline orchestration | Batch integration, data ingestion and transformation are required | A low-latency transactional integration layer |

### API Management: the governed API entry point

APIM provides a managed gateway through which APIs can be published and governed. It can centralise policies such as token validation, rate limiting, quotas, request and response transformation, routing and API version exposure. It can also support API products and subscriptions for controlled access and API lifecycle management.

For Microsoft Entra ID-protected APIs, APIM policies can validate access tokens and enforce policy decisions based on configured claims and context. Backend authentication can use managed identity where the backend and integration pattern support it.

There is an important boundary: APIM does not replace the security model of the backend. A valid token at the gateway does not, by itself, prove that a user or calling application is entitled to read or change a particular Dataverse record. The backend must still enforce its own authorisation and business rules. Avoid exposing an alternative backend route that bypasses the intended gateway controls.

Subscription keys are useful for identifying and managing API consumers in applicable scenarios, but they should not be treated as a substitute for strong authentication and authorisation.

### Logic Apps and Functions: orchestration versus custom processing

Logic Apps is useful when the integration is primarily a workflow: receive a trigger, call several systems, apply branching, transform data and manage a process that may take time. Its connector ecosystem can reduce the amount of custom integration code required.

Azure Functions is useful when a specific processing step needs code: complex validation, specialised transformation, enrichment or an API implementation. Functions can be triggered by HTTP, messaging and events, depending on the selected hosting and trigger model.

They are often used together. For example, a Logic App may orchestrate an order process and call a Function for a domain-specific mapping or validation. The design should still define transaction boundaries, retries, idempotency and operational ownership. A workflow engine does not remove the need for sound message-processing design.

Power Automate may also be appropriate for Dataverse-centric business automation and user-facing workflows. The choice between Power Automate and Logic Apps should consider the process owner, environment and ALM model, connector requirements, operational governance, scale, licensing and support model. It is not accurate to assume that one is universally the enterprise choice and the other is not.

## 4. Dynamics 365 and Dataverse integration options

Dynamics 365 applications built on Dataverse share a platform data layer, but integration design still needs to respect the application, table, security and transaction boundaries.

### Dataverse Web API

The Dataverse Web API is the primary REST interface for interacting with Dataverse data and operations. It supports standard create, retrieve, update and delete operations, as well as queries and supported platform operations. It is appropriate for controlled synchronous interactions and service-to-service integration where the caller needs a direct response.

Use the supported authentication model, apply least privilege to application users, respect service protection limits and design for throttling. Do not assume that a technically valid API call is automatically a valid business transaction: business rules, ownership, duplicate handling and concurrency still matter.

### Plug-ins and webhooks

Plug-ins execute business logic within the Dataverse event pipeline and are appropriate when logic must participate in a Dataverse operation. Their execution stage and mode matter: synchronous plug-ins run in the transaction pipeline and can affect user response time and transaction outcome; asynchronous plug-ins run outside the immediate request path.

Webhooks allow Dataverse to send execution context to an external HTTP endpoint. They can be registered for supported synchronous or asynchronous execution modes. A synchronous webhook introduces endpoint availability and latency into the Dataverse operation, so use it only when that coupling is justified. For asynchronous processing, design the receiving endpoint and downstream workflow for retries, duplicate notifications and operational recovery.

Neither plug-ins nor webhooks should become a place to implement large, long-running integration workflows. Keep in-platform logic focused and move longer processing to an appropriate integration component.

### Azure Service Bus integration

Dataverse supports integration with Azure Service Bus through service endpoint registration and related messaging capabilities. This can be useful when Dataverse events need to be handed to external consumers through a brokered, asynchronous pattern.

Be precise about what is sent: the Dataverse integration mechanism can deliver execution context information. It is not automatically a fully designed enterprise canonical business event. An integration component may need to validate the context, enrich it, map it to a stable business contract and publish the resulting message for downstream systems.

Design for message processing failures, duplicate delivery, schema evolution and consumer idempotency. Choose this route when decoupling and broker capabilities justify the additional components and operational responsibilities.

### Power Automate

Power Automate is commonly used for Dataverse-triggered flows, approvals, notifications and business process automation. It can be a pragmatic choice when the workflow is owned by a business or application team and fits the platform's governance and operational model.

For enterprise use, define environment strategy, connection ownership, service principals where appropriate, DLP policies, solution-aware ALM, monitoring and support responsibilities. Avoid unmanaged flows with personal connections becoming critical integration infrastructure.

### Change tracking and bulk data patterns

Dataverse change tracking can help consumers identify data changes since a prior synchronisation point, supporting incremental extraction and synchronisation scenarios. For initial loads, large data movement or analytical workloads, consider supported bulk and data integration approaches rather than polling individual records inefficiently.

Choose the mechanism according to volume, latency, direction, deletion handling and consistency requirements. Change tracking is not a replacement for a complete event-driven business process when immediate business notification is required.

## 5. A practical Dynamics 365 and SAP example

Consider a business where Dynamics 365 Sales manages customer engagement and quote preparation, while SAP owns inventory, order fulfilment and financial execution.

A single integration pattern is unlikely to meet every requirement:

1. **Product and availability enquiry:** A user requests current availability while preparing a quote. Dynamics 365 calls a governed API through APIM. The backend service retrieves the required information from an authorised SAP-facing service. The call is synchronous because the user needs a bounded response.
2. **Order submission:** Once the customer accepts, Dynamics 365 submits an order command to an integration endpoint. The command is validated and placed on Service Bus. A consumer processes it against SAP, records the outcome and handles failures through controlled retries and dead-letter operations.
3. **Order status notification:** When SAP changes the order status, an integration component publishes a business event. Event Grid can route that event to interested subscribers, or Service Bus can be used where durable command/message processing semantics are required. The Dataverse update is performed through an appropriately secured integration service.
4. **Enterprise reporting:** Selected sales and order data is moved into the analytical platform using a governed data pipeline or supported replication pattern. This analytical path is kept separate from the transactional order process.

The example illustrates an important design principle: use synchronous APIs for bounded questions, messaging for durable work, events for notifying interested consumers and data pipelines for analytical movement. Do not force all four requirements through one technology.

## 6. Dynamics 365 Finance and Operations: understand the boundary

Dynamics 365 Finance and Operations applications have integration options that should be considered in their own context. Dual-write provides near-real-time, bidirectional data integration between supported Finance and Operations applications and Dataverse through configured table maps and related platform capabilities.

Dual-write is useful when the business needs supported data to be shared between these application environments with the expected synchronisation behaviour. It is not a generic integration mechanism for every Dynamics 365 application, every table or every external system. Validate supported tables, mappings, company context, solution dependencies, error handling and operational constraints for the target release.

Other options include OData endpoints and data entities for supported application interactions, business events for notifying external consumers, and the Data Management Framework for data import/export and data management scenarios. The correct choice depends on whether the requirement is transactional interaction, business notification, bulk movement or synchronised application data.

Do not use Dual-write as a substitute for an enterprise integration architecture across all systems. It addresses a defined integration boundary; APIM, Service Bus, Logic Apps, Functions and data integration services may still be needed around it.

## 7. Security and governance across the integration landscape

Security should be designed end to end, not added only at the API gateway.

- **Identity:** Use Microsoft Entra ID and supported workload identity patterns. Prefer managed identities for Azure-to-Azure access where supported, and avoid embedded credentials.
- **Authentication and authorisation:** Validate tokens and scopes/audience as appropriate. Enforce least privilege at the backend, including Dataverse application-user privileges and record-level security where applicable.
- **API protection:** Use APIM policies for gateway controls such as token validation, rate limiting, quotas, request validation and controlled exposure. Protect the backend from direct or unintended access paths.
- **Secrets and certificates:** Use Azure Key Vault and managed identity integration where supported. Establish rotation, access review and incident procedures.
- **Network controls:** Use private connectivity and network restrictions where the service, tier and architecture support them. Confirm the actual connectivity model for each connector and integration runtime.
- **Data protection:** Classify data, minimise payloads, apply retention rules and avoid copying sensitive information into logs or event envelopes.
- **Platform governance:** Apply Power Platform environment strategy, DLP policies, solution-aware ALM, connection governance and ownership controls.
- **API and message contracts:** Version interfaces deliberately, document compatibility expectations and manage deprecation rather than making breaking changes without coordination.

APIM is an important part of API security and governance, but it is not an identity provider, a complete application security boundary or a replacement for Dataverse permissions and backend validation.

## 8. Reliability, operations and non-functional requirements

Integration architecture is only complete when it describes how the solution behaves under failure and how it is operated.

**Resilience and recovery.** Define timeout budgets, retry policies, back-off behaviour, dead-letter handling, replay procedures and manual intervention paths. Retries should be limited and should not amplify an outage. Do not retry non-idempotent operations blindly.

**Idempotency and consistency.** Give messages stable identifiers and design consumers to recognise repeated delivery. Use alternate keys or other suitable business identifiers where appropriate. Define how conflicts, late-arriving messages and out-of-order updates are resolved.

**Observability.** Correlate a business transaction across Dynamics 365, APIM, Logic Apps, Functions, Service Bus and downstream systems. Use Azure Monitor and Application Insights where appropriate, with actionable alerts and dashboards. Avoid logging secrets or unnecessary personal data. A technical trace should help an operator answer: what business operation failed, where, why and what recovery action is safe?

**Performance and scale.** Set measurable latency, throughput and concurrency targets. Consider Dataverse service protection limits, downstream API capacity, broker throughput, workflow concurrency and data volumes. Load-test realistic end-to-end scenarios rather than relying on component-level estimates.

**Hybrid connectivity.** Where systems remain on-premises, select a supported connectivity option for each service. For example, Azure Data Factory uses a self-hosted integration runtime for supported data movement scenarios. Logic Apps connectivity depends on the connector and hosting model; the on-premises data gateway applies to supported connectors and scenarios. These mechanisms are not interchangeable, so validate the precise source, network and service requirements.

**Ownership and support.** Define who owns each interface, alert, certificate, queue, connection and replay operation. Integration components often cross team boundaries; an unclear support model can turn a technically resilient design into an operationally fragile one.

## 9. A technology selection guide

| Requirement | Starting point | Key architectural question |
|---|---|---|
| User needs an immediate answer from another system | Web API behind APIM; service or Function behind it | Can the call be bounded and is the downstream dependency available within the user experience budget? |
| A business command must survive temporary receiver downtime | Service Bus queue | How will the consumer handle duplicates, poison messages and replay? |
| Multiple consumers need to react to a business event | Event Grid or Service Bus topic, based on delivery semantics | Is this event notification or durable business message distribution? |
| A multi-step process coordinates systems and connectors | Logic Apps or Power Automate | Who owns the workflow, environment, connections and support model? |
| Custom code is needed for validation or transformation | Azure Functions or an application service | Is the code stateless, secure, observable and independently deployable? |
| Large-volume batch movement or transformation | Azure Data Factory or an appropriate data platform pipeline | What are the volume, schedule, incremental load and data-quality requirements? |
| High-volume telemetry or event streaming | Event Hubs | What are the ingestion, retention and streaming-consumer requirements? |
| Supported F&O and Dataverse data needs near-real-time synchronisation | Dual-write | Are the tables and mappings supported, and who owns synchronisation operations? |
| Analytical access to Dataverse data | Synapse Link for Dataverse or a governed data pipeline | Is the use case analytical rather than transactional? |

This table is a starting point, not a product-selection rule. The final design should be based on business semantics, service capabilities, non-functional requirements, cost, skills and operating model.

## 10. A reference architecture view

The following logical view shows how the capabilities can be arranged. It is deliberately technology-neutral at the business boundary: each system retains responsibility for its own data and business rules.

![Enterprise integration architecture](diagrams/enterprise-integration-overview.md)

The companion diagrams provide separate views of the API security boundary and a Dynamics 365–SAP scenario:

- [Enterprise integration overview](diagrams/enterprise-integration-overview.md)
- [API security and governance](diagrams/api-security-and-governance.md)
- [Dynamics 365 and SAP integration patterns](diagrams/d365-sap-integration-patterns.md)

## 11. Architecture decisions to make explicit

A good integration design records the decisions that will be difficult or expensive to change later. At a minimum, document:

1. System-of-record ownership and data stewardship for each business entity.
2. The selected interaction pattern and why it fits the business timing and failure requirements.
3. API, event and message contract ownership, versioning and compatibility.
4. Identity model, permission boundaries, network exposure and secret management.
5. Retry, idempotency, ordering, dead-letter and replay behaviour.
6. Monitoring, correlation, alerting, operational ownership and support hours.
7. Expected volumes, performance targets, service limits, licensing and cost assumptions.
8. Data residency, retention, privacy and regulatory requirements.
9. Environment strategy, deployment pipelines, configuration and release governance.
10. The fallback experience when an external dependency is unavailable.

These decisions should be reviewed with application owners, security, data, integration, operations and business stakeholders. The objective is not to introduce more layers than necessary; it is to make the dependencies visible and manageable.

## Conclusion

Enterprise integration for Dynamics 365 is not a choice between APIM, Logic Apps, Service Bus or Functions. Each addresses a different part of the problem. The architecture becomes effective when the business interaction, data ownership, security boundary, delivery semantics and operating model are designed together.

Use APIs when a bounded response is needed. Use messaging when work must be decoupled and processed reliably. Use events to notify interested consumers. Use data integration services for bulk and analytical movement. Keep Dataverse and ERP business rules within their owning systems, and make the integration layer responsible for mediation, orchestration and connectivity—not for quietly taking over domain ownership.

That is the Enterprise Architect's role: connect the technology choices to business behaviour, make the trade-offs explicit and leave behind an integration landscape that can evolve without becoming a collection of fragile point-to-point dependencies.

## Microsoft Learn references

The following Microsoft documentation provides the product and architecture foundations for the patterns discussed. Check the current documentation for service capabilities, supported configurations and release-specific constraints.

1. [Basic enterprise integration on Azure](https://learn.microsoft.com/azure/architecture/reference-architectures/enterprise-integration/)
2. [Get started with integration architecture design](https://learn.microsoft.com/azure/architecture/integration/integration-get-started)
3. [Use a message broker and events to integrate enterprise systems](https://learn.microsoft.com/azure/architecture/reference-architectures/enterprise-integration/queues-events)
4. [Integrate host systems with Dataverse using Azure Service Bus and Logic Apps](https://learn.microsoft.com/power-platform/architecture/reference-architectures/dataverse-integration-pattern)
5. [Integration patterns for Dataverse](https://learn.microsoft.com/dynamics365/guidance/techtalks/integrate-finance-operations-dataverse)
6. [Compare Azure messaging services](https://learn.microsoft.com/azure/event-grid/compare-messaging-services)
7. [Dataverse Web API overview](https://learn.microsoft.com/power-apps/developer/data-platform/webapi/overview)
8. [Use webhooks to integrate with Dataverse](https://learn.microsoft.com/power-apps/developer/data-platform/use-webhooks)
9. [Azure API Management documentation](https://learn.microsoft.com/azure/api-management/)
10. [Dual-write overview](https://learn.microsoft.com/dynamics365/fin-ops-core/dev-itpro/data-entities/dual-write/dual-write-overview)
11. [Azure Synapse Link for Dataverse](https://learn.microsoft.com/power-apps/maker/data-platform/azure-synapse-link-synapse)

---

**Portfolio note:** This is an independently developed reference architecture article for professional learning and discussion. It does not describe a Wipro solution, customer engagement or production deployment. Any implementation should be validated against the target tenant, current Microsoft product documentation, licensing and enterprise policies.
