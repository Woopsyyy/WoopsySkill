---
name: knowledge-vault
description: "BrainDead's native portable knowledge vault: indexed project memory, self-healing architecture graph, and MemoryVault Q&A."
---

# Knowledge Vault — Native BrainDead Protocol

This is a self-contained protocol. Do not install, download, clone, pull, or delegate to external Obsidian or graph skills. Write notes using `reference/obsidian-markdown.md` and maintain the graph with the rules below.

## Dynamic Vault Resolution

Resolve paths at runtime. Never write a user name, drive letter, or fixed absolute vault path into notes, templates, or instructions.

1. Read `brain-config.json`; use `vaultPath` only when it exists and contains `Knowledge Vault/`.
2. Otherwise inspect the platform's registered Obsidian vault list, then common platform vault locations, for a directory containing `Knowledge Vault/`.
3. If none exists, create the platform default `Documents/Obsidian Vault/.obsidian/Knowledge Vault/`; under WSL, use the Windows Documents path when available.
4. Store the resolved path only in the local runtime config.

Ensure this layout:

```text
Knowledge Vault/
  SecondaryBrain/
    GLOBAL-PROJECT-MEMORY.md
    _Indexes/
      global-index.md
      components-index.md
      projects-index.md
    _Archive/
    <project>/
      00-Project Overview.md
      Architecture.md
      Index.md
      Components/
      Facts/
      Evidence/
      Questions/
      Plans/
      Timeline.md
      Validation/
        file-inventory.json
        dependency-graph.json
        invalidation-index.json
```

`<project>` is the current repository directory name. `MemoryVault/` always belongs in the current project root, never in a hardcoded location. `Facts/` stores current evidence-backed knowledge only; `Plans/` stores proposals only and must never be used as architecture evidence.

## Start a Session — `/BrainDead`

1. Resolve the vault and project directory; ensure the `Facts/`, `Evidence/`, `Plans/`, and `Validation/` directories exist.
2. Run `scripts/reconcile_inventory.py --root <project-root> --inventory <project>/Validation/file-inventory.json --write`. Do not include `.env`, credentials, private keys, dependency/vendor directories, generated output, or binary files unless the user explicitly authorizes them.
3. Read `global-index.md`, `projects-index.md`, the current project's `Index.md`, `00-Project Overview.md`, and the inventory summary.
4. Parse new and hash-changed eligible files. Do not reparse an unchanged file merely because its timestamp changed. On the first reconciliation, parse all eligible files.
5. Load `dependency-graph.json` and `invalidation-index.json`. Revalidate facts sourced by changed or removed files, then traverse only their dependent components, facts, questions, and cached answers.
6. Reconcile architecture nodes, facts, graph edges, and indexes from the revalidated evidence. Record excluded files and the reason in the inventory; never silently treat them as validated.
7. Reconcile project documentation against verified current architecture evidence and automatically edit stale documentation to match it.
8. Analyze the revalidated scope for duplicate implementations, unused code/dependencies/features, likely bugs, broken configuration/references, security/reliability risks, missing tests, operational readiness, and architecture debt.
9. Run the hygiene and security review below, without deleting files or reading `.env` files unless the user explicitly approves the relevant action.
10. Return a chat report with fingerprint counts, invalidated facts, revalidated scope, severity, evidence paths, impact, documentation corrections, security/DevOps/quality findings, cleanup candidates, and phased recommendations. Ask whether to create a phase-by-phase implementation plan in `SecondaryBrain/<project>/Plans/`; create it only after approval.

Read `reference/retrieval-validation.md` before creating or reconciling `Validation/` records, facts, or dependency edges.

## Native Graph Model

Every project, component, module, service, infrastructure item, question, and shared technology is a node. A relationship must be represented in all three forms:

1. Logical graph: `[[Note Name]]` in the related notes.
2. Visual graph: a focused Mermaid edge in the appropriate overview/architecture note.
3. Search graph: an entry in the project and global indexes with relationship type and source evidence.

### Component Discovery and Cross-Project Links

- Detect components from concrete evidence, not names alone. A Docker node, for example, requires Dockerfile, Compose, container configuration, or explicit documented use.
- Create/reuse a global component node such as `Component - Docker` when more than one active project has evidence for it.
- Link each project's local component node to that shared node and list the project in `components-index.md`.
- Record relationship type (`uses`, `depends-on`, `implements`, `shares-component`, `documents`, `answers`) and evidence paths.
- Do not create a cross-project link merely because two terms happen to be similar.

