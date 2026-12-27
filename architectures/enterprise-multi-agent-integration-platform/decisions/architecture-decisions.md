# Architecture Decision Records

Baseline decisions for this reference design. Revisit when workload requirements or Microsoft service capabilities change.

## ADR-001: Deterministic orchestration for business workflow control
**Status:** Accepted for reference baseline.

**Context:** Cross-domain requests require explicit routing, state transitions, approvals, retry budgets and auditability.

**Decision:** Keep workflow state machine and critical transitions in an application-owned orchestration service. Use Microsoft Agent Framework as the code-first orchestration option. Agent reasoning may propose a route or plan, but the orchestrator validates it against policy and allowed transitions.

**Consequences:** Greater control and testability, with additional application engineering and operational responsibility. Foundry-managed connected-agent orchestration remains an option for simpler conversational scenarios.

## ADR-002: Specialist agents only where specialization has measurable value
**Status:** Accepted.

**Context:** Multiple agents can improve domain focus and security separation but add latency, cost and coordination failure modes.

**Decision:** Start with a single-agent baseline and add specialists only when domain complexity, tool boundaries, independent analysis or access isolation justify them.

**Consequences:** Compare multi-agent evaluation and cost against a single-agent implementation.

## ADR-003: Business authorization remains in domain APIs
**Status:** Accepted.

**Context:** Agent instructions and tool descriptions cannot enforce authoritative business permissions.

**Decision:** Every business API validates caller identity, object-level permissions, business rules and current record state. MCP is a tool protocol, not the security authority.

**Consequences:** Some authorization logic may be repeated or centralised in policy services, but business integrity is not delegated to probabilistic components.

## ADR-004: Separate read and write tools
**Status:** Accepted.

**Context:** Read capability and consequential write capability have different risk profiles.

**Decision:** Publish distinct narrow tools and permissions. Write actions require a separate approval record and server-side revalidation.

**Consequences:** More contracts and workflow steps, but lower risk of accidental or prompt-induced side effects.

## ADR-005: Asynchronous messaging only for durable work
**Status:** Accepted.

**Context:** Not every agent tool call requires a broker. Long-running commands and event-driven processes need durable delivery and decoupling.

**Decision:** Use synchronous APIs for bounded reads/commands; Service Bus for durable commands and workflow work; Event Grid for event distribution.

**Consequences:** Messaging introduces eventual consistency, duplicate delivery and operational complexity. Consumers must be idempotent.

## ADR-006: Workflow state is separate from conversation history
**Status:** Accepted.

**Context:** Conversation transcripts are not reliable business process state and can contain unnecessary personal or sensitive data.

**Decision:** Persist minimal workflow state, approval and audit references in an application-owned store. Define retention and access controls separately for conversation data.

**Consequences:** Requires explicit state schema, retention and recovery design.

## ADR-007: Permission-aware retrieval
**Status:** Accepted.

**Context:** Enterprise knowledge may contain content the requesting user is not entitled to see.

**Decision:** Apply source permissions and security trimming at retrieval time. Do not rely on prompt instructions to hide restricted search results.

**Consequences:** Ingestion must preserve ACL metadata and source lifecycle changes; tests must include users with different permissions.

## ADR-008: Observability and evaluation are release controls
**Status:** Accepted.

**Context:** Agent behaviour can regress when models, prompts, tools, policies or knowledge change.

**Decision:** Maintain versioned evaluation sets, traces, quality/safety metrics and automated release gates. Use deterministic tests for security and business invariants.

**Consequences:** Adds evaluation dataset ownership and release engineering effort but makes changes measurable and auditable.
