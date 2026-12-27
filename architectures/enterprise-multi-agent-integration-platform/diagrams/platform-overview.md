# Platform Overview Diagrams

## 1. Logical architecture
```mermaid
flowchart TB
  U[Employee / Service Operator] --> UX[Teams or Enterprise Web App]
  UX --> ID[Microsoft Entra ID]
  UX --> APIM[Azure API Management]
  APIM --> ORCH[Orchestration API<br/>Azure Container Apps]
  ORCH --> WF[Workflow State and Policy<br/>Application-owned]
  ORCH --> AF[Microsoft Agent Framework<br/>Deterministic workflow]
  AF --> FAS[Microsoft Foundry Agent Service]
  FAS --> C[Customer Operations Agent]
  FAS --> P[Project Delivery Agent]
  FAS --> S[Sales Intelligence Agent]
  FAS --> K[Enterprise Knowledge Agent]
  C --> TOOLS[Approved Tool/API Catalogue]
  P --> TOOLS
  S --> TOOLS
  K --> SEARCH[Azure AI Search / Foundry IQ]
  TOOLS --> GATE[APIM / MCP Gateway]
  GATE --> FN[Azure Functions / Domain APIs]
  FN --> CRM[D365 / Dataverse / Enterprise Systems]
  FN --> BUS[Service Bus for durable commands]
  BUS --> SYS[Back-end workers and systems]
  ORCH --> OBS[Foundry tracing + Azure Monitor / App Insights]
  FAS --> OBS
  GATE --> OBS
  SEARCH --> OBS
  ID -. identity and policy .-> ORCH
  ID -. workload / agent identity .-> FAS
```

The workflow service controls process state and allowed transitions. Foundry Agent Service hosts selected agents. Tools call business APIs through governed integration boundaries. Systems of record remain authoritative. Validate the hosting split against current service capabilities.

## 2. Trust boundaries and planes
```mermaid
flowchart LR
  subgraph UserZone[User and Experience Zone]
    USER[User]
    APP[Teams / Web App]
  end
  subgraph ControlPlane[Control and Orchestration Zone]
    ENTRA[Entra ID]
    GW[API Management]
    ORCH[Orchestrator]
    STATE[Workflow State]
  end
  subgraph AIPlane[AI Execution Zone]
    FOUNDRY[Foundry Agent Service]
    AGENTS[Bounded Specialist Agents]
    SEARCH[Permission-aware Search]
  end
  subgraph EnterpriseZone[Enterprise Integration Zone]
    MCP[MCP / API Tools]
    API[Domain APIs]
    DATA[Systems of Record]
    QUEUE[Service Bus / Event Grid]
  end
  USER --> APP --> GW
  ENTRA -. tokens .-> APP
  GW --> ORCH
  ORCH <--> STATE
  ORCH --> FOUNDRY --> AGENTS
  AGENTS --> SEARCH
  AGENTS --> MCP --> API --> DATA
  API --> QUEUE
```

## 3. Illustrative deployment view
```mermaid
flowchart TB
  subgraph AzureSubscription[Azure landing zone / subscription boundary]
    subgraph VNet[Workload virtual network - where supported]
      ACA[Container Apps environment<br/>Orchestration and adapters]
      PE[Private endpoints and private DNS<br/>for supported dependencies]
    end
    APIM[API Management]
    FND[Microsoft Foundry resource / project]
    AIS[Azure AI Search]
    KV[Key Vault]
    SB[Service Bus]
    MON[Azure Monitor + Log Analytics]
    APPINS[Application Insights]
  end
  ENTRA[Microsoft Entra ID] --> ACA
  ENTRA --> FND
  APIM --> ACA
  ACA --> FND
  ACA --> AIS
  ACA --> SB
  ACA --> KV
  ACA --> APPINS
  FND --> APPINS
  APIM --> MON
  APPINS --> MON
```

This is not a prescriptive network topology. Validate private endpoint support, agent runtime network modes, regional availability, DNS, egress and service-specific constraints.

## 4. Key architecture boundaries
- Orchestrator controls workflow transitions; agents do not independently grant access.
- Agent-to-tool access is explicit and scoped.
- Backend reauthorizes every read/write operation.
- Search results are security-trimmed before entering model context.
- Write operations require separate approval and execution paths.
- Telemetry is correlated, minimised and redacted.
