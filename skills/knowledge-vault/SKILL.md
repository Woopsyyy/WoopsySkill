---
name: knowledge-vault
description: "BrainDead's native portable knowledge vault: indexed project memory, self-healing architecture graph, Graphify secondary mapping engine, and MemoryVault Q&A."
---

# Knowledge Vault — Native BrainDead Protocol

This is a self-contained protocol. Graphify Python scripts are bundled at `Knowledge Vault/Graphify/` and called locally — never installed globally. Write notes using `reference/obsidian-markdown.md` and maintain the graph with the rules below.

## Dynamic Vault Resolution

Resolve paths at runtime. Never write a user name, drive letter, or fixed absolute vault path into notes, templates, or instructions.

1. Read `brain-config.json`; use `vaultPath` only when it exists and contains `Knowledge Vault/`.
2. Otherwise, ask the user: "Where do you want to save your vault?"
3. Validate that the specified directory exists on the host filesystem, handling platform-specific path structures for Linux, Windows, or WSL (e.g., converting backslashes, checking drive letters, or using WSL-to-Windows mount points like `/mnt/c/`). If the directory does not exist, notify the user and ask them to provide a valid path.
4. Scan the validated directory to see if an existing `Knowledge Vault/` directory already exists.
5. If an existing `Knowledge Vault/` is found, load it and immediately run **Vault Self-Healing** (see section below) before any other work. If not, create a new `Knowledge Vault/` inside the user-specified directory with the canonical layout.
6. Store the resolved path in the local `brain-config.json` configuration so the user is not prompted repeatedly in the same environment.

Ensure this layout:

```text
Knowledge Vault/
  Graphify/                     ← [ENGINE] Graphify Python package scripts (bundled)
    __init__.py
    analyze.py
    build.py
    cache.py
    cluster.py
    detect.py
    export.py
    extract.py
    hooks.py
    ingest.py
    manifest.py
    report.py
    security.py
    validate.py
    watch.py
    wiki.py
  .graphify-tmp/                ← [HIDDEN] temp + cache dir; never indexed or synced
    <project>/
      cache/                    ← SHA256 cache; survives across runs
  GLOBAL-PROJECT-MEMORY.md
  _Indexes/
    global-index.md
    components-index.md
    projects-index.md
  _Archive/
    deletions.md
  _Changelog/
  Projects/
    <project>/
      00-Project Overview.md
      Architecture.md
      Index.md
      Graph/                    ← [NEW] Graphify migration outputs
        GRAPH_REPORT.md         ← god nodes, surprising connections, community clusters
      Components/
        <ComponentName>.md      ← node linked to Project node; Graphify obsidian/ notes merge here
      Facts/
        <FACT-ID>.md            ← node linked to its Component node (not directly to Project)
      Plans/                    ← active & ongoing implementation plans
      Evidence/
      Questions/
      Timeline.md
      Validation/
        file-inventory.json
        dependency-graph.json   ← enriched: native BrainDead + Graphify-sourced edges
        invalidation-index.json
```

Node hierarchy: `Project → Component → Fact`. Fact nodes connect to their owning Component node; Component nodes connect to their Project node. Never link a Fact node directly to a Project node.

For multi-project vaults, a central `Knowledge Vault` node connects to every Project node. Project nodes may connect to each other when sharing dependencies, integrations, or shared components. Fact nodes across projects may link to each other when they provide supporting evidence (e.g., `ProjectA/Facts/FACT-01` ↔ `ProjectB/Facts/FACT-02`).

`<project>` is the current repository directory name, located inside `Projects/<project>/`. `MemoryVault/` always belongs in the current project root, never in a hardcoded location. `Facts/` (inside the project directory) stores current evidence-backed knowledge only. `Plans/` stores active implementation plans.

## Vault Self-Healing & Migration

Run this protocol automatically every time an **existing** `Knowledge Vault/` is loaded. It is silent unless it finds problems; only report what was changed or needs user attention.

### 1 — Scaffold Missing Folders

Compare the loaded vault against the canonical layout. For every folder or file that is absent, create it silently:

