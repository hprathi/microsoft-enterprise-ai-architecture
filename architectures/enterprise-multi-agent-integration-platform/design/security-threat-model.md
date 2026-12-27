# Security Architecture and Threat Model

## 1. Security objectives
Protect enterprise data, user identity, business transactions and platform availability. Enforce security through identity-aware services and data controls, not prompt wording alone.

## 2. Identity model
| Caller | Identity pattern | Validation |
|---|---|---|
| Employee in Teams/web app | Entra ID user token | Tenant, issuer, audience, signature, expiry, scopes/roles |
| Orchestration workload | Managed/workload identity | Explicit RBAC and resource audience |
| Foundry agent | Dedicated agent identity where supported | Scoped permissions, resource and network access |
| Tool/API caller | Workload identity or delegated user context | Backend authorization and operation policy |
| Human approver | Entra ID user identity | Role, separation of duties and step-up where required |

Use delegated user context when downstream resources must enforce user permissions. Use workload identity for legitimate application operations. Never silently substitute privileged application identity for a user when accessing user-scoped data.

## 3. Authorization controls
- Enforce authorization at business APIs and data sources.
- Use least-privilege app roles, scopes and Azure RBAC.
- Separate read and write operations into distinct tools and permissions.
- Use per-agent identities or isolated workload identities where supported and justified.
- Do not give the coordinator broad access merely because it coordinates.
- Enforce record, row, document and field permissions at the authoritative source or trusted policy enforcement point.
- Revalidate current business state immediately before execution.
- Treat MCP as a protocol, not an authorization model.

## 4. Threat model
| Threat | Example | Mitigations | Evidence |
|---|---|---|---|
| Prompt injection | Retrieved document instructs agent to reveal data | Treat content as data, source isolation, adversarial tests, tool restrictions | Injection test results |
| Cross-agent privilege escalation | Specialist asks another agent to use a broader tool | Explicit identities, route allow-list, backend authorization | Identity and authorization tests |
| Confused deputy | Orchestrator uses broad privilege on behalf of user | Delegated context or explicit service policy; no implicit elevation | Token-flow design and API tests |
| Data exfiltration | Confidential data appears in response or telemetry | Classification, minimisation, output filtering, redaction and DLP | Data-flow review |
| Tool abuse | Prompt induces destructive action | Read/write separation, schema validation, approval, idempotency | Tool abuse tests |
| IDOR | User changes record ID in tool request | Server-side object-level authorization on every operation | Negative authorization tests |
| Model/provider risk | Data sent to unapproved region/model | Approved model catalogue, region/data policy and contract review | Model approval record |
| Supply-chain compromise | Dependency or tool definition changes maliciously | Dependency scanning, code review, pinned versions, signed artefacts | CI security results |
| DoS/cost exhaustion | Agent loops or parallel fan-out multiplies calls | Rate limits, quotas, budgets, concurrency limits, circuit breakers | Load/abuse tests |
| Audit gaps | Tool call or approval cannot be reconstructed | Correlation IDs and controlled audit records | Audit reconstruction exercise |

## 5. Human approval
Require human approval for changes to customer/employee records, financial or contractual commitments, project baselines or resource allocations, restricted data disclosure, or hard-to-reverse actions.

Approval records show operation, target, justification, evidence, impact, reversibility, requester, execution identity, expiry and approver decision. Backend rechecks authorization, policy and record state immediately before execution. An agent cannot approve its own proposal.

## 6. Network and secrets
Prefer private connectivity for supported services; use private DNS and egress controls; use managed identity instead of secrets where possible; store unavoidable secrets/certificates in Key Vault and rotate them; restrict outbound access to approved endpoints; validate private networking per service/tier/region. Never put credentials or tokens in prompts, source code, agent instructions or logs.

## 7. Data protection
Classify data before model processing; minimise prompt and inter-agent payloads; apply permission-aware retrieval; redact sensitive values from traces/logs; define retention, deletion, legal hold and residency; review data-processing terms. Use synthetic or approved anonymised data in the portfolio PoC.

## 8. Secure tool design
Every tool has a stable name, owner, version, purpose, schema, identity requirement, authorization rule, side-effect classification, timeout, rate limit, audit event and failure contract. Avoid generic tools such as execute_sql, run_shell, arbitrary_http or unrestricted_record_update. Validate input server-side and enforce business invariants in domain services.

## 9. Release security gates
Threat model review; identity/permission matrix; negative authorization tests; prompt-injection and tool-abuse tests; data-flow/logging review; dependency/container scans; secret/network verification; approval/audit reconstruction; incident response and rollback documentation.

This is a design baseline, not a claim of regulatory compliance or certification. Map controls to applicable organisational policies and legal obligations.
