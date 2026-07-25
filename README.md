# BrainDead — Portable Permanent Brain

BrainDead is a self-contained, portable project-memory skill. It does not use npm, npx, shell installers, or automatic agent detection.

## Install with any AI tool that has coding capabilities

Ask any AI Agents directly using one of these prompts:

```text
Install this skill globally: https://github.com/Woopsyyy/BrainDead
```

```text
Install this skill locally in this project: https://github.com/Woopsyyy/BrainDead
```

## Commands

| Command | Behavior |
|---|---|
| `/BrainDead` | Scan the eligible codebase, reconcile architecture/docs, repair its active graph, and return findings and recommendations. |
| `/BrainDead <question>` | Return a cached project answer or research it, then store the answer and linked graph context. |

BrainDead maintains an indexed `Knowledge Vault/` in a resolved Obsidian vault and a project-local `MemoryVault/`. It never downloads, clones, pulls, or installs third-party skills or graph engines while running.