- `Graphify/` — if absent or any core script is missing (`detect.py`, `extract.py`, `analyze.py`, `build.py`, `cache.py`, `cluster.py`, `report.py`, `ingest.py`, `validate.py`, `__init__.py`): download the `graphify/` Python package from `https://github.com/Graphify-Labs/graphify` into `Knowledge Vault/Graphify/`. Log the download in `_Changelog/`.
- `.graphify-tmp/` — create if absent. **Never delete this directory during healing** — it contains the Graphify extraction cache. Never index its contents as vault nodes.
- `_Indexes/global-index.md`, `_Indexes/components-index.md`, `_Indexes/projects-index.md`
- `_Archive/deletions.md`
- `_Changelog/`
- `GLOBAL-PROJECT-MEMORY.md` (create with empty frontmatter if missing)
- `Projects/` (root projects folder)
- For every project already detected in the vault: `Projects/<project>/Components/`, `Projects/<project>/Facts/`, `Projects/<project>/Plans/`, `Projects/<project>/Evidence/`, `Projects/<project>/Questions/`, `Projects/<project>/Validation/`, `Projects/<project>/Graph/`

### 2 — Migrate Old SecondaryBrain Layout

If a `SecondaryBrain/` directory is present at the vault root, perform a non-destructive migration:

1. Move `SecondaryBrain/GLOBAL-PROJECT-MEMORY.md` → `Knowledge Vault/GLOBAL-PROJECT-MEMORY.md` (skip if already exists at destination).
2. Move `SecondaryBrain/_Indexes/` → `Knowledge Vault/_Indexes/` (merge contents; do not overwrite newer files).
3. Move `SecondaryBrain/_Archive/` → `Knowledge Vault/_Archive/` (merge).
4. Move `SecondaryBrain/_Changelog/` → `Knowledge Vault/_Changelog/` (merge).
5. For every `SecondaryBrain/<project>/` subdirectory: move it to `Knowledge Vault/Projects/<project>/`. Preserve all internal files.
6. After all moves complete successfully, permanently delete the `SecondaryBrain/` directory. Log the migration in `_Changelog/` with the date and list of moved paths.
7. Report the migration summary to chat.

### 3 — Fix Broken Wikilinks

After scaffolding and migration, scan every `.md` file in the vault for wikilinks and inline paths that reference old locations:

- `SecondaryBrain/<project>/` → rewrite to `Projects/<project>/`
- `SecondaryBrain/_Indexes/` → rewrite to `_Indexes/`
- `SecondaryBrain/_Archive/` → rewrite to `_Archive/`
- Any `[[link]]` whose target note no longer exists at the expected path: search the vault for a note with the same filename and update the link to the found path. If no match exists, mark the link with `<!-- broken-link -->` and add it to the healing report.
- Log every rewritten link in `_Changelog/` with the file path, old link, and new link.

### 4 — Reconnect Orphaned Graph Nodes

Scan all Component and Fact notes for missing parent connections:

- **Orphaned Fact**: a Fact note whose `component` frontmatter field is empty, missing, or points to a non-existent Component note. Attempt to infer the correct Component from the Fact's directory path (`Projects/<project>/Facts/<FACT-ID>.md` → search `Projects/<project>/Components/` for the best match by name or evidence overlap). If found, write the `[[ComponentName]]` link and update `component` in frontmatter. If not found, flag it in the healing report.
- **Orphaned Component**: a Component note whose `project` frontmatter field is empty, missing, or points to a non-existent Project node. Infer the project from the directory path. Update frontmatter and add the `[[ProjectName]]` wikilink in the Related Nodes section.
- **Fact directly linked to Project**: remove the direct Project wikilink from the Fact note's body and replace it with the correct Component link per the `Project → Component → Fact` hierarchy.
- Update `dependency-graph.json` and `invalidation-index.json` with all repaired edges.

### 5 — Rebuild Stale Index Entries

