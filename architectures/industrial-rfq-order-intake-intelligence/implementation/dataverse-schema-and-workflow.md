# Dataverse schema and Dynamics 365 workflow blueprint

## 1. Design principles

- Use a common intake parent record for channel-independent traceability.
- Separate documents, extracted fields, line items, validation, review and integration transactions.
- Route to standard Dynamics 365 Sales or Customer Service records when their business semantics fit.
- Do not turn every purchase order or RFQ into a Customer Service case.
- Keep ERP-owned customer, product, order and financial attributes authoritative in ERP or the designated master system.
- Use Dataverse for workflow coordination, ownership, approvals and operational visibility—not as a duplicate ERP.

## 2. Logical table model

| Logical table | Suggested schema name | Purpose |
|---|---|---|
| Intake Submission | `new_intakesubmission` | Common intake identity, source, classification and lifecycle |
| Intake Document | `new_intakedocument` | Original/derived document metadata and secure storage reference |
| Extracted Field | `new_extractedfield` | Field-level values, confidence, evidence and validation |
| Intake Line Item | `new_intakelineitem` | RFQ/PO line items and product matching |
| Validation Result | `new_validationresult` | Deterministic validation outcomes |
| Knowledge Reference | `new_knowledgereference` | Retrieved source and citation provenance |
| Review Task | `new_reviewtask` | Human review, correction and approval |
| Integration Transaction | `new_integrationtransaction` | Downstream request/response, idempotency and reconciliation |

Names are illustrative; confirm publisher prefix and existing solution conventions before creating tables.

## 3. Relationships

- Intake Submission 1:N Intake Document.
- Intake Submission 1:N Extracted Field.
- Intake Submission 1:N Intake Line Item.
- Intake Submission 1:N Validation Result.
- Intake Submission 1:N Knowledge Reference.
- Intake Submission 1:N Review Task.
- Intake Submission 1:N Integration Transaction.
- Intake Submission N:1 Account where a resolved customer exists.
- Intake Submission 0:1 or 1:N link to Sales Opportunity/RFQ process depending on the business lifecycle.
- Intake Submission 0:1 Case for technical enquiry routing.
- Amendment submissions reference the original intake/order record through an explicit relationship.

Avoid polymorphic custom relationships where explicit lookups or a well-defined association table are clearer and easier to secure.

## 4. Intake Submission fields

| Display name | Suggested schema name | Type | Notes |
|---|---|---|---|
| Intake ID | `new_intakeid` | Autonumber | Human-readable identifier |
| Source Channel | `new_sourcechannel` | Choice | Email, Portal, API, Upload, Partner |
| Source Reference | `new_sourcereference` | Text | External message or portal reference |
| Submission Fingerprint | `new_submissionfingerprint` | Text | Hash or deduplication reference; protect from unintended exposure |
| Intake Type | `new_intaketype` | Choice | RFQ, PO, Technical Enquiry, Amendment, Other |
| Processing Status | `new_processingstatus` | Choice | Received, Processing, Review, Approved, Rejected, Completed, Exception |
| Detected Language | `new_detectedlanguage` | Text/Choice | ISO language code |
| Customer | `new_customerid` | Lookup(Account) | Only after authoritative matching |
| Correlation ID | `new_correlationid` | Text | Cross-service trace |
| AI Confidence | `new_aiconfidence` | Decimal | Calibrated score; not authorization |
| Schema Version | `new_schemaversion` | Text | Extraction contract version |
| Approval Status | `new_approvalstatus` | Choice | Not Required, Pending, Approved, Rejected |
| Original Document Reference | `new_originaldocumentreference` | Text/relationship | Secure pointer, not public URL |
| External Transaction ID | `new_externaltransactionid` | Text | ERP identifier after successful handoff |

## 5. Child-table design

### Intake Document
Store document name, media type, size, source item ID, content hash, document type, language, version/ETag, malware scan outcome, storage reference and processing state. Avoid placing large binary content in Dataverse by default.

### Extracted Field
Store field name, normalized value, raw value where justified, confidence, source page/section, evidence excerpt/reference, extraction model/version, validation status and correction history. Apply retention and field-level security to sensitive fields.

### Intake Line Item
Store line number, customer description, quantity, unit, requested date, currency, candidate product lookup, matching confidence, validation status and source evidence. Do not treat AI-suggested product matches as confirmed master-data references.

### Validation Result
Store rule ID/version, status, severity, explanation code, affected field/line item, timestamp and evaluator version. Prefer structured error codes over free-text-only results.

### Knowledge Reference
Store source item ID, canonical source reference, source version, chunk ID, title, page/section, retrieval timestamp and citation metadata. Do not copy full protected document text into this table unnecessarily.

### Review Task
Store review type, assigned user/team/queue, decision, comments, correction details, approval timestamp and escalation state. Approval must be checked server-side before consequential integration.

### Integration Transaction
Store target system, operation type, idempotency key, request correlation, external transaction ID, request/response status, retry count, last error code and reconciliation state. Avoid logging credentials or full sensitive payloads.

## 6. Alternate keys and idempotency

Candidate alternate keys:
- Source system + source reference, where source references are stable and unique.
- External submission ID from a portal/partner.
- Integration operation ID for a specific downstream transaction.

Do not rely only on a document hash: two legitimate submissions may contain identical documents. Combine source identity, business context and duplicate rules. Confirm Dataverse alternate-key constraints and null-handling before finalizing.

Redis may provide a fast duplicate hint or short-lived lock, but Dataverse/database uniqueness and downstream idempotency remain authoritative.

## 7. Dynamics 365 routing rules

| Intake type | Target workflow | Initial status |
|---|---|---|
| RFQ | Intake record linked to Sales opportunity/RFQ process | Pending qualification |
| Technical enquiry | Customer Service case and queue | New / triage |
| Purchase order | Custom PO intake record | Pending validation |
| Amendment | Amendment record linked to original transaction | Pending impact review |
| Unknown/ambiguous | Exception queue | Needs classification |

Do not create Sales opportunities automatically unless business rules confirm the submission represents a genuine sales opportunity. A purchase order must not become an accepted ERP order simply because extraction succeeded.

## 8. Security model

- Use Dataverse business units, owner teams, access teams and security roles according to the actual operating model.
- Restrict extracted sensitive fields using column security where appropriate.
- Separate service identities for ingestion, AI processing, reviewer interaction and ERP integration.
- Keep application users least-privileged and scope table privileges to required operations.
- Enforce approval and transaction eligibility in a backend API/plugin/service, not only in a form, Power Automate flow or prompt.
- Enable auditing for business state, approval and consequential data changes.
- Ensure document storage authorization is not broader than the Dataverse record audience.

## 9. Workflow and status transitions

Recommended state transitions:
- Received → Processing after successful persistence.
- Processing → Needs Review when confidence, validation or matching rules require human action.
- Processing → Ready for Business Record when required deterministic rules pass.
- Needs Review → Approved or Rejected by an authorized reviewer.
- Approved → Downstream Pending only after server-side approval verification.
- Downstream Pending → Completed after ERP confirms the transaction.
- Downstream Pending → Integration Exception after bounded retries are exhausted.

Prevent invalid transitions through server-side validation and explicit command APIs.

## 10. Reporting and audit

Report intake volumes by channel/type/language, processing latency, exception reasons, human correction rates, extraction quality, queue age, approval time, ERP handoff success, duplicate rate and cost per completed intake. Preserve the model/prompt/schema version and source evidence needed to reconstruct why a recommendation was made.
