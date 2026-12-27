# Sequence Flows

## 1. Cross-domain request with parallel specialist analysis
```mermaid
sequenceDiagram
  autonumber
  actor User
  participant App as Teams / Web App
  participant Entra as Entra ID
  participant API as APIM
  participant Orch as Orchestration API
  participant WF as Workflow State
  participant Agents as Foundry Agent Service / Specialists
  participant Search as Azure AI Search
  participant Tools as APIM / Domain APIs
  participant Systems as Systems of Record

  User->>App: Submit enterprise request
  App->>Entra: Authenticate
  Entra-->>App: Access token
  App->>API: Request + access token
  API->>Orch: Validated API request
  Orch->>WF: Create workflow and correlation ID
  Orch->>Orch: Validate policy and route allow-list
  par Independent specialist analysis
    Orch->>Agents: Customer task with minimal context
    Agents->>Tools: Read case data
    Tools->>Systems: Authorized query
    Systems-->>Tools: Case facts
    Tools-->>Agents: Structured result
  and
    Orch->>Agents: Project task with minimal context
    Agents->>Tools: Read project data
    Tools->>Systems: Authorized query
    Systems-->>Tools: Project facts
    Tools-->>Agents: Structured result
  and
    Orch->>Agents: Knowledge task with user permission context
    Agents->>Search: Security-trimmed retrieval
    Search-->>Agents: Permitted evidence
  end
  Agents-->>Orch: Versioned findings and evidence
  Orch->>Orch: Validate schemas, evidence and conflicts
  Orch->>WF: Persist result and workflow state
  Orch-->>App: Synthesised response with citations/status
  App-->>User: Present findings and next steps
```

## 2. Consequential action with human approval
```mermaid
sequenceDiagram
  autonumber
  actor User
  participant Orch as Orchestrator
  participant Agent as Specialist Agent
  participant Approval as Approval Service
  actor Approver
  participant API as Domain API
  participant System as System of Record
  participant Audit as Audit Store

  User->>Orch: Request business change
  Orch->>Agent: Analyse and prepare proposal
  Agent-->>Orch: Proposed action (not executed)
  Orch->>Approval: Create approval request
  Approval-->>Approver: Notify with impact and evidence
  Approver->>Approval: Approve or reject
  Approval->>Audit: Record decision and identity
  Approval-->>Orch: Decision and approval reference
  alt Approved and still valid
    Orch->>API: Execute with idempotency key + approval reference
    API->>API: Re-authorize and revalidate business state
    API->>System: Apply domain operation
    System-->>API: Result
    API-->>Orch: Operation status
  else Rejected, expired or no longer valid
    Orch->>Orch: Stop and mark workflow accordingly
  end
  Orch->>Audit: Record final outcome and correlation
```

## 3. Asynchronous long-running workflow
```mermaid
sequenceDiagram
  autonumber
  participant Orch as Orchestrator
  participant API as Domain API
  participant SB as Azure Service Bus
  participant Worker as Worker
  participant State as Workflow State
  participant User as User / Client

  Orch->>API: Submit approved long-running command
  API->>State: Persist pending operation + idempotency key
  API->>SB: Publish command
  API-->>Orch: 202 Accepted + operation ID
  Orch-->>User: Return operation reference
  SB->>Worker: Deliver command (at least once)
  Worker->>State: Check idempotency and status
  Worker->>Worker: Execute with bounded retries
  Worker->>State: Persist terminal result
  Worker-->>SB: Complete message
  User->>API: Query operation status
  API->>State: Read status
  API-->>User: Current status and result reference
```

Service Bus delivery is treated as at-least-once. Consumers must be idempotent. Do not assume exactly-once business execution across distributed systems.