- For every node file found in the vault, confirm it has an entry in the appropriate index (`_Indexes/projects-index.md`, `_Indexes/components-index.md`, or `_Indexes/global-index.md`). Add missing entries.
- Remove index entries that point to files that no longer exist; record removals in `_Archive/deletions.md`.
- Recalculate `inbound_links` and `outbound_links` counts in frontmatter for all affected nodes.

### 6 — 7-Day Archive TTL Cleanup

- Scan `_Archive/` and `Projects/<project>/_Archive/` for `.md` implementation plans.
- Inspect frontmatter for `expiration_date` or calculate file age from `archived_at` / file modification timestamp.
- If `expiration_date` (or timestamp + 7 days / 604,800 seconds) is less than current ISO timestamp, automatically delete the expired markdown file.
- Log every deleted file in `_Archive/deletions.md` with timestamp and reason: `Expired archived implementation plan (>7 days)`.


### 6 — Healing Report

After all steps, if any changes were made, output a concise healing report to chat covering:

| Category | Count | Detail |
|---|---|---|
| Folders created | N | List of created paths |
| Migration moves | N | Old path → new path |
| Wikilinks rewritten | N | File: old → new |
| Broken links flagged | N | File and broken target |
| Orphaned nodes fixed | N | Node and repair action |
| Index entries rebuilt | N | Added / removed |

If nothing required healing, log only: `Vault health check passed — no issues found.`

## Start a Session — `/BrainDead`

1. Resolve the vault and project directory (following the Dynamic Vault Resolution steps); the self-healing protocol runs automatically as part of vault resolution for any existing vault.
2. Ensure `Projects/<project>/` exists and that `Components/`, `Facts/`, `Evidence/`, `Questions/`, and `Validation/` directories are created inside it.
3. Run `scripts/reconcile_inventory.py --root <project-root> --inventory Projects/<project>/Validation/file-inventory.json --write`. Do not include `.env`, credentials, private keys, dependency/vendor directories, generated output, or binary files unless the user explicitly authorizes them.
4. Read `_Indexes/global-index.md`, `_Indexes/projects-index.md`, the current project's `Projects/<project>/Index.md`, `Projects/<project>/00-Project Overview.md`, and the inventory summary.
5. Parse new and hash-changed eligible files. Do not reparse an unchanged file merely because its timestamp changed. On the first reconciliation, parse all eligible files.
6. Load `dependency-graph.json` and `invalidation-index.json`. Revalidate facts sourced by changed or removed files, then traverse only their dependent components, facts, questions, and cached answers.
7. Reconcile architecture nodes, facts, graph edges, and indexes from the revalidated evidence. Record excluded files and the reason in the inventory; never silently treat them as validated.
8. Reconcile project documentation against verified current architecture evidence and automatically edit stale documentation to match it.
9. Analyze the revalidated scope for duplicate implementations, unused code/dependencies/features, likely bugs, broken configuration/references, security/reliability risks, missing tests, operational readiness, and architecture debt.
10. Run the hygiene and security review below, without deleting files or reading `.env` files unless the user explicitly approves the relevant action.
11. Return the report with fingerprint counts, invalidated facts, revalidated scope, severity, evidence paths, impact, documentation corrections, security/DevOps/quality findings, cleanup candidates, and phased recommendations. If the user wants to execute an implementation plan, analyze the size of the changes:
    - If the plan contains heavy changes, ask permission to execute it using parallel agent subagents.
    - If parallel subagents are approved, distribute tasks piece-by-piece across subagents. Once all tasks are complete, merge changes and run a final validation report confirming all phases are done and bugs/duplication are resolved.
    - If the user declines parallel subagents (choosing a single agent), execute the plan phase-by-phase. After each phase, present a status report and ask the user whether to proceed to the next phase manually or automatically finish all remaining phases and output the final validation report.


Read `reference/retrieval-validation.md` before creating or reconciling `Validation/` records, facts, or dependency edges.
Read `reference/graphify-integration.md` before executing any Graphify pre-scan, merge, or query-traversal step.

## Graphify Merge Protocol

This protocol runs during the `/BrainDead` pre-scan after Graphify finishes extraction. Execute via `scripts/merge_graphify.py`.

