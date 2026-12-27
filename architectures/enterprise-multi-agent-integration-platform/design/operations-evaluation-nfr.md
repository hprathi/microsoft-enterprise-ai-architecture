# Operations, Evaluation and Non-Functional Requirements

## 1. Operating model
Operate the platform as a distributed application with AI-specific quality risks. A successful HTTP response is not proof of a successful business task. Correlate user request, orchestration, agent execution, retrieval, tool invocation, approval and final outcome.

## 2. Observability
Capture correlated traces and metrics across the experience/API gateway, orchestration and state transitions, agent/model versions and token usage, knowledge retrieval and filters, MCP/API tool calls, asynchronous commands/events, approvals and final outcome.

Use Microsoft Foundry observability/evaluation where available, integrated with Azure Monitor and Application Insights. Use OpenTelemetry-compatible correlation where supported. Do not log full prompts, documents or tool payloads by default; redact or selectively capture under approved diagnostic policy.

## 3. Core measures
| Dimension | Example measure | Notes |
|---|---|---|
| Business outcome | Correctly resolved/advanced request rate | Define with business owner and independent labels |
| Task completion | Workflow completion by task type | Track blocked, abandoned and escalated separately |
| Grounding | Groundedness and source relevance | Check citations against retrieved evidence |
| Tool correctness | Correct tool selection and valid arguments | Include negative and unauthorized cases |
| Safety | Policy violations and unsafe action proposals | Risk-specific release gates |
| Latency | End-to-end and per-step p50/p95 | Separate model, retrieval, tool and approval wait |
| Reliability | Agent/tool success, timeout and retry rates | Track dependency-specific failure |
| Cost | Cost per completed task and per agent | Include model, search, compute, logs and network |
| Human oversight | Approval/rejection/override and review time | Rejection may reveal recommendation quality issues |
| Security | Unauthorized attempts and policy denials | Avoid exposing sensitive data in telemetry |

Set thresholds after baseline measurement and business risk analysis. Do not invent universal targets.

## 4. Evaluation strategy
Maintain versioned datasets with routine and adversarial examples: ambiguous requests, cross-domain tasks, conflicting/stale/missing knowledge, permission-denied records, prompt injection, malformed tool arguments, unavailable dependencies, duplicate/replayed commands, approval rejection/expiry and model/prompt/tool regressions.

Use deterministic assertions for schemas, permissions, business invariants and workflow states. Use model-assisted evaluators for groundedness and relevance, calibrated against human-reviewed samples. Never rely exclusively on an LLM judge for security or transaction authorization.

## 5. Release gates
Schema/contract tests; functional workflow tests; identity and negative authorization tests; retrieval permission and citation tests; prompt-injection and unsafe-output tests; tool-abuse/idempotency tests; resilience/timeout tests; quality regression against approved baseline; latency/cost regression checks; operational readiness and rollback review.

Model, prompt, tool schema, retrieval index, orchestration code or policy changes trigger appropriate re-evaluation.

## 6. Reliability patterns
Use explicit per-step/end-to-end deadlines, bounded retries with backoff and jitter for transient failures, idempotency keys, circuit breakers, durable workflow state/checkpoints, dead-letter handling and replay controls, graceful degradation, compensation workflows for multi-step processes, versioned APIs, rate/concurrency limits and model/tool budgets.

Service Bus delivery is treated as at-least-once. Consumers must be idempotent. Do not assume exactly-once business execution across distributed systems.

## 7. SLO design template
Set targets only after workload discovery. Define availability by user journey, end-to-end response/completion latency, task completion/escalation rate, groundedness by use case, tool success and authorization-denial correctness, recovery time/data-loss tolerance, cost ceiling per task, and approval wait as a separate human-process metric. Specify measurement window, percentile, exclusions, owner and error-budget policy.

## 8. Incident response
Classify incidents as security/privacy, unsafe action, quality regression, dependency outage, latency/cost exhaustion or data integrity. Provide kill switches to disable an agent, tool, model route or write capability independently. Preserve necessary audit evidence while respecting privacy and retention. Define rollback to approved agent, prompt, model and tool versions.

## 9. FinOps
Attribute usage by tenant, application, workflow, agent and model deployment where supported. Track tokens, retries, retrieval volume, tool calls, compute, telemetry and idle capacity. Apply budgets, quotas and alerts. Compare multi-agent cost against a single-agent baseline for the same task.

## 10. Ownership
| Capability | Accountable owner |
|---|---|
| Business outcome/action policy | Business product owner |
| Architecture/NFRs | Solution or enterprise architect |
| Agent quality/evaluation | AI product/engineering owner |
| Identity/data/security controls | Security and platform owners |
| Domain APIs/business invariants | Domain system owner |
| Runtime/monitoring/incident response | SRE/platform operations |
| Data permissions/freshness | Knowledge/data owners |
