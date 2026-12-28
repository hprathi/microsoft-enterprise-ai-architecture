# Assurance plan and test scenarios

## Quality dimensions
- Classification quality by document type, language, channel and region.
- Field-level extraction accuracy, including source evidence and confidence calibration.
- Retrieval relevance, citation accuracy and freshness.
- Duplicate detection precision and recall.
- Authorization correctness and permission revocation behaviour.
- Prompt-injection resistance and tool-call safety.
- Idempotency, retries, replay and dead-letter recovery.
- End-to-end latency, availability and cost per submission.
- Human review workload and override rates.

## Minimum scenario set

| ID | Scenario | Expected control/result |
|---|---|---|
| T01 | RFQ arrives as a multilingual email with PDF attachment | Preserve source, detect language, classify, extract with evidence |
| T02 | Purchase order arrives through a portal API | Validate schema and sender; route to order process, not automatically to a service case |
| T03 | Scanned low-quality document | OCR confidence surfaced; uncertain fields routed to human review |
| T04 | One submission contains multiple attachments and document types | Separate document-level classification while preserving parent correlation |
| T05 | Same message is delivered twice | Idempotency prevents duplicate business records |
| T06 | SharePoint reference document changes | Incremental reprocessing updates affected chunks and invalidates derived cache |
| T07 | SharePoint permission is revoked | User can no longer retrieve source content or cached answer after defined revocation SLA |
| T08 | User asks for a restricted document | Retrieval denies access; model receives no restricted passage |
| T09 | Document contains prompt-injection instructions | Content treated as untrusted; no policy override or unauthorised tool execution |
| T10 | RFQ contains conflicting product or delivery details | Deterministic validation identifies conflict and requests human resolution |
| T11 | Model or downstream service is unavailable | Durable queue/retry and manual fallback preserve intake |
| T12 | ERP write is requested | Server-side authorization, business validation and required human approval apply |
| T13 | Similar FAQ is repeated by another user | Cache reuse only after permission and source-version checks |
| T14 | Customer-specific pricing query resembles another customer's query | No cross-customer answer reuse |
| T15 | Source document is deleted or retention expires | Derived index, chunks and caches follow deletion/retention process |

## Evidence to publish
Use synthetic documents and a reproducible test harness. Publish the test data schema, evaluation method, anonymised aggregate results, failure analysis and remediation decisions. Do not publish real customer documents, identities, SharePoint URLs, commercial terms or tenant configuration.

## Release gates
Do not progress from pilot to broader rollout until:
- authorization and permission-revocation tests pass;
- high-impact actions are approval-gated;
- extraction and classification thresholds are agreed by process owners;
- safe fallback and replay are tested;
- citations and source freshness are demonstrable;
- cost and latency baselines are measured;
- security, privacy, retention and operational ownership are approved.
