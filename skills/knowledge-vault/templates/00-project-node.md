---
node_type: project
project: {{PROJECT_NAME}}
status: active
source_evidence: [{{PROJECT_ROOT_EVIDENCE}}]
relationships: []
inbound_links: 0
outbound_links: 0
importance_score: 1.00
hub_score: 0.00
dependency_weight: 0.00
last_reconciled: {{DATE}}
---

# {{PROJECT_NAME}} — Project Overview

## Purpose

{{DESCRIPTION}}

## Architecture

```mermaid
graph TD
  Project[[{{PROJECT_NAME}}]] --> Architecture[[Architecture]]
```

## Active Nodes

- [[Architecture]]
- [[Index]]
- [[Timeline]]
- Facts are stored in `Facts/`; validation state is stored in `Validation/`.
- Plans are stored separately in `Plans/` and are not architecture evidence.

## Source Evidence

- `{{PROJECT_ROOT_EVIDENCE}}`
