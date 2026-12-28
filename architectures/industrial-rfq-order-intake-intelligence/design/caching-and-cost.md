# Caching, embedding lifecycle and cost optimisation

## 1. Design objective and technology decision

Caching is a first-class, cross-cutting capability. The objective is to reduce repeated parsing, embedding generation, retrieval and model inference while preserving freshness, provenance, authorization and business correctness.

**Preferred distributed cache for a new Azure implementation: Azure Managed Redis (AMR).** Use it as a low-latency shared cache for transient, derived data. Keep Azure AI Search as the enterprise retrieval/indexing service and keep authoritative business data in SharePoint, Dataverse and ERP. Redis is not a replacement for Azure AI Search, Dataverse, a durable event store or the source documents.

Microsoft states that Azure Cache for Redis Basic, Standard and Premium tiers are scheduled for retirement on 30 September 2028 and recommends moving to Azure Managed Redis. For a new reference design, do not select the retiring Azure Cache for Redis tiers unless a specific compatibility or migration constraint justifies it.

## 2. Cache architecture and placement

| Layer | Technology | Data / responsibility | Durability expectation |
|---|---|---|---|
| L0 process cache | In-process memory in Functions/container workers | Small immutable configuration, schema metadata, static routing tables | Disposable; short TTL |
| L1 shared distributed cache | Azure Managed Redis | Query embeddings, retrieval references, carefully allowlisted semantic responses, short-lived coordination data | Disposable; rebuildable |
| L2 durable derived knowledge | Azure AI Search + approved ingestion artefacts in Blob/ADLS or other governed storage | Indexed chunks, vector representations, source/version metadata | Rebuildable from source and ingestion pipeline |
| System of record | SharePoint, Dataverse, ERP | Original documents, business workflow, orders and authoritative records | Authoritative; governed by each system |

Do not put original RFQ/PO binaries, authoritative approval state, accepted orders or irreplaceable business records in Redis.

## 3. Cache use cases and policy

| Cache type | Store in Redis? | Suggested initial TTL | Key dimensions | Notes |
|---|---|---:|---|---|
| Query embedding | Yes, if repetition justifies it | 15–60 minutes | Tenant, normalized query hash, embedding model/deployment version, dimensions, preprocessing version | Avoid retaining raw sensitive queries in keys or logs |
| Retrieval result references | Yes, cautiously | 1–5 minutes | Tenant, query hash, index generation, filters, principal/ACL scope fingerprint | Prefer storing chunk IDs and source references, not full passages; re-authorize before returning |
| Semantic answer | Allowlist only | 1–10 minutes initially | Tenant, permission scope, query intent hash, source/index version, prompt version, model version, locale | Only stable, low-risk reference questions; validate citations and access before reuse |
| Parsed document output | Usually durable artefact store, not Redis | N/A | Content hash, parser/OCR version, extraction schema version | Large OCR payloads belong in governed storage |
| Embeddings | Durable index/artefact store, not Redis as primary store | N/A | Chunk hash, embedding model/version, dimensions, chunking version | Persist in AI Search vector index and/or governed ingestion artefact store |
| Customer/product reference lookups | Possibly | 1–5 minutes | Tenant, master-data version, entity key | Only where source freshness and invalidation are defined |
| Workflow/approval state | No, not authoritative | N/A | Durable business key | Dataverse/workflow store is authoritative |
| Idempotency | Redis may provide a fast duplicate hint, never sole authority | Short operational TTL | Tenant, source submission ID, operation ID | Durable uniqueness/alternate key and transaction checks remain authoritative |
| ERP write result | No as authoritative state | N/A | Transaction ID | Persist response and status in integration transaction record |

TTL values are starting hypotheses for load testing, not production defaults. Tune by source volatility, business impact, query repetition, data classification and freshness objectives.

## 4. Embedding lifecycle

Use a deterministic document/chunk identity composed of:
- source system and immutable item identifier;
- source version/ETag or content fingerprint;
- normalized content hash;
- parser/OCR version;
- chunking strategy/version;
- embedding model/deployment identifier and version;
- embedding dimensions and preprocessing configuration.

Persist embeddings for unchanged chunks. Recompute only changed chunks when the chunking and embedding contracts permit safe reuse. Rebuild when the embedding model, dimensions, normalization, parser or chunking strategy changes. Keep index aliases or versioned indexes to support controlled migration and rollback.

Redis may cache repeated query vectors, but it should not be the durable home of the knowledge corpus or document embeddings.

## 5. Cache key design

Use a versioned, opaque key. Example logical structure:

`rfq:v1:{cacheType}:{tenantHash}:{securityScopeHash}:{resourceVersion}:{payloadHash}`

Include only dimensions relevant to the specific cache type:
- tenant or data partition;
- normalized query/intent hash;
- principal or effective permission-scope fingerprint where user-specific;
- index generation and source version;
- metadata filters such as region, language and product family;
- model/deployment and embedding dimensions;
- prompt/template and response schema version;
- locale and any business-rule version that changes the answer.

Hash sensitive identifiers and do not place email addresses, customer names, RFQ text, access tokens or document contents in Redis key names. A permission fingerprint is a partitioning hint, not proof of authorization.

## 6. Authorization, freshness and invalidation

