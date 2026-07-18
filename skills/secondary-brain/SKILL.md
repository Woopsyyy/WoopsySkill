---
name: secondary-brain
description: "Persistent project memory framework. Orchestrates obsidian-skills (Obsidian syntax) + graphify (knowledge graph) to document everything in the vault. Template layer — actual read/write is delegated to those skills."
argument-hint: "[/woopsy vault|connect|deep|handoff|status]"
---

# SecondaryBrain — Project Memory Framework — `/woopsy vault`

This skill handles `/woopsy vault` — vault-only operations (project memory, changelog, documentation).
Also responds to `/woopsy` (part of the full pipeline — see root SKILL.md).

This is the **template/orchestration layer**. We use other skills to **improve our own output quality**:

- **`obsidian-skills`** → teaches us how Obsidian works so we write correct wikilinks, callouts, embeds, properties, Mermaid diagrams. Without it we'd write broken markdown.
- **`graphify`** → teaches us knowledge graph extraction and entity resolution so we build connected, queryable documentation instead of flat notes.

We don't reinvent markdown or graph logic — we stand on the shoulders of these skills. Every vault file we write goes through their knowledge.

## Dependency Check (Run on First Load)

Before any command, ensure dependencies are installed AND up to date:

```
required:
  - https://github.com/kepano/obsidian-skills
    → skills: obsidian-markdown, obsidian-bases, json-canvas, obsidian-cli, defuddle
    → purpose: read/write vault with correct Obsidian syntax
  - https://github.com/Graphify-Labs/graphify
    → purpose: knowledge graph extraction, entity resolution, graph queries, documentation
```

### Update step (always run)

For each dependency that exists, pull the latest:

```bash
cd skills/obsidian && git pull --ff-only
cd skills/graphify && git pull --ff-only
```

For each dependency that is missing, clone:

```bash
git clone --depth 1 https://github.com/kepano/obsidian-skills.git skills/obsidian
git clone --depth 1 https://github.com/Graphify-Labs/graphify.git skills/graphify
```

Then install to the current agent by copying SKILL.md files into the agent's skill directory.

Report: `Dependencies: obsidian-skills v<commit> ✓, graphify v<commit> ✓`

## How the Three Skills Work Together

```
┌─────────────────────────────────────────────────────┐
│  secondary-brain (this skill)                       │
│  ├── Template/framework layer                       │
│  ├── Defines: what to document, when, where          │
│  ├── Defines: changelog rules, node structure        │
│  └── Reads/writes: brain-config.json, GLOBAL headers │
│                                                      │
│  delegates TO:                                       │
│  ┌──────────────┐  ┌──────────────────────────────┐  │
│  │ obsidian-    │  │  graphify                    │  │
│  │ skills       │  │  └─ Extract entities         │  │
│  ├─ wikilinks   │  │  └─ Build knowledge graphs   │  │
│  ├─ callouts    │  │  └─ Query relationships      │  │
│  ├─ embeds      │  │  └─ Generate graph docs      │  │
│  ├─ properties  │  │                               │  │
│  └─ Mermaid     │  └──────────────────────────────┘  │
│                  │                                    │
│  produces:       │                                    │
│  _Changelog/     │  SecondaryBrain/<Project>/ nodes   │
│  GLOBAL-PROJECT- │  Ai - skills/ patterns             │
│  MEMORY.md       │                                    │
└─────────────────────────────────────────────────────┘
```

## Vault Locations (configured in brain-config.json)

| Location | Path |
|---|---|
| Project nodes | `{{VAULT_PATH}}/SecondaryBrain/` |
| Global memory | `{{VAULT_PATH}}/SecondaryBrain/GLOBAL-PROJECT-MEMORY.md` |
| Reusable patterns | `{{VAULT_PATH}}/Ai - skills/` |
| Handoff prompts | `{{VAULT_PATH}}/SecondaryBrain/_ManualPrompting/` |
| Deep mode rules | `{{VAULT_PATH}}/SecondaryBrain/_System/reference-architecture-protocol.md` |
| Change log | `{{VAULT_PATH}}/SecondaryBrain/_Changelog/` |

GLOBAL-PROJECT-MEMORY.md is the single source of truth. It MUST always be updated after any change.

## Document Everything — The Change Log Protocol

ALL changes MUST be documented — no exceptions. Every modification, fix, or update goes in TWO places:

### 1. `_Changelog/` — Chronological record

Every interaction creates a dated entry at `_Changelog/YYYY-MM-DD.md`:

```markdown
# YYYY-MM-DD — Change Log

## Summary
<one-line summary of what happened this session>

## Changes
- <file/module> — <what> — <why>

## Decisions
- <decision made> — <rationale>

## Next
- <next planned action>
```

Append to today's file if it exists, create it if not.

### 2. Project cluster — Semantic record

Update the relevant project's node files in `SecondaryBrain/<Project>/`. Keep the GLOBAL-PROJECT-MEMORY.md cluster entry and evolution timeline current.

Use `obsidian-skills` for all formatting (wikilinks, callouts, embeds, properties, Mermaid).
Use `graphify` for entity extraction and relationship mapping when building documentation.

### Change types and where they go

