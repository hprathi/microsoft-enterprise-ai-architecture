# API security and governance

**Logical security boundary for enterprise APIs**

```mermaid
flowchart LR
    C["Dynamics 365 / Power Platform<br/>or external client"] --> ID["Microsoft Entra ID<br/>Token issuance"]
    C --> GW["Azure API Management"]
    ID -. "Access token" .-> GW

    subgraph Gateway["Gateway controls"]
      GW --> V["Validate token<br/>issuer, audience, claims"]
      V --> P["Apply API policies<br/>rate limit, quota, validate,<br/>route and transform"]
    end

    P --> MI["Backend identity<br/>Managed identity where supported"]
    MI --> S["Integration service<br/>Function / Logic App / API"]
    S --> B["Backend system<br/>Dataverse / ERP / service"]

    B --> AUTH["Backend authorisation<br/>Dataverse privileges,<br/>business rules and data access"]
    AUTH --> B

    K["Key Vault<br/>Secrets / certificates"] -. "Controlled retrieval" .-> S
    MON["Azure Monitor / App Insights<br/>Logs, metrics and correlation"] -. "Telemetry" .-> GW
    MON -.-> S
    MON -.-> B
```

## Security responsibilities

1. Entra ID authenticates the workload or user and issues tokens for the intended resource.
2. APIM validates and applies gateway policies to requests that pass through it.
3. The integration service authenticates to downstream systems using an appropriate supported identity mechanism.
4. The backend enforces its own authorisation, data access and business invariants.
5. Monitoring captures useful correlation and operational telemetry without exposing credentials or unnecessary sensitive data.

**Important:** APIM is not an identity provider and does not replace backend authorisation. A gateway policy must not be the only control protecting a Dataverse record or ERP transaction. Ensure that the backend cannot be reached through an unintended route that bypasses the security design.
