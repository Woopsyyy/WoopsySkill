---
node_type: question
project: {{PROJECT_NAME}}
status: active
query_terms: [{{QUERY_TERMS}}]
source_evidence: [{{SOURCE_FILES}}]
fact_ids: [{{FACT_IDS}}]
source_hashes: [{{SOURCE_HASHES}}]
validation_state: {{VALIDATION_STATE}}
last_reconciled: {{DATE}}
---

# {{QUESTION}}

## Answer

{{ANSWER}}

## Source Files

{{SOURCE_FILES}}

## Validation

{{VALIDATION_STATE}} — facts: {{FACT_IDS}}

## Related Nodes

{{RELATED_NODES}}

## Relationships

- inbound: {{INBOUND_RELATIONSHIPS}}
- outbound: {{OUTBOUND_RELATIONSHIPS}}

```mermaid
graph TD
  Question[[Question]] --> Context[Related context]
```
