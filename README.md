# BrainDead — Portable Permanent Brain

BrainDead gives coding agents a shared, persistent project brain. It creates an indexed `Knowledge Vault/SecondaryBrain/` inside a dynamically resolved Obsidian vault, so a later session in another agent can recover the relevant project architecture without reading the entire vault.

BrainDead is self-contained. It does not download, clone, pull, or install third-party skills or graph engines.

## Commands

| Command | Behavior |
|---|---|
| `/BrainDead` | Scan the whole eligible codebase; reconcile architecture/docs, repair its active graph, and return bugs plus recommendations. |
| `/BrainDead <question>` | Return a cached project answer or research it, then store a detailed answer and linked graph context. |

## What `/BrainDead` Maintains

```text
<resolved vault>/
  Knowledge Vault/
    SecondaryBrain/
      GLOBAL-PROJECT-MEMORY.md
      _Indexes/
      _Archive/
      <project>/
        00-Project Overview.md
        Architecture.md
        Index.md
        Components/
        Questions/
        Plan/
        Timeline.md
<project root>/
  MemoryVault/
```

Each architecture relationship is represented by an Obsidian wikilink, a focused Mermaid edge, and a project/global index entry with evidence. BrainDead links projects only when concrete evidence supports a shared component. When evidence disappears on a later scan, it removes stale relationships and deletes dead generated nodes.

During every `/BrainDead` reconciliation, BrainDead also checks project documentation against current source and configuration evidence. If documentation still describes a removed component—for example Docker after the Docker files and configuration have been removed—it updates the affected README, setup guide, architecture guide, commands, and diagrams to the verified current structure. It flags claims that cannot be proven from repository evidence for user review instead of rewriting them.

## Installation

```bash
chmod +x install.sh
./install.sh
```

On Windows:

```powershell
.\install.ps1
```

The installer finds an existing vault or creates a default vault dynamically, scaffolds the native SecondaryBrain layout, and copies the single `knowledge-vault` skill to detected local agents.

Every `/BrainDead` run inspects eligible source, test, configuration, infrastructure, CI, script, lockfile, and documentation files. It reports duplicate logic, unused components, likely bugs, broken references, risks, architecture debt, and recommended fixes directly in chat. It also reviews quality, DevOps readiness, `.gitignore`/`.dockerignore` coverage, cleanup candidates, and safe secret-management practices.

BrainDead never deletes cleanup candidates or reads `.env` files without explicit approval. Credential findings are redacted and returned only in chat; they never create vault notes, changelog entries, or documentation. Documentation may state only the generic architecture rule that runtime configuration uses environment variables.
