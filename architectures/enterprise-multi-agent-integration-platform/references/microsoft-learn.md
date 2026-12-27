# Microsoft Learn References

Product names, feature support, API versions, licensing, region availability and preview/GA status change. Revalidate each item during implementation and record date, tenant and region assumptions.

## Agent platform and architecture
- [Microsoft Foundry Agent Service overview](https://learn.microsoft.com/en-us/azure/ai-foundry/agents/overview?view=foundry) — agent types, runtime, identity, networking, tools and lifecycle.
- [What is Microsoft Foundry?](https://learn.microsoft.com/en-us/azure/ai-foundry/what-is-azure-ai-foundry) — platform overview and enterprise capabilities.
- [Baseline Microsoft Foundry reference architecture](https://learn.microsoft.com/en-us/azure/architecture/ai-ml/architecture/baseline-openai-e2e-chat) — enterprise baseline, alternatives and design trade-offs.
- [Build a multiple-agent workflow automation solution with Microsoft Agent Framework](https://learn.microsoft.com/en-us/azure/architecture/ai-ml/idea/multiple-agent-workflow-automation) — code-first orchestration and deployment.
- [AI agent orchestration patterns](https://learn.microsoft.com/en-us/azure/architecture/ai-ml/guide/ai-agent-design-patterns) — single-agent versus multi-agent, sequential, concurrent, handoff and other patterns.

## Integration and MCP
- [Overview of MCP servers in Azure API Management](https://learn.microsoft.com/en-us/azure/api-management/mcp-server-overview) — exposing APIs as MCP tools and applying policies.
- [Secure access to MCP servers in Azure API Management](https://learn.microsoft.com/en-us/azure/api-management/secure-mcp-servers) — authentication and authorization.
- [Azure API Center overview](https://learn.microsoft.com/en-us/azure/api-center/overview) — API inventory and governance.
- [Azure Service Bus messaging overview](https://learn.microsoft.com/en-us/azure/service-bus-messaging/service-bus-messaging-overview) — durable enterprise messaging.
- [Event Grid overview](https://learn.microsoft.com/en-us/azure/event-grid/overview) — event routing and distribution.

## Knowledge and retrieval
- [Security filters for trimming results in Azure AI Search](https://learn.microsoft.com/en-us/azure/search/search-security-trimming-for-azure-search) — security trimming patterns.
- [Azure AI Search vector search](https://learn.microsoft.com/en-us/azure/search/vector-search-overview) — vector retrieval concepts.
- [RAG in Azure AI Search](https://learn.microsoft.com/en-us/azure/search/retrieval-augmented-generation-overview) — retrieval-augmented generation architecture.

## Identity and security
- [Managed identities for Azure resources](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/overview) — workload identity without embedded credentials.
- [Microsoft identity platform and OAuth 2.0](https://learn.microsoft.com/en-us/entra/identity-platform/v2-oauth2-auth-code-flow) — delegated user sign-in flow.
- [Azure Key Vault overview](https://learn.microsoft.com/en-us/azure/key-vault/general/overview) — secrets, keys and certificates.
- [Azure Well-Architected Framework for AI workloads](https://learn.microsoft.com/en-us/azure/well-architected/ai/) — AI workload design considerations.

## Evaluation and operations
- [Observability in generative AI with Microsoft Foundry](https://learn.microsoft.com/en-us/azure/foundry/concepts/observability) — tracing, evaluation and monitoring.
- [Azure Monitor overview](https://learn.microsoft.com/en-us/azure/azure-monitor/fundamentals/overview) — monitoring platform.
- [Application Insights overview](https://learn.microsoft.com/en-us/azure/azure-monitor/app/app-insights-overview) — application performance and distributed tracing.

These references support capability investigation and architectural choices; they do not prove every feature is available in every region, tier, API version or deployment topology. Validate current documentation, service limits, security guidance and licensing before implementation.
