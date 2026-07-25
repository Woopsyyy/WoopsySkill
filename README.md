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
| `/BrainDead` | Scan the eligible codebase, reconcile architecture/docs, interactively generate implementation plans, repair active graph, and return findings. |
| `/BrainDead continue [--fast] [plan]` | Resume active implementation plan using ultra-compact `handoff_state` (~150 tokens), re-verify halfway tasks, and complete remaining steps. |
| `/BrainDead <question>` | Return a cached project answer or research it, then store the answer and linked graph context. |

## Features

- **Interactive Planning**: Asks detailed questions & suggestions (best practices, duplicate code cleanup, component replacements) before writing phase-by-phase implementation plans.
- **Token-Efficient Agent Jumps**: Implementation plans feature a top-level `handoff_state` header. When switching AI models (Claude, Codex, Gemini, Copilot), the new agent reads **only 6 lines of metadata** to resume execution immediately, reducing initial prompt tokens from ~5,000 to ~150 tokens.
- **Immediate Per-Task Persistence**: Tracks tasks with status indicators (`- [x] finish`, `- [/] ongoing`, `- [ ] pending`) in `Knowledge Vault/Projects/<project>/Plans/` and immediately edits the markdown file as each task step completes.
- **Halfway Task Recovery**: `/BrainDead continue` inspects both finished and halfway/ongoing tasks, uses targeted line-range viewing to repair broken or partial code from session breaks, and completes the plan 100%.
- **Phase Completion Reports**: Outputs comprehensive report of completed tasks, bug fixes, and duplication resolved after each phase.
- **7-Day Archive TTL Cleanup**: Finished plans transfer to `_Archive/` and are automatically deleted during vault self-healing after 7 days.


BrainDead maintains an indexed `Knowledge Vault/` in a resolved Obsidian vault and a project-local `MemoryVault/`. It never downloads, clones, pulls, or installs third-party skills or graph engines while running.

