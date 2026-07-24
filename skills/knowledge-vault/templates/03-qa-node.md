---
node_type: question
project: {{PROJECT_NAME}}
status: active
query_terms: [{{QUERY_TERMS}}]
source_evidence: [{{SOURCE_FILES}}]
last_reconciled: {{DATE}}
---

# {{QUESTION}}

## Answer

{{ANSWER}}

## Source Files

{{SOURCE_FILES}}

## Related Nodes

{{RELATED_NODES}}

## Relationships

- inbound: {{INBOUND_RELATIONSHIPS}}
- outbound: {{OUTBOUND_RELATIONSHIPS}}

```mermaid
graph TD
  Question[[Question]] --> Context[Related context]
```
