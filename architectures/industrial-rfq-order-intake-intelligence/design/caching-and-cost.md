# Caching, embedding lifecycle and cost optimisation

## 1. Design objective
Reduce repeated parsing, embedding and model inference while preserving freshness, source provenance and document-level authorization. Caching is an optimisation only; it must never become an authorization mechanism.

## 2. Embedding lifecycle
Use a deterministic document processing identity composed of:
- source system and immutable item identifier;
- source version/ETag or content fingerprint;
- normalized content hash;
- parser/OCR version;
- chunking strategy/version;
- embedding model/deployment identifier and version;
- embedding dimensions and preprocessing configuration.

Persist embeddings for unchanged chunks. Recompute only changed chunks when the chunking and embedding contracts permit safe reuse. Rebuild when the embedding model, dimensions, normalization, parser or chunking strategy changes. Keep index aliases or versioned indexes to support controlled migration and rollback.

## 3. Cache layers

| Layer | Candidate value | Key dimensions | Invalidation |
|---|---|---|---|
| Parsed document cache | OCR/layout and normalized text | content hash + parser version | source content/parser change |
| Embedding cache | chunk vectors | chunk hash + embedding model/version + dimensions | chunk/model change |
| Query embedding cache | query vector | normalized query + model/version + tenant | TTL/model change; avoid storing sensitive raw query where unnecessary |
| Retrieval cache | ranked chunk references | query hash/vector identity + index version + filters + tenant + effective ACL scope | index, ACL, metadata or source change |
| Semantic answer cache | approved reusable answer | normalized intent + tenant + ACL scope + filters + source version + prompt/model version | source/ACL/prompt/model change; TTL |

A cache key must represent every input that can materially change the answer. If the effective permission scope cannot be safely represented and revalidated, do not share cached retrieval results or answers across users.

## 4. Cache safety rules
1. Authorize the user before retrieving cached content.
2. Revalidate source permissions and citations before returning cached passages or answers.
3. Invalidate or quarantine cache entries after document deletion, permission revocation, retention action or source version change.
4. Use short, explicit TTLs for mutable knowledge and avoid caching highly volatile data.
5. Never share customer-specific RFQ, purchase-order, contract or pricing analysis across customers.
6. Do not cache tool execution results that represent a write, approval, order status transition or other consequential action.
7. Store only the minimum content needed; encrypt cache storage and restrict operational access.
8. Log cache decisions without unnecessarily logging sensitive query or document text.

## 5. Retrieval design
Use hybrid keyword and vector retrieval when both exact identifiers (part numbers, model codes, standards) and semantic questions matter. Apply metadata and security filters before content is passed to the model. Consider semantic ranking only where offline evaluation demonstrates sufficient relevance improvement for its added cost and latency.

The retrieval API should return chunk text, source URI/ID, version, title, page/section metadata, classification and citation information. It should not return content the caller is not authorised to access.

## 6. Cost model
Measure cost per successfully processed submission, not only model token price.

Include:
- channel and integration transactions;
- document extraction/OCR pages and processing;
- embedding tokens and re-embedding rate;
- Azure AI Search capacity and query volume;
- model input/output tokens and retry rate;
- cache infrastructure and network;
- storage, logging and monitoring;
- human review effort and exception rework.

Track these operational indicators:
- percentage of unchanged documents skipped;
- embedding calls and tokens avoided;
- cache hit rate by layer;
- stale cache hit and invalidation delay;
- retrieval precision/recall and citation correctness;
- average model tokens per submission;
- extraction and classification correction rates;
- total cost per submission and per accepted order/RFQ.

A high cache hit rate is not inherently good if it reduces freshness or relevance. Optimise cost subject to security, quality and business outcome constraints.

## 7. Recommended initial policy
- Persist embeddings for reusable approved reference knowledge.
- Use incremental ingestion based on source version and content hash.
- Start with query embedding and retrieval caching only after permission filtering is validated.
- Introduce semantic response caching only for stable, low-risk FAQs and technical reference queries.
- Keep transaction-specific content out of cross-customer semantic caches.
- Establish a baseline with caching disabled, then measure savings and quality/security regressions.

## 8. Open decisions
Document count and growth; SharePoint site/library topology; supported ACL model; languages; file types and scanned-page ratio; change frequency; deletion/permission propagation SLA; query repetition profile; model and embedding deployment; Azure AI Search sizing; cache technology and region; retention and data residency; numeric cost and latency objectives.
