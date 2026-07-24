---
name: brain-dead
description: "Portable permanent project brain. Use for /BrainDead scans and BrainDead question mode."
---

# BrainDead — Portable Permanent Brain

BrainDead maintains a local, indexed Knowledge + Retrieval + Validation memory that any supported AI can load. It uses the native rules in `skills/knowledge-vault/`, including hash-based incremental reconciliation, evidence-backed facts, and a machine-readable dependency graph; it must never install, clone, pull, or request a third-party skill or graph engine.

## Commands

### `/BrainDead`

1. Resolve or create the Knowledge Vault using the runtime platform and configured/default vault location; never use a hardcoded user path.
2. Ensure `Knowledge Vault/SecondaryBrain/`, `_Indexes/`, `_Archive/`, and `GLOBAL-PROJECT-MEMORY.md` exist.
3. Identify the project from the current repository directory name and ensure `SecondaryBrain/<project>/` exists.
4. Read the global index, project index, project hub, and only nodes connected to the current task.
5. Scan every eligible file in the current project: source, tests, manifests, lockfiles, infrastructure, configuration, CI, scripts, and documentation. Separately list binary/generated/vendor files that cannot be fully analyzed.
6. Review source quality, operational readiness, dependency/configuration hygiene, security signals, and test coverage; inspect `.gitignore` and `.dockerignore` for unsafe or incomplete exclusions.
7. Identify generated/trash-file cleanup candidates (for example stray `*.js.map`, local logs, temporary scripts, and obsolete build output) but ask before deleting or changing any of them.
8. Ask for explicit permission before reading any `.env` file. If permitted, inspect only for hardcoded sensitive values and return a redacted, chat-only report; never print or write secret findings/values to notes, changelogs, documentation, or indexes. Documentation may state only the generic architecture rule that configuration uses environment variables.
9. Reconcile architecture and documentation with source evidence, repair links/indexes, delete dead generated nodes, and update cross-project component relationships.
10. Return a chat report covering changed architecture, documentation corrections, likely bugs, duplicate/unused features, security/DevOps/quality findings, cleanup candidates, and prioritized recommendations. Ask whether the user wants a phase-by-phase implementation plan saved under `SecondaryBrain/<project>/Plans/`.

### `/BrainDead <question>`

1. Look for a matching answer in `<project-root>/MemoryVault/`.
2. On a hit, return the stored detailed answer, sources, and related nodes.
3. On a miss, search the project and global indexes, inspect only the relevant code and notes, then answer.
4. Save a readable, filesystem-safe question-named Markdown cache entry and a linked permanent Q&A node; refresh affected indexes and relationships.

## Required Behavior

- Use native Obsidian-flavored Markdown rules from `reference/obsidian-markdown.md`.
- Treat source files, configuration, infrastructure, tests, and documentation as architecture evidence.
- Every active relationship has a `[[wikilink]]`, index record, and focused Mermaid edge.
- Reconciliation is evidence-based: create/update nodes for present components; remove relationships and delete generated nodes that no longer have source evidence or valid active references.
- Keep the global vault compact through indexes and selective traversal; do not load every note merely because the vault is large.