### Input
- `GRAPHIFY_TMP/<project>/graph.json` — Graphify's extracted knowledge graph
- `Projects/<project>/Validation/dependency-graph.json` — BrainDead's existing graph

### Node Merge Rules
1. For each Graphify node: check if a node with the same ID or name already exists in `dependency-graph.json`.
2. If it exists — **BrainDead node wins**: skip import, do not overwrite `status`, `confidence`, `last_reconciled`, or `source_evidence` fields.
3. If it does not exist — import the node with these mapped fields:
   - `node_type: component` (default until a native BrainDead scan verifies it)
   - `status: active`
   - `source_evidence:` from Graphify's `source_file`
   - `graphify_source: true`
   - `last_reconciled:` current ISO timestamp

### Edge Merge Rules
1. Import all Graphify edges not already present.
2. Tag every imported edge: `"graphify_source": true`.
3. Map Graphify confidence to BrainDead status:
   | Graphify | BrainDead fact status |
   |---|---|
   | `EXTRACTED` | `verified` |
   | `INFERRED` | `inferred` |
   | `AMBIGUOUS` | `assumed` |
4. Preserve Graphify `confidence_score` as `weight` on the edge.

### Obsidian Note Merge
- For each note in Graphify's `obsidian/` output:
  - If `Projects/<project>/Components/<name>.md` already exists — skip.
  - If it does not exist — copy the note into `Components/` and add a `graphify_source: true` frontmatter field.

### Hash Registration
- Register every merged Graphify node's `source_file` in `invalidation-index.json` with the current file hash.
- On future `/BrainDead` runs, if a source file hash changes: mark all Graphify-sourced edges that reference it as `needs_revalidation`.

### Output
- Updated `dependency-graph.json`
- Updated `invalidation-index.json`
- Print: `Graphify merge: +N nodes, +M edges imported. K nodes skipped (BrainDead-native). P edges marked needs_revalidation.`

---

## Native Graph Model
Every project, component, module, service, infrastructure item, question, and shared technology is a node. A relationship must be represented in all three forms:

1. Logical graph: `[[Note Name]]` in the related notes.
2. Visual graph: a focused Mermaid edge in the appropriate overview/architecture note.
3. Search graph: an entry in the project and global indexes with relationship type and source evidence.

### Component Discovery and Cross-Project Links

- Detect components from concrete evidence, not names alone. A Docker node, for example, requires Dockerfile, Compose, container configuration, or explicit documented use.
- Create/reuse a global component node such as `Component - Docker` when more than one active project has evidence for it.
- Link each project's local component node to that shared node and list the project in `_Indexes/components-index.md`.
- Record relationship type (`uses`, `depends-on`, `implements`, `shares-component`, `documents`, `answers`) and evidence paths.
- Do not create a cross-project link merely because two terms happen to be similar.
- Connect Fact nodes to their owning Component node only. Connect Component nodes to their Project node. Never link a Fact node directly to a Project node.
- For multi-project vaults, create cross-Fact links when Fact nodes from different projects provide supporting evidence for each other (e.g. `ProjectA/Facts/FACT-01` linked to `ProjectB/Facts/FACT-02` with relationship `supports`).

### Reconciliation and Self-Healing

On every `/BrainDead` scan:

1. Compare current evidence with stored evidence for each generated node.
2. Create nodes for newly evidenced components and update changed descriptions, sources, links, Mermaid edges, and scores.
3. For missing evidence, remove the component's outgoing/incoming active relationships, Mermaid edges, and project/global index records.
4. Delete a generated node when it has no current source evidence and no valid active references. Record its title, project, date, and deletion reason in `_Archive/deletions.md`; do not leave an active dead node.
5. Repair dangling wikilinks, duplicate generated nodes, stale index entries, and invalid Mermaid edges. Merge only generated duplicates; retain human-authored notes unless the user explicitly asks to delete them.
6. Recalculate inbound/outbound counts and scores for all affected nodes.

### Facts, Confidence, and Invalidation