### Reconciliation and Self-Healing

On every `/BrainDead` scan:

1. Compare current evidence with stored evidence for each generated node.
2. Create nodes for newly evidenced components and update changed descriptions, sources, links, Mermaid edges, and scores.
3. For missing evidence, remove the component's outgoing/incoming active relationships, Mermaid edges, and project/global index records.
4. Delete a generated node when it has no current source evidence and no valid active references. Record its title, project, date, and deletion reason in `_Archive/deletions.md`; do not leave an active dead node.
5. Repair dangling wikilinks, duplicate generated nodes, stale index entries, and invalid Mermaid edges. Merge only generated duplicates; retain human-authored notes unless the user explicitly asks to delete them.
6. Recalculate inbound/outbound counts and scores for all affected nodes.

### Facts, Confidence, and Invalidation

- Store current architectural knowledge in `Facts/` using `templates/05-fact-node.md`. Every fact needs a stable `FACT-` ID, type, status, confidence, last verification date, source files, source hashes, dependencies, and invalidating files.
- Use only `verified`, `inferred`, `assumed`, or `deprecated` as fact status. A `verified` fact requires direct current evidence. An `inferred` fact requires evidence but must name the uncertainty. An `assumed` fact is a hypothesis and cannot authorize implementation. A `deprecated` fact remains searchable as history but cannot answer current-state questions.
- Maintain `Validation/dependency-graph.json` as the canonical machine-readable graph. Include only evidence-backed nodes and edges; label each edge's status and source files.
- Maintain `Validation/invalidation-index.json` from source file paths to fact IDs, component IDs, question IDs, and cache entries. When a file hash changes or disappears, mark every linked record `needs_revalidation` before relying on it.
- A matching source hash permits reuse only when the fact is not `deprecated` or `needs_revalidation` and all of its dependent facts are reusable. Hash equality means the file need not be reparsed; it does not upgrade an old inference to verified.
- Keep evidence extracts and hash references in `Evidence/` when they are needed to explain a fact without reopening a large source file. Never copy secrets or `.env` content into evidence.

### Plans Are Not Facts

- Write proposals, migrations, task breakdowns, and future designs only in `Plans/` using `templates/implementation-plan.md`.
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

`Index.md` lists active project nodes and their evidence. Global indexes list projects, shared components, cross-project relations, hub nodes, and the current graph health. Keep index entries short and link to the canonical note.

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

1. Normalize only filesystem-invalid characters in the question for the cache filename; preserve the exact question in frontmatter and the heading.
2. Read the inventory, dependency graph, and invalidation index before using `MemoryVault/` or a question note. A cache hit is reusable only when its linked facts are reusable and their source hashes match the inventory.
3. Traverse the dependency graph from relevant facts/components before reading notes. If the graph and reusable facts fully answer the question, return the answer from memory and name the fact IDs and verification date.
4. On a miss or invalidation, inspect only changed source files and the dependency/fact closure needed to answer accurately. Mark unsupported portions as inferred or assumed rather than silently treating them as current.
5. Write `MemoryVault/<safe-question>.md` and `Questions/<safe-question>.md` containing the exact question, detailed answer, fact IDs, source files and hashes, query terms, related nodes, validation state, and a focused Mermaid graph.
6. Update the project/global indexes and any directly affected graph or invalidation relationships.

If the user approves a plan after the normal `/BrainDead` report, use an installed local planning skill (for example, Superpowers) when one is available; otherwise use the native format. Create `SecondaryBrain/<project>/Plans/` and save a decision-complete plan derived from the report. If the user declines, make no plan files.

## Rules

- The vault is permanent shared memory across agents and projects; indexes are the entry point, the JSON dependency graph is the retrieval layer, wikilinks are the human navigation layer, fingerprints are the change detector, and source evidence is the truth layer.
- Do not load the whole vault for a task. Traverse from global index → project index → related notes.
- Keep diagrams focused (maximum 15 nodes); split large diagrams by subsystem.
- Never silently invent source evidence. Mark an inference clearly in the node.