1. Authenticate and authorize the requester before any cache lookup that could disclose protected information.
2. Scope cached results by tenant and effective permission context.
3. Revalidate source access before returning cached chunk references, passages or citations.
4. Subscribe to source-change and permission-change events where available; invalidate or quarantine affected entries.
5. Propagate document deletion, retention actions, SharePoint ACL changes and source-version changes to the index and relevant cache namespaces.
6. Use short TTLs as a safety net, not as the primary permission-revocation mechanism.
7. If permission freshness cannot be established, bypass the cache and retrieve through the authorization-enforcing path.
8. Never share customer-specific RFQ, PO, contract, pricing or negotiation analysis across customers.
9. Never cache approval decisions, authorization decisions, ERP write commands or transaction outcomes as a substitute for reading their authoritative state.

## 7. Cache-aside runtime pattern

1. Orchestrator requests a retrieval result through the retrieval service.
2. Retrieval service authenticates caller and establishes tenant/security context.
3. Service calculates a versioned cache key.
4. On hit, it validates cache entry age, index/source generation and permission context; it rechecks access to source references.
5. On miss or failed validation, it queries Azure AI Search with security filters and obtains current source references.
6. It stores only the minimum reusable result in Redis with a bounded TTL.
7. It returns authorised passages and citations to the caller.
8. On Redis timeout or outage, the service bypasses Redis and queries Azure AI Search directly, subject to normal rate limits and circuit breakers.

The cache must not become a hard dependency for business processing. Degraded mode should remain correct, even if slower and more expensive.

## 8. Azure Managed Redis configuration baseline

For a new Azure deployment, validate the selected region, SKU, quotas, service features and client compatibility, then apply these defaults where supported:

- Place Redis in the same Azure region as the orchestration/retrieval workloads.
- Use private endpoint connectivity, private DNS and disable public network access.
- Use TLS and Microsoft Entra authentication with managed identities; disable access-key authentication after all clients are migrated and tested.
- Enable high availability and zone redundancy for production where supported and justified by the service SLO.
- Prefer OSS clustering for general cache throughput when the application uses a compatible cluster-aware client.
- If a Redis module such as RediSearch is genuinely required, verify module and clustering-policy requirements at creation. Microsoft guidance specifies Enterprise clustering for RediSearch and NoEviction; this design does not require Redis vector search because Azure AI Search owns retrieval.
- Treat clustering policy and module selection as architectural decisions: some settings cannot be changed in place. Validate before provisioning.
- Configure connection pooling, bounded pipelines, timeouts, retries and circuit breakers.
- Set an eviction policy appropriate to disposable cache data and monitor memory pressure and evictions. Do not select NoEviction casually; it requires explicit capacity management and cleanup.
- Enable diagnostics and alert on server load, memory, connections, bandwidth, evictions, hit ratio, client timeouts and p95/p99 application latency.
- Load test with representative key sizes, value sizes, read/write mix, concurrency, TLS, Entra authentication and network path.
- Use persistence or geo-replication only if the cache workload's recovery requirements justify their cost and operational complexity. Rebuildable cache data should normally be repopulated from authoritative sources.

## 9. Failure and resilience behaviour

| Failure | Expected behaviour |
|---|---|
| Redis timeout/unavailable | Circuit-break and bypass cache; query source/index directly |
| Redis failover | Client reconnects with bounded retry and jitter |
| Memory pressure/eviction | Cache misses increase; correctness remains unchanged |
| Stale retrieval entry | Reject entry and refresh from Azure AI Search |
| ACL revocation | Deny access immediately through authorization path; invalidate affected cache entries |
| Model or prompt version change | Namespace/version change prevents incompatible cache reuse |
| Index rebuild | Use index generation/version in keys; retire old namespace after cutover |
| Regional outage | Application uses documented regional recovery path; cache contents may be rebuilt |

Redis replication and availability do not make cached data authoritative or guarantee zero data loss. The system must tolerate cache loss.

## 10. Cost and operational measures

Measure:
- cache hit/miss ratio by cache type;
- cost avoided from model and embedding calls;
- embedding calls and tokens avoided;
- retrieval latency and end-to-end p50/p95/p99;
- stale-hit rejection and invalidation delay;
- cache memory, evictions, server load and bandwidth;
- fallback rate and source-query amplification during cache outage;
- extraction/model retries and cost per submission;
- human correction rate and business throughput.

A high cache hit ratio is not inherently good if freshness, security or relevance degrades. Optimise cost subject to quality, authorization and business correctness.

## 11. Recommended initial implementation

1. Start with Azure Managed Redis for query-embedding cache and short-lived retrieval-reference cache.
2. Keep Azure AI Search as the vector/hybrid search engine.
3. Do not enable semantic answer caching until evaluation proves a repeatable, low-risk query segment and citation/permission revalidation works.
4. Keep transaction-specific content out of cross-customer caches.
5. Build cache bypass and outage tests before production.
6. Benchmark Redis against direct Azure AI Search/model calls using representative traffic before selecting capacity.

## 12. Open decisions

Confirm document count and growth; SharePoint topology and ACL model; languages; file types and scanned-page ratio; change frequency; permission/deletion propagation SLO; query repetition; model and embedding deployment; Azure AI Search sizing; Azure Managed Redis region/SKU; network topology; data classification; retention; availability and recovery objectives; and numeric cost/latency targets.

## Microsoft references

- [Azure Managed Redis architecture](https://learn.microsoft.com/azure/redis/architecture)
- [Azure Managed Redis Well-Architected guidance](https://learn.microsoft.com/azure/well-architected/service-guides/azure-managed-redis)
- [Azure caching guidance](https://learn.microsoft.com/azure/architecture/best-practices/caching)
- [Azure Cache for Redis retirement FAQ](https://learn.microsoft.com/azure/azure-cache-for-redis/retirement-faq)
- [Azure Managed Redis clustering policy](https://learn.microsoft.com/azure/redis/choose-clustering-policy)