- Store current architectural knowledge in `Projects/<project>/Facts/` using `templates/05-fact-node.md`. Every fact needs a stable `FACT-` ID, type, status, confidence, last verification date, source files, source hashes, dependencies, and invalidating files.
- Each Fact node links to its owning Component node via `[[ComponentName]]`; the Component node links to its Project node. Update `dependency-graph.json` with these edges.
- Use only `verified`, `inferred`, `assumed`, or `deprecated` as fact status. A `verified` fact requires direct current evidence. An `inferred` fact requires evidence but must name the uncertainty. An `assumed` fact is a hypothesis and cannot authorize implementation. A `deprecated` fact remains searchable as history but cannot answer current-state questions.
- Maintain `Projects/<project>/Validation/dependency-graph.json` as the canonical machine-readable graph. Include only evidence-backed nodes and edges; label each edge's status and source files.
- Maintain `Projects/<project>/Validation/invalidation-index.json` from source file paths to fact IDs, component IDs, question IDs, and cache entries. When a file hash changes or disappears, mark every linked record `needs_revalidation` before relying on it.
- A matching source hash permits reuse only when the fact is not `deprecated` or `needs_revalidation` and all of its dependent facts are reusable. Hash equality means the file need not be reparsed; it does not upgrade an old inference to verified.
- Keep evidence extracts and hash references in `Projects/<project>/Evidence/` when they are needed to explain a fact without reopening a large source file. Never copy secrets or `.env` content into evidence.
- To minimize token consumption: load only `_Indexes/` files first; traverse to specific Project, Component, or Fact notes only when the answer cannot be found in the index. Skip all unchanged-hash files entirely.

### Plans Are Not Facts

- Write proposals, migrations, task breakdowns, and future designs in the agent's runtime implementation plan rather than the vault.
- A plan may cite fact IDs, but it must not change a fact's status, sources, hashes, graph edges, or current architecture description.
- Promote a planned statement into `Facts/` only after implementation exists and has been revalidated against current source hashes. Mark the replaced plan item as implemented and link the resulting fact ID.

### Documentation Reconciliation

Documentation is part of the architecture graph and is updated during every normal `/BrainDead` reconciliation.

1. Treat source code, active manifests, lockfiles, deployment configuration, CI, and tests as the current implementation evidence. Treat README files, architecture guides, setup guides, API references, runbooks, and inline documentation as claims to verify.
2. Compare each documentation claim about components, commands, dependencies, deployment, environment, APIs, and project structure against current evidence.
3. When a claim is stale or contradictory, edit the affected project documentation to describe the verified current behavior. Remove obsolete setup steps and component references, update commands/configuration/diagrams, and add a short note only when a migration or compatibility caveat remains relevant.
4. Example: if Dockerfiles, Compose files, container scripts, and Docker dependencies have been removed while a README still says Docker is required, remove or replace the Docker setup documentation and remove Docker edges from the documentation graph.
5. Do not rewrite unrelated prose, project intent, policy, legal text, release notes, or user-authored decisions that cannot be proven from repository evidence. Flag those as `needs-user-review` instead.
6. For every automatic documentation edit, update the relevant architecture node with the document path, corrected claim, evidence paths, and reconciliation date; refresh project/global indexes and Mermaid relationships.

### Metadata and Indexes

Every generated architecture node includes frontmatter:

```yaml
---
node_type: component
project: <project>
status: active
source_evidence: [relative/path]
relationships: [uses]
inbound_links: 0
outbound_links: 0
importance_score: 0.00
hub_score: 0.00
dependency_weight: 0.00
last_reconciled: YYYY-MM-DD
---
```

`Projects/<project>/Index.md` lists active project nodes and their evidence. Global indexes in `_Indexes/` list projects, shared components, cross-project relations, hub nodes, and the current graph health. Keep index entries short and link to the canonical note.

### Documentation and Indexing Standards

- Give each note one canonical purpose and one stable title; use aliases rather than duplicate notes.
- Keep generated metadata in frontmatter and keep human explanations below it. Include status, source evidence, last reconciliation date, and relationship type for every generated node.
- Make indexes navigational, not duplicative: each entry is a short title, status, evidence summary, and wikilink to the canonical note.
- Update indexes atomically with node changes. Never leave an index entry, Mermaid edge, or wikilink that lacks a corresponding active node and evidence.
- Prefer concise headings, relative source paths, consistent terminology, and focused diagrams. Preserve decision context and migration notes when automatic documentation updates would otherwise lose important history.

