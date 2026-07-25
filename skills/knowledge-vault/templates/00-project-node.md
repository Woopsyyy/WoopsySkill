---
node_type: project
project: {{PROJECT_NAME}}
vault_path: Projects/{{PROJECT_NAME}}/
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

> **Vault position:** `Knowledge Vault/Projects/{{PROJECT_NAME}}/`
> Connected to: [[Knowledge Vault]] (central node)

## Purpose

{{DESCRIPTION}}

## Architecture

```mermaid
graph TD
  KV[[Knowledge Vault]] --> Project[[{{PROJECT_NAME}}]]
  Project --> Components[[Components/]]
  Project --> Index[[Index.md]]
  Project --> Timeline[[Timeline.md]]
  Components --> Facts[[Facts/]]
  Components --> Evidence[[Evidence/]]
```

## Node Hierarchy

- Project node: `[[{{PROJECT_NAME}}]]`
- Component nodes live in `Components/` and link **to** this project node.
- Fact nodes live in `Facts/` and link **to** their owning Component node only — never directly to the Project node.
- Cross-project Fact links: connected via `cross_project_links` in each Fact's frontmatter.

## Active Nodes

- [[Architecture]]
- [[Index]]
- [[Timeline]]
- Facts are stored in `Facts/` and connected via their owning Component nodes.
- Plans are executed directly in the runtime environment and are not stored in the vault.

## Source Evidence

- `{{PROJECT_ROOT_EVIDENCE}}`