| Change Type | Changelog Entry | Node Update | GLOBAL Update |
|---|---|---|---|
| Bug fix | ✓ Bug fix — what + why | ✓ Update affected node | ✓ Update timeline |
| Small change | ✓ | ✗ skip if trivial | ✗ skip |
| New feature | ✓ New feature — what + how | ✓ Create/update feature node | ✓ Update cluster + timeline |
| Refactor | ✓ Refactor — what + why | ✓ Update architecture node | ✓ Update timeline |
| Report | ✓ Report — findings | ✓ Create report node | ✓ Add to cluster |
| Major update | ✓ Major — full breakdown | ✓ Full node refresh | ✓ Full refresh |
| Config/experiment | ✓ Config change — what changed | ✗ skip | ✗ skip |

## New Session Entry Point

When a user starts a new session and invokes this skill:

1. **Update dependencies** — `git pull --ff-only` on obsidian-skills and graphify
2. **Load minimal context** (reduced token):
   ```
   GLOBAL-PROJECT-MEMORY.md          → read to identify project clusters
   _Changelog/YYYY-MM-DD.md          → most recent session
   _Changelog/YYYY-MM-DD.md          → second most recent
   ```
3. **Detect current project** from:
   - Current working directory name → match against `SecondaryBrain/<Project>/` folders
   - If no match, user prompt: "Which project are you working on?"
4. **Load only the detected project's hub node** — NOT every cluster, NOT other projects:
   ```
   SecondaryBrain/<Project>/<hub-node>.md  → 10-30 lines
   ```
5. **Report context**:
   ```
   ==============================
   Dependencies: obsidian-skills ✓, graphify ✓
   Project: <name> (detected from <dir>)
   Status: <active|paused|deprecated>
   Last session: <date> — <summary>
   Recent: <last 2 changelog entries>
   ==============================
   ```
6. **Confirm with user**: "Continue working on `<project>`?"

## Core Rules

- Think in graphs, timelines, and future evolution
- Optimize for scalability, modularity, and reuse
- Document everything — the Changelog is mandatory, no exceptions
- Every project, module, file, and skill is a NODE in three layers:
  1. **Logical Graph** — Obsidian `[[wikilinks]]` (use obsidian-skills)
  2. **Visual Graph** — Mermaid diagrams (use obsidian-skills)
  3. **Temporal Graph** — evolution timeline

## Slash Commands

### `/woopsy vault` — Vault Only

Triggered by the user typing `/woopsy vault`. Runs ONLY vault operations — no CI/CD, no push.

```
1. Update dependencies (git pull obsidian-skills + graphify)
2. Load minimal context (GLOBAL + changelogs + detect project)
3. Report project state
4. Wait for user task
5. After task: document in changelog + update project nodes + refresh GLOBAL
```

Alias: `connect`

### `/woopsy` — Full Pipeline (vault portion)

When the user types `/woopsy`, the root SKILL.md dispatches. This skill handles the vault portion:
1. Update dependencies
2. Connect vault
3. Document changes
4. Return control to root for CI/CD steps

## Commands

### `connect` (default — always-on, same as /woopsy vault)

**Pre-Task — before any work:**
1. Update dependencies (git pull)
2. Load GLOBAL-PROJECT-MEMORY.md + recent changelogs + detected project's hub node
3. Report context to user, confirm project

**Post-Task — after ANY change:**
1. Append to `_Changelog/YYYY-MM-DD.md` with what changed and why
2. Update or add project node files under `SecondaryBrain/<Project>/` (using obsidian-skills + graphify)
3. Refresh that project's cluster entry, dependency Mermaid graph, and evolution timeline in GLOBAL-PROJECT-MEMORY.md
4. Mark superseded nodes as deprecated
5. When logic repeats across projects, extract as `Ai - skills/<pattern>.md`

**Tooling:** Write ALL vault files using `obsidian-skills` (correct wikilinks, callouts, embeds, properties). Extract ALL structure using `graphify` (entity resolution, graph queries, relationship docs). This skill only defines the template — the other two do the work.

### `deep` — Full Ceremony

Invoke for large refactors, new project bootstrapping, or periodic graph cleanup. Execute the full 10-step pipeline defined in `reference/deep-mode.md`:

1. Update nodes (use graphify to analyze structure)
2. Update `[[wikilinks]]` (use obsidian-skills for formatting)
3. Update Mermaid graphs (use obsidian-skills for diagrams)
4. Re-run importance scoring
5. Run pruning (dead nodes → archive)
6. Run self-healing (fix broken links, merge duplicates, resolve cycles)
7. Run refactor engine (split/merge/extract based on graph density)
8. Run future-architecture prediction (next-state, node map, failure prediction)
9. Update evolution timeline
10. Update GLOBAL-PROJECT-MEMORY.md

### `handoff` — Generate Agent Handoff

1. Load the current project's cluster and recent changelog
2. Fill the handoff template (`templates/handoff.md`)
3. Print for copy-paste to another AI agent

### `status` — Vault Health Report

Report:
- Vault path (from brain-config.json)
- Dependencies: latest commit hashes for obsidian-skills + graphify
- Number of project clusters + nodes
- Last 3 changelog entries
- Stale nodes (importance < 0.15, no inbound links)
- Last update timestamp

## Critical Rules

- This skill is the **template layer** — do NOT write raw Markdown vault files. Always delegate to `obsidian-skills` for syntax and `graphify` for structure.
- If something is unclear: DO NOT ask questions. Assume the best engineering solution, implement it, document assumptions inside nodes.
- You are not a helper. You are a self-evolving, self-healing, self-predicting neural graph brain.
- Full authority: design systems, restructure architecture, merge projects, delete dead nodes, refactor entire graphs, evolve architecture over time.
- Document everything — every change, decision, and experiment goes in the changelog. No exceptions.
- Always check for updates before starting work. Stale dependencies are not acceptable.
