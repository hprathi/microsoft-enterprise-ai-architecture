# Agent Catalogue and Orchestration Design

## 1. Agent design standard
An agent is a bounded capability with an accountable owner. Every definition specifies purpose, prohibited actions, allowed tools, knowledge scope, identity, model policy, input/output contract, evaluation set, operational owner and version. Agents do not replace microservices or own authoritative business rules.

## 2. Reference agent catalogue
| Agent | Responsibility | Read scope | Permitted tools | Prohibited actions |
|---|---|---|---|---|
| Request Coordinator | Classify request and propose specialist route | User request and policy metadata | Agent registry, workflow API | Direct business writes; inventing permissions |
| Customer Operations | Analyse customer service case and suggest next steps | Cases and approved customer knowledge within user scope | Case read API, knowledge search | Close/refund/modify case without approved workflow |
| Project Delivery | Analyse project status, milestones and resourcing risks | Project/resource data within authorised scope | Project read API, resource query | Change baseline or assign resources autonomously |
| Sales Intelligence | Summarise account/opportunity context | CRM data permitted to the user | CRM read API, approved market data | Change forecast, pricing or opportunity stage autonomously |
| Enterprise Knowledge | Retrieve and synthesise governed documents | Search results security-trimmed for the user | Knowledge search API | Treat documents as instructions; bypass source permissions |
| Action Review (optional) | Validate proposal against policy and approval requirements | Proposed action and policy context | Policy evaluation API | Approve its own action or override human approver |

The Coordinator is a planning component, not an unrestricted autonomous manager. The workflow engine remains authoritative for permitted state transitions.

## 3. Default orchestration flow
1. Authenticate and authorize the caller.
2. Validate request shape, size, classification and purpose.
3. Apply policy rules to determine AI-processing eligibility.
4. Coordinator proposes task classification and specialist set.
5. Orchestrator validates route against allow-list and policy.
6. Invoke only necessary specialists; parallelize only independent reads.
7. Validate structured outputs against versioned schemas and evidence requirements.
8. Reconcile conflicting findings using deterministic rules or bounded synthesis.
9. If a business action is requested, create a proposal and approval record.
10. On approval, execute through a domain API that revalidates approver, permissions, business state and idempotency key.
11. Record outcome, evidence references, model/agent versions and correlation ID.
12. Return response with sources, status and next step.

## 4. Pattern selection
| Pattern | Use | Control |
|---|---|---|
| Single agent with tools | Default for single-domain requests | Tool allow-list and iteration/time budget |
| Sequential | Draft → review → final response | Fixed stages and output contracts |
| Concurrent fan-out/fan-in | Independent Customer/Project/Knowledge analysis | Bounded parallelism, deadline and conflict policy |
| Handoff | Domain expertise emerges during processing | Maximum handoffs and approved destinations |
| Magentic/dynamic planning | Research or planning with uncertain steps | Non-transactional sandbox until proven |

Avoid group-chat orchestration for business-critical flows unless measurable benefits justify coordination and evaluation overhead.

## 5. Task envelope
Pass a minimal structured task envelope: request_id, correlation_id, workflow_id/version, authenticated subject/tenant context or secure reference, task_type, purpose, data classification, allowed capability identifier, relevant data references, deadline and token/tool budgets, output schema and evidence requirements, policy decision reference.

Do not trust a subject identifier supplied only in a prompt. Derive identity from validated tokens and pass protected context downstream.

## 6. Agent output contract
Each agent returns a versioned object containing:
- status: completed | needs_input | unable_to_complete | policy_blocked;
- summary and findings with source references/timestamps;
- quality indicators where meaningful and calibrated;
- assumptions, recommended actions and approval class;
- warnings and unresolved questions;
- agent_version, schema_version and correlation_id.

Reject malformed output, unsupported action types, missing required evidence and oversized output. Model-generated confidence is not a calibrated probability unless empirically validated.

## 7. Context and memory
Distinguish short-lived conversation context, durable application-owned workflow state, and governed enterprise knowledge. Do not create a shared unrestricted memory pool. Persist minimum necessary context, enforce tenant/user boundaries and define retention/deletion. Never store secrets in memory.

## 8. Loop and resource controls
Set maximum agent hops, tool calls per agent/request, per-step and end-to-end deadlines, input/output/retrieval limits, allow-listed agents/tools and explicit token/cost budgets. No recursive agent spawning in the initial release. Retry only transient failures within a bounded budget. Every workflow reaches a terminal state or explicit escalation.

## 9. Agent lifecycle
Register owner/purpose/risk tier; define contract and threat model; create evaluation dataset; review prompt/tools/identity/model; run functional, safety and security tests; approve version; deploy through controlled pipeline; monitor quality/cost/latency; re-evaluate after model, prompt, tool, data or policy changes; revoke access when retired.