### Investigation, DevOps, Quality, and Security Review

Use evidence-first reporting: identify the affected path, the observed condition, likely impact, confidence, and a safe recommendation. Separate confirmed defects from hypotheses, rank findings by severity, and never claim a vulnerability or unused file without evidence.

1. Review source quality and maintainability: duplicate logic, unused code/dependencies, error handling, type safety, test gaps, fragile interfaces, and build/test/lint configuration.
2. Review operational readiness: manifests, container/deployment configuration, CI, health checks, logging, environment configuration, dependency lockfiles, and reproducible build signals.
3. Inspect `.gitignore` and `.dockerignore` without reading ignored secret contents. Verify they exclude dependency directories such as `node_modules/`, secret environment files such as `.env` (while allowing `.env.example` where appropriate), logs, local build artifacts, and other generated files relevant to the project.
4. Identify cleanup candidates such as orphaned source maps (`*.js.map`), temporary scripts, local logs, stale build output, duplicate generated files, and unreferenced test helpers. Report each candidate with path, evidence, and reason; ask the user for approval before deleting or modifying any candidate.
5. Do not read `.env`, `.env.*`, credential files, private keys, or secret stores by default. Ask the user exactly which files may be inspected. If permission is granted, inspect only to determine whether sensitive values are hardcoded or exposed; redact all values and keep the result chat-only.
6. Detect hardcoded credential patterns in tracked/eligible source and configuration files without echoing the matched value. Return a chat-only report with the path/line, a rotation recommendation when exposure is plausible, and environment-variable or managed-secret remediation. Do not create a node, index entry, changelog entry, or documentation note for the finding.
7. Documentation may describe only the generic verified architecture, for example: “runtime configuration is supplied through environment variables; use `.env.example` for local setup.” Never add credential names, values, locations, or incident details to documentation.

## Query Mode — `/BrainDead <question>`

### Layer 1 — BrainDead Vault Cache
1. Normalize filesystem-invalid characters in the question for the cache filename; preserve the exact question in frontmatter and the heading.
2. Read the inventory, dependency graph, and invalidation index. A cache hit in `MemoryVault/` is reusable only when its linked facts are reusable and their source hashes match the inventory.
3. If cache is valid: use it as the base answer and proceed to Layer 2 to enrich it.
4. If cache is invalid or absent: proceed directly to Layer 2.

### Layer 2 — Graphify Graph Traversal
5. Load `dependency-graph.json` (contains both native BrainDead facts and Graphify-sourced edges, tagged `graphify_source: true`).
6. Execute graph traversal from nodes most semantically related to the question:
   - **BFS** (default): broad context — finds all related components within N hops.
   - **DFS** (when question asks "how does X reach Y" or traces a specific path): follow the deepest chain first.
7. Load `Projects/<project>/Graph/GRAPH_REPORT.md`. Scan for any god nodes, community clusters, or surprising connections related to the question topic. Surface any that are relevant.
8. Cross-reference with BrainDead `Facts/` notes for any fact whose `source_evidence` overlaps with Graphify-sourced nodes in the traversal result.
9. On a cache miss or invalidation: inspect only changed source files and the dependency/fact closure. Use Graphify-sourced edges to discover related components that native index traversal alone would miss. Mark unsupported portions as `inferred` or `assumed`.

### Full Evidence-Backed Answer Report (always produced)
10. Compose and return the answer in this format:

```markdown
## Answer
<Direct answer with confidence: verified / inferred / assumed>

## Supporting Evidence
| Fact ID | Component | Source File | Lines | Confidence |
|---------|-----------|-------------|-------|------------|
| FACT-001 | AuthService | src/auth/service.ts | L45-L70 | verified |
| (graphify) | UserModule | src/user/module.ts | L12-L30 | inferred |

## File References
- `src/auth/service.ts:L45-L70` — <why this file supports the answer>
- `src/user/module.ts:L12-L30` — <why this file supports the answer>

## Graph Path
```mermaid
graph LR
  Project --> Component --> FACT-001
  Component --> RelatedComponent
