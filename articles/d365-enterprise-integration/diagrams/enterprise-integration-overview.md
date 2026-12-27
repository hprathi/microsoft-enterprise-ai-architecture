# Enterprise integration overview

**Logical reference diagram**

This diagram illustrates a common enterprise integration shape for Dynamics 365 and Dataverse. It is a logical view, not a prescribed deployment topology. Not every solution needs every service.

```mermaid
flowchart LR
    subgraph Channels["Business channels"]
      U["Sales / Service / Field Service users"]
      P["Power Platform applications"]
    end

    subgraph D365["Dynamics 365 and Dataverse"]
      DV["Dataverse<br/>Business data and rules"]
      PL["Plug-ins / Webhooks<br/>Supported event hooks"]
      API["Dataverse Web API"]
    end

    subgraph Integration["Azure integration layer"]
      APIM["API Management<br/>API gateway and policies"]
      LA["Logic Apps<br/>Workflow orchestration"]
      FN["Azure Functions<br/>Custom processing"]
      SB["Service Bus<br/>Durable messaging"]
      EG["Event Grid<br/>Event distribution"]
      EH["Event Hubs<br/>Event streaming"]
      ADF["Data Factory<br/>Data pipelines"]
    end

    subgraph Enterprise["Enterprise systems"]
      ERP["ERP / Finance"]
      SAP["SAP / Supply chain"]
      EXT["Partner and SaaS APIs"]
      DATA["Analytics platform"]
    end

    U --> DV
    P --> DV
    DV <--> API
    DV --> PL
    API <--> APIM
    APIM <--> FN
    APIM <--> LA
    PL --> SB
    LA --> SB
    SB --> FN
    FN --> ERP
    FN --> SAP
    LA --> EXT
    EG --> LA
    SB --> EG
    EH --> DATA
    ADF --> DATA
    DV -. "Analytical replication / extraction" .-> ADF
    ERP --> EG
    SAP --> EG
```

## Reading the diagram

- **Synchronous path:** a caller uses a governed API for a bounded request and response.
- **Asynchronous path:** a producer places work on Service Bus; consumers process it independently.
- **Event path:** Event Grid distributes event notifications to interested handlers.
- **Streaming path:** Event Hubs ingests high-volume event streams for downstream processing.
- **Data path:** Data Factory and supported Dataverse analytical replication patterns move data for analytical use.

The diagram intentionally does not imply that Dataverse directly publishes every event to Event Grid, or that every Azure service is required. A suitable integration component or supported platform capability must bridge the relevant source event to the selected destination.
