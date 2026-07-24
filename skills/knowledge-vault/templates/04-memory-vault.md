---
asked: {{DATE}}
project: {{PROJECT_NAME}}
query_terms: [{{QUERY_TERMS}}]
related_nodes: [{{RELATED_NODES}}]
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
