# Project Handoff

> Paste this into a new AI agent after the system prompt to hand off a single project with full context.

---

## Project: {{PROJECT_NAME}}

**Cluster:** {{CLUSTER_ID}}
**Status:** {{STATUS}}
**Last updated:** {{DATE}}

### One-line summary
{{SUMMARY}}

### Current architecture (hub nodes)
- `Knowledge Vault/{{PROJECT}}/00-overview.md` — overview
- `Knowledge Vault/{{PROJECT}}/02-architecture.md` — architecture
- {{ADDITIONAL_HUBS}}

### Tech stack
{{TECH_STACK}}

### What works right now
- {{DONE_FEATURES}}

### Current task / next steps
1. {{NEXT_TASK}}
2. {{FOLLOW_UP}}

### Open questions / decisions pending
- {{OPEN_QUESTIONS}}

### Reusable patterns already extracted
- `Ai - skills/{{PATTERN}}.md` — {{PATTERN_DESC}}

### Constraints / gotchas
- {{CONSTRAINTS}}

### Where to read first
1. `GLOBAL-PROJECT-MEMORY.md` → find the `{{CLUSTER_ID}}` cluster
2. `Knowledge Vault/{{PROJECT}}/00-overview.md`
3. {{ADDITIONAL_READING}}

---

> After completing work, update the project's nodes and `GLOBAL-PROJECT-MEMORY.md`, then regenerate this handoff so the next agent starts current.
