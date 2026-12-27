# Dynamics 365 and SAP integration patterns

**Illustrative business scenario:** Dynamics 365 Sales supports customer engagement and quote preparation; SAP owns inventory, order fulfilment and financial execution.

```mermaid
sequenceDiagram
    autonumber
    actor Seller as Sales user
    participant D365 as Dynamics 365 Sales
    participant APIM as API Management
    participant Svc as Integration service
    participant SAP as SAP
    participant SB as Service Bus
    participant Worker as Order consumer
    participant EG as Event Grid

    Seller->>D365: Check product availability
    D365->>APIM: Availability request
    APIM->>Svc: Authenticated API request
    Svc->>SAP: Query availability
    SAP-->>Svc: Availability response
    Svc-->>APIM: Bounded response
    APIM-->>D365: Availability result
    D365-->>Seller: Display result

    Seller->>D365: Submit accepted order
    D365->>APIM: Submit order command
    APIM->>Svc: Validate and map command
    Svc->>SB: Publish durable order message
    SB-->>Svc: Accepted by broker
    Svc-->>D365: Accepted for processing
    D365-->>Seller: Show processing status

    SB->>Worker: Deliver order message
    Worker->>SAP: Create / process order
    SAP-->>Worker: Order reference and status
    Worker->>EG: Publish order-status event
    EG-->>D365: Route event to integration handler
    Note over D365,EG: Handler validates event and updates Dataverse through an authorised API
```

## Pattern decisions illustrated

- Availability is synchronous because the seller needs a bounded answer during quote preparation.
- Order submission is asynchronous because SAP processing may take time and should not be coupled to the user's request.
- Status changes are events for interested consumers; the receiving integration handler updates Dataverse through a controlled and authorised path.
- Reporting and analytics use a separate data integration path rather than being placed in the transactional order flow.

The diagram is conceptual. Actual SAP connectivity, API capabilities, event publication, network topology and transaction handling depend on the SAP landscape and the integration products selected.
