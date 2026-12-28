# API and event contract blueprint

## 1. Contract principles

- Version APIs and events independently.
- Use OpenAPI and JSON Schema in source control as the contract source.
- Use correlation IDs end to end.
- Use idempotency keys for commands that create or change business state.
- Queue references to large files rather than binaries.
- Treat all AI output as untrusted until schema, authorization and business validation pass.
- Avoid putting credentials, sensitive document text or unnecessary personal data in telemetry.

## 2. Intake submission API

Illustrative endpoint:

`POST /api/v1/intake-submissions`

Headers:
- `Authorization: Bearer <token>`
- `Idempotency-Key: <unique-source-operation-key>`
- `X-Correlation-ID: <uuid>` (optional; server generates if absent)

Request:
```json
{
  "sourceChannel": "Portal",
  "sourceReference": "PORTAL-REF-001",
  "receivedUtc": "2026-12-28T10:00:00Z",
  "sender": {
    "externalReference": "PARTNER-001"
  },
  "documents": [
    {
      "fileName": "rfq-sample.pdf",
      "contentType": "application/pdf",
      "storageReference": "approved-storage-object-reference"
    }
  ],
  "requestedProcessing": "StandardIntake"
}
```

Response:
```json
{
  "intakeId": "INT-000123",
  "correlationId": "00000000-0000-0000-0000-000000000001",
  "status": "Received",
  "accepted": true
}
```

The service validates caller identity, source authorization, media type and storage ownership. A caller-supplied storage reference is never trusted without server-side authorization. Return 202 Accepted for asynchronous processing where appropriate.

## 3. Intake event envelope

Use a common envelope for Service Bus messages:

```json
{
  "eventType": "IntakeDocumentReady",
  "eventVersion": "1.0",
  "eventId": "EVENT-001",
  "occurredUtc": "2026-12-28T10:01:00Z",
  "intakeId": "INT-000123",
  "correlationId": "CORRELATION-001",
  "documentId": "DOC-000123",
  "documentReference": "approved-storage-object-reference",
  "processingContext": {
    "languageHint": "en",
    "sourceChannel": "Portal"
  }
}
```

The event carries metadata and secure references, not the document binary. Consumers validate event version, authorization and object ownership before processing.

## 4. AI interpretation response contract

```json
{
  "schemaVersion": "1.0",
  "intakeId": "INT-000123",
  "documentType": "RFQ",
  "language": "en",
  "fields": [
    {
      "name": "requestedDeliveryDate",
      "value": "2027-03-15",
      "confidence": 0.89,
      "evidence": {
        "documentId": "DOC-000123",
        "page": 2,
        "section": "Delivery requirements"
      }
    }
  ],
  "lineItems": [],
  "missingFields": [],
  "ambiguities": [],
  "requiresHumanReview": true,
  "modelDeployment": "configured-deployment-id",
  "promptVersion": "rfq-interpretation-v1"
}
```

Confidence is a model signal, not proof of correctness. Calibrate thresholds using labelled examples by language and document type. Reject malformed, out-of-range or unsupported values.

## 5. Validation response contract

```json
{
  "schemaVersion": "1.0",
  "intakeId": "INT-000123",
  "validationStatus": "RequiresReview",
  "rules": [
    {
      "ruleId": "CUSTOMER_MATCH",
      "ruleVersion": "2",
      "status": "Passed",
      "severity": "Information"
    },
    {
      "ruleId": "PRODUCT_MATCH",
      "ruleVersion": "3",
      "status": "Failed",
      "severity": "High",
      "affectedLineItems": [2, 5]
    }
  ],
  "approvalRequired": true,
  "recommendedAction": "ReviewProductReferences"
}
```

## 6. Approval and downstream command

A downstream command should contain:
- intake ID and approved business record ID;
- approved payload version/hash;
- approval record ID and approved-by identity;
- idempotency key;
- correlation ID;
- target system and operation type.

The integration API independently checks the approval record, current record state, caller authorization and idempotency key. It does not trust a boolean supplied by an AI agent or client.

## 7. Error model

| Error class | Example | Handling |
|---|---|---|
| Validation | Unsupported file or malformed schema | Reject with stable error code |
| Authentication/authorization | Invalid token or forbidden source | Reject; security audit |
| Transient dependency | Timeout or throttling | Bounded retry with exponential backoff and jitter |
| AI output failure | Invalid JSON or unsupported value | Retry within limit, then human exception |
| Business conflict | Duplicate or ambiguous customer/product | Human review |
| Downstream conflict | ERP rejects business payload | Reconciliation queue; no blind retry |
| Poison message | Repeated non-transient processing failure | Dead-letter and controlled investigation |

## 8. Versioning and compatibility

- Additive optional fields may be compatible when consumers ignore unknown fields.
- Breaking schema changes require a new major event/API version or a coordinated migration.
- Consumers must tolerate duplicate delivery and out-of-order events where applicable.
- Include event ID, aggregate/intake ID, sequence or version where ordering matters.
- Define retention and replay policies for each queue.
- Never replay a consequential command without rechecking approval and idempotency.

## 9. Cache interaction

The API contract layer does not expose Redis directly to Copilot Studio or Foundry. Cache access is encapsulated behind retrieval/orchestration services. Cache hits cannot bypass authorization, business validation or approval. Redis is not the authoritative store for API idempotency or transaction state.
