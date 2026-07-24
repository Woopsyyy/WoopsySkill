---
asked: {{DATE}}
project: {{PROJECT_NAME}}
query_terms: [{{QUERY_TERMS}}]
related_nodes: [{{RELATED_NODES}}]
fact_ids: [{{FACT_IDS}}]
source_hashes: [{{SOURCE_HASHES}}]
validation_state: {{VALIDATION_STATE}}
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