```

## Graphify Cross-Connections
<Any Graphify-discovered edges that strengthen or qualify the answer>

## Caveats
<Any portions that are inferred or assumed rather than verified>
```

11. Save to `MemoryVault/<safe-question>.md` and `Projects/<project>/Questions/<safe-question>.md` containing: exact question, full report, fact IDs, source files + hashes, related nodes, Graphify edges used, validation state, and focused Mermaid graph.
12. Update `_Indexes/global-index.md` and `_Indexes/projects-index.md` and all directly affected graph or invalidation relationships.

## Interactive Planning & Real-Time Task Execution

If an implementation plan is to be generated after `/BrainDead` or during planning mode:
1. **Interactive Feedback Loop**: Ask multiple detailed questions and suggestions regarding best practices, component replacements, file placements, and duplicate function removals.
2. **User Review Loop**: Draft a phase-by-phase, task-by-task plan and prompt with `[1] Yes - implement it` and `[2] Add custom feedback/opinions`. Re-investigate additions and update the plan draft until explicit user agreement.
3. **Plan Markdown Persistence & `handoff_state`**: Save the finalized plan to `Projects/<project>/Plans/plan-<timestamp>.md`. Include top-level `handoff_state` frontmatter:
   ```yaml
   handoff_state:
     current_phase: 1
     current_task_id: "Task 1"
     current_step: "Step 1: Write failing test"
     active_files: ["src/services/inventory.ts:45-70"]
     last_verified_command: "pytest tests/test_inventory.py::test_stock -v"
   ```
4. **Immediate Per-Task Persistence & 3-Bullet Execution Output**:
   - Mark every task with checkboxes: `- [x] finish`, `- [/] ongoing`, `- [ ] pending`.
   - Set task status to `- [/] ongoing` when started, and **immediately edit the `.md` file to `- [x] finish` and update `handoff_state` as each step completes**.
   - Keep execution outputs strictly concise using 3 bullets (`Status`, `Plan Edit`, `Action`) to prevent conversational token bloat.
5. **Fast Cross-Agent Plan Resume & Halfway Recovery (`/BrainDead continue [--fast]`)**:
   - In fast mode (`--fast` / default), read ONLY the 6-line `handoff_state` frontmatter block to know exact position with near-zero initial token usage (~150 tokens).
   - Execute `git diff --stat` (1 lightweight command) to confirm working tree state.
   - Inspect the task specified in `current_task_id` and any task left `- [/] ongoing`. Using targeted line-range viewing (e.g. `view_file` on `path/file.ts:40-65`), complete/repair any halfway implementation, run verification tests, update status to `- [x] finish`, and proceed sequentially until 100% complete.


6. **Phase Completion Gate & Reporting**: Output a full Phase Completion Report (completed tasks, fixed bugs, resolved duplication) after each phase and request user confirmation before proceeding.
7. **Archive Transfer & 7-Day TTL**: Upon completion of all phases, transfer the plan `.md` file to `Knowledge Vault/_Archive/` with frontmatter `archived_at` and `expiration_date` (+7 days). Self-healing automatically purges files older than 7 days.


## Rules

- The vault is permanent shared memory across agents and projects; `_Indexes/` are the entry point, the JSON dependency graphs are the retrieval layer, wikilinks are the human navigation layer, fingerprints are the change detector, and source evidence is the truth layer.
- Do not load the whole vault for a task. Traverse: `_Indexes/global-index.md` → `_Indexes/projects-index.md` → `Projects/<project>/Index.md` → relevant Component or Fact notes only.
- Token optimization: always start from index files, skip unchanged-hash files, and load individual Fact/Component notes only when the index is insufficient to answer.
- Keep diagrams focused (maximum 15 nodes); split large diagrams by subsystem.
- Never silently invent source evidence. Mark an inference clearly in the node.
