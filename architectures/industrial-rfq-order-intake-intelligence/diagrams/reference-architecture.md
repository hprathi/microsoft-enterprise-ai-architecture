# Reference architecture diagram

\`\`\`mermaid
flowchart TB
  subgraph CH["Channel and source layer"]
    E["Email / Exchange"]
    P["Customer and partner portals"]
    W["Web forms / APIs"]
    F["Files and attachments"]
  end
  subgraph INT["Secure integration and intake"]
    APIM["Azure API Management"]
    ADAPT["Channel adapters<br/>Logic Apps / Functions"]
    BUS["Service Bus<br/>durable queue"]
    STORE["Original submission store<br/>metadata + correlation ID"]
  end
  subgraph AI["AI processing and decision support"]
    DOC["Document processing<br/>OCR / layout / extraction"]
    FOUNDRY["Microsoft Foundry<br/>classification, extraction support,<br/>specialised AI capabilities"]
    VALID["Deterministic validation<br/>confidence + exception rules"]
    HUMAN["Human review<br/>authorised business user"]
  end
  subgraph KNOW["Enterprise knowledge layer"]
    SP["SharePoint Online<br/>source of truth"]
    INGEST["Incremental ingestion<br/>metadata / ACL / chunking"]
    SEARCH["Azure AI Search<br/>hybrid + vector retrieval"]
    CACHE["Scoped caches<br/>embedding / retrieval / response"]
  end
  subgraph BIZ["Business process and systems of record"]
    COP["Copilot Studio or<br/>custom workflow orchestrator"]
    D365["Dynamics 365 Customer Service<br/>intake / case / queues"]
    ERP["ERP / Dynamics 365 Sales<br/>quotation and order lifecycle"]
  end
  subgraph SEC["Cross-cutting controls"]
    ID["Entra ID / managed identity"]
    GOV["Purview / DLP / Key Vault"]
    OBS["Monitor / App Insights / audit"]
  end
  E --> ADAPT
  P --> APIM
  W --> APIM
  F --> ADAPT
  APIM --> ADAPT
  ADAPT --> BUS --> STORE
  STORE --> DOC --> FOUNDRY --> VALID
  SP --> INGEST --> SEARCH
  VALID <--> CACHE
  SEARCH <--> CACHE
  VALID --> COP
  COP <--> SEARCH
  VALID -->|low confidence / high impact| HUMAN
  HUMAN --> COP
  COP --> D365
  D365 -->|approved business transition| ERP
  ID -.-> INT
  ID -.-> AI
  ID -.-> KNOW
  ID -.-> BIZ
  GOV -.-> AI
  GOV -.-> KNOW
  OBS -.-> INT
  OBS -.-> AI
  OBS -.-> KNOW
  OBS -.-> BIZ
\`\`\`

## Diagram notes
- The original message and attachments are retained in an approved system with traceable identifiers; the queue carries references and metadata rather than unnecessarily duplicating sensitive payloads.
- SharePoint is the knowledge source of truth. Azure AI Search is a derived retrieval index.
- Foundry is used for custom AI capabilities where justified; deterministic validation remains outside the model.
- Copilot Studio is optional for business-facing orchestration. A custom orchestrator may be preferable for complex, high-throughput asynchronous processing.
- Dynamics 365 Customer Service manages intake/case work where appropriate. Not every purchase order should become a customer service case; the business record type is selected by process rules.
- ERP remains authoritative for order acceptance and fulfilment.
- Security, observability and governance apply across all layers.
