# Implementation Roadmap

## 1. Delivery approach
Architecture-first with selective proof-of-concept implementation. Validate high-risk architectural assumptions and demonstrate a credible end-to-end slice, not a full enterprise product. Use synthetic data and a non-production tenant. Do not connect this portfolio PoC to employer or customer environments.

## 2. Phased plan
| Phase | Focus | Key activities | Exit evidence |
|---|---|---|---|
| 0. Discovery | Business and architecture baseline | Define use cases, actors, data classes, risk tier, success measures and constraints | Context diagram, requirements and assumptions |
| 1. Platform foundation | Identity and API boundary | Entra authentication, API façade, correlation IDs, basic telemetry, environment separation | Token validation and negative authorization test |
| 2. Single-agent baseline | Establish control | One specialist with narrow tools and knowledge; measure baseline | Working single-agent scenario and evaluation results |
| 3. Multi-agent slice | Validate specialization | Add second specialist, deterministic workflow, schema validation and bounded parallel analysis | End-to-end trace and comparison with baseline |
| 4. Knowledge and tools | Validate enterprise access | Permission-aware retrieval and one read-only business API/MCP tool | Access-control tests, source citations and tool contract |
| 5. Human approval | Validate safe action path | Proposed action, approval record and domain API execution gate | Rejection, expiry, replay and approved execution tests |
| 6. Operational readiness | Validate production concerns | Resilience, evaluation, dashboards, cost attribution, incident and rollback exercises | Assurance report and runbook |

## 3. Portfolio deliverables
Business context and outcomes; requirements and use cases; logical/deployment/trust-boundary/sequence diagrams; agent catalogue and contracts; data classification and flow; identity/authorization/threat model; API/MCP contracts; NFRs/resilience/operations; evaluation dataset and release gates; ADRs; roadmap and assumptions register; Microsoft Learn references and product caveats.

A proof of concept is a separate status and must include reproducible steps, environment prerequisites, test evidence and known limitations.

## 4. Suggested first PoC slice
Use a fictional service delivery request:
1. User asks for a summary of a customer-impacting delivery issue.
2. Customer Operations specialist retrieves a synthetic case record.
3. Project Delivery specialist retrieves synthetic milestone and resource status.
4. Knowledge specialist retrieves a policy/runbook document from a small synthetic corpus.
5. Orchestrator validates outputs and synthesises a response with evidence.
6. A proposed change is displayed but not executed in the first slice.

This validates multi-agent coordination without exposing a write path. Add human approval and a simulated domain command only after identity, authorization and audit controls are proven.

## 5. Architecture decisions to validate
Foundry-managed prompt/hosted agents versus application-hosted Agent Framework workflow; deterministic versus managed connected-agent orchestration; MCP versus direct API contracts; Azure AI Search / Foundry IQ and ACL enforcement; workflow state store; private networking and regional support; model choice; observability/evaluation feature availability.

## 6. Suggested five-hour weekly allocation
- 1 hour: Microsoft Learn and product capability validation.
- 2 hours: architecture/design artefacts and diagrams.
- 1 hour: threat model, NFRs and ADR review.
- 1 hour: prototype or evaluation evidence.

Each week should produce a reviewable artefact; avoid spending the full period consuming courses.

## 7. Definition of done
A Principal Applied AI Architect reviewer can understand the business problem, challenge the architecture, trace a request end to end, identify trust boundaries, understand failure modes, review evaluation and see which assumptions remain unvalidated. Diagrams rendering or agents responding in a playground is not sufficient.
