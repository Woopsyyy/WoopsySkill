---
name: brain-dead
description: "Portable permanent project brain. Use for /BrainDead scans and BrainDead question mode."
---

# BrainDead — Portable Permanent Brain

BrainDead maintains a local, indexed Knowledge + Retrieval + Validation memory that any supported AI can load. It uses the native rules in `skills/knowledge-vault/`, including hash-based incremental reconciliation, evidence-backed facts, and a machine-readable dependency graph; it must never install, clone, pull, or request a third-party skill or graph engine.

## Commands

### `/BrainDead`

1. Ask the user for the directory path where they want to save or load their vault. Validate that the directory exists on the host filesystem (supporting Linux, Windows, and WSL path formats). Scan that directory to check if a `Knowledge Vault/` directory already exists; if found, load it and run self-healing before doing anything else (see Vault Self-Healing & Migration in `skills/knowledge-vault/SKILL.md`); if not, create a new one in that directory.
3. Ensure `Knowledge Vault/` contains `_Indexes/`, `_Archive/`, `_Changelog/`, `GLOBAL-PROJECT-MEMORY.md`, and a `Projects/` folder at its root level.
4. Identify the project from the current repository directory name and ensure `Projects/<project>/` exists.
5. Read the global index, project index, project hub, and only nodes connected to the current task.
6. Scan every eligible file in the current project: source, tests, manifests, lockfiles, infrastructure, configuration, CI, scripts, and documentation. Separately list binary/generated/vendor files that cannot be fully analyzed.
7. Review source quality, operational readiness, dependency/configuration hygiene, security signals, and test coverage; inspect `.gitignore` and `.dockerignore` for unsafe or incomplete exclusions.
8. Identify generated/trash-file cleanup candidates (for example stray `*.js.map`, local logs, temporary scripts, and obsolete build output) but ask before deleting or changing any of them.
9. Ask for explicit permission before reading any `.env` file. If permitted, inspect only for hardcoded sensitive values and return a redacted, chat-only report; never print or write secret findings/values to notes, changelogs, documentation, or indexes. Documentation may state only the generic architecture rule that configuration uses environment variables.
10. Reconcile architecture and documentation with source evidence, repair links/indexes, delete dead generated nodes, and update cross-project component relationships.
11. Return the report covering changed architecture, documentation corrections, likely bugs, duplicate/unused features, security/DevOps/quality findings, cleanup candidates, and prioritized recommendations. If the user wants to execute an implementation plan, analyze the size of the changes:
    - If the plan contains heavy changes, ask permission to execute it using parallel agent subagents.
    - If parallel subagents are approved, distribute tasks piece-by-piece across subagents. Once all tasks are complete, merge changes and run a final validation report confirming all phases are done and bugs/duplication are resolved.
    - If the user declines parallel subagents (choosing a single agent), execute the plan phase-by-phase. After each phase, present a status report and ask the user whether to proceed to the next phase manually or automatically finish all remaining phases and output the final validation report.

### `/BrainDead <question>`

1. Look for a matching answer in `<project-root>/MemoryVault/`.
2. On a hit, return the stored detailed answer, sources, and related nodes.
3. On a miss, search the project and global indexes, inspect only the relevant code and notes, then answer.
4. Save a readable, filesystem-safe question-named Markdown cache entry and a linked permanent Q&A node; refresh affected indexes and relationships.

## Required Behavior

- Use native Obsidian-flavored Markdown rules from `reference/obsidian-markdown.md`.
- Treat source files, configuration, infrastructure, tests, and documentation as architecture evidence.
- Every active relationship has a `[[wikilink]]`, index record, and focused Mermaid edge.
- Nest all project directories under `Projects/<project>/` at the root of `Knowledge Vault/`. Move `_Indexes/`, `_Archive/`, `_Changelog/`, and `GLOBAL-PROJECT-MEMORY.md` directly under the `Knowledge Vault/` root (no `SecondaryBrain/` folder).
- Connect Fact nodes to their owning Component node, and connect the Component node to the Project node (establishing `Project -> Component -> Fact` hierarchy). Do not connect Facts directly to the Project node.
- For multiple projects, establish a central vault node (e.g. `Knowledge Vault`) connected to each project node. Connect project nodes to each other when they share integrations/dependencies, and link Fact nodes between different projects to support each other (e.g., Project A's Fact 1 linked to Project B's Fact 2).
- Reconciliation is evidence-based: create/update nodes for present components; remove relationships and delete generated nodes that no longer have source evidence or valid active references.
- Keep the global vault compact through indexes and selective traversal; do not load every note merely because the vault is large.
