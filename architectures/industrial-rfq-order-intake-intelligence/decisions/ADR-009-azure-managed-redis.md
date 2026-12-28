# ADR-009: Azure Managed Redis for distributed caching

- **Status:** Proposed
- **Date:** 2026-12-28
- **Decision area:** Caching and transient derived data
- **Scope:** Industrial RFQ and order intake reference architecture

## Context

The solution has repeated query embeddings, repeated knowledge retrieval patterns and a limited set of stable reference questions. It also needs low-latency shared caching across multiple Azure orchestration instances. Cache failure must not compromise business correctness or block intake.

## Decision

Adopt **Azure Managed Redis** as the preferred distributed cache for a new Azure implementation, subject to region/SKU availability, capacity testing and security validation.

Use Redis for:
- query embedding cache;
- short-lived retrieval-result references;
- tightly allowlisted semantic response cache after evaluation;
- short-lived, non-authoritative coordination hints where appropriate.

Use Azure AI Search for hybrid/vector retrieval and durable indexed chunks. Use governed storage for ingestion artefacts and embeddings where needed. Use Dataverse and ERP for authoritative business state. Redis is not a system of record, vector search replacement or sole idempotency store.

## Rationale

- Provides a managed, low-latency shared cache.
- Fits cache-aside patterns across horizontally scaled services.
- Supports AI application patterns such as semantic caching, while application code remains responsible for authorization, freshness and reuse policy.
- Azure Managed Redis uses the Redis Enterprise architecture and supports sharding/parallel execution.
- Microsoft has announced retirement of Azure Cache for Redis Basic, Standard and Premium tiers on 30 September 2028; the reference design should prefer the successor offering for new deployments.

## Configuration principles

- Private endpoint, private DNS and public network access disabled.
- TLS and Microsoft Entra authentication using managed identity; disable access keys after migration/testing.
- Same region as the application tier.
- High availability and zone redundancy for production where supported and justified.
- Prefer OSS clustering for general cache workloads when clients are cluster-aware.
- RediSearch is not required in this architecture because Azure AI Search owns vector and hybrid retrieval. If Redis modules are later required, validate module/clustering policy constraints before provisioning; some choices are immutable.
- Use bounded TTLs, explicit eviction policy, connection pooling, client timeouts, circuit breakers and capacity alerts.
- Do not enable persistence or geo-replication unless cache recovery requirements justify their overhead and cost.

## Security and correctness constraints

- Authorization occurs before cache lookup where protected data could be disclosed.
- Cache keys include tenant, security scope, resource/index version and model/prompt version as applicable.
- Revalidate source permissions and citations before returning cached references or answers.
- Never share transaction-specific customer data across customers.
- Cache outage causes cache bypass and source retrieval; no business transaction is lost.
- Redis locks or keys may provide an optimization but never replace durable uniqueness constraints, Dataverse state or ERP idempotency.

## Alternatives considered

### Azure Cache for Redis Basic/Standard/Premium
Not selected for a new design because Microsoft has announced retirement of these tiers in 2028 and recommends migration to Azure Managed Redis.

### In-process memory only
Insufficient as the only cache because it is not shared across instances and is lost on worker recycle. Retain as an optional L0 cache for small immutable values.

### Azure AI Search only
Remains the retrieval/indexing service, but is not a general-purpose low-latency distributed cache for query embeddings and application-level response reuse.

### Database-backed cache
Possible for durable or queryable artifacts, but not preferred for low-latency transient cache operations.

## Consequences

Positive:
- Shared cache across horizontally scaled application instances.
- Reduced repeated embedding and retrieval work where traffic patterns justify it.
- Clear separation between retrieval index, transient cache and authoritative data.

Trade-offs:
- Additional Azure cost and operational dependency.
- Cache key design, invalidation and ACL correctness require careful engineering.
- Cluster-aware client compatibility and network configuration must be tested.
- Cache misses and Redis outage increase downstream load; source services need rate limits and resilience.

## Validation required before production

- Benchmark representative key sizes, value sizes, concurrency and read/write mix.
- Validate selected region, SKU, HA and clustering support.
- Test Entra authentication/token refresh and private DNS/network path.
- Test cache outage, failover, memory pressure and eviction.
- Test ACL revocation, source deletion, index rebuild and model/prompt version change.
- Measure hit ratio, p95/p99 latency, source-query amplification and cost per intake.

## Microsoft references

- [Azure Managed Redis architecture](https://learn.microsoft.com/azure/redis/architecture)
- [Azure Managed Redis Well-Architected guidance](https://learn.microsoft.com/azure/well-architected/service-guides/azure-managed-redis)
- [Azure caching guidance](https://learn.microsoft.com/azure/architecture/best-practices/caching)
- [Azure Cache for Redis retirement FAQ](https://learn.microsoft.com/azure/azure-cache-for-redis/retirement-faq)
