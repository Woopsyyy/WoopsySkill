---
name: ai-agent-skills
description: "Multi-function skill repository. Slash commands: /BrainDead (full), /BrainDead vault (vault only), /BrainDead cdci (CI/CD), /BrainDead update (update skills), /BrainDead <question> (query mode)."
argument-hint: "[/BrainDead|/BrainDead vault|/BrainDead cdci|/BrainDead update|/BrainDead <question>]"
---

# BrainDead — Master Controller

This skill dispatches to sub-skills based on the slash command used.

## Slash Commands

### `/BrainDead` — Full Pipeline

Triggers EVERYTHING in sequence:

```
1. Auto-detect vault path (Obsidian or create SecondaryBrain/)
2. Connect vault (load context, detect project, report state)
3. Run CI/CD checks (branch check, remote check)
4. Offer push flow if changes exist
5. Document everything in changelog
```

### `/BrainDead vault` — Vault Only

Triggers ONLY the vault feature:

```
1. Auto-detect vault path
2. Auto-setup agent config (AGENTS.md / CLAUDE.md / etc.)
3. Connect vault (load context, detect project, report state)
4. Document changes in changelog
5. Update project nodes
```

No CI/CD, no push flow. Pure project memory management.

### `/BrainDead cdci` — CI/CD Pipeline

Triggers CI/CD pipeline including vault + skill installation:

```
1. Update dependencies (obsidian-skills + graphify → git pull)
2. Ensure vault is connected (install if missing)
3. Install all skills to current agent
4. Run CI checks (lint → typecheck → test)
5. Offer push flow with changelog gate
6. Block prod pushes
```

### `/BrainDead update` — Update Skills

Pulls the latest BrainDead skills from GitHub and re-installs:

```
1. Read repoRoot from brain-config.json
2. git pull --ff-only
3. Report what changed (git log --oneline)
4. Re-install skills to current agent
5. Update brain-config.json
```

### `/BrainDead <question>` — Query Mode

Ask any question about the current project. The agent will:

```
1. Sanitize question → filename (slug)
2. Check MemoryVault/<slug>.md → if cached, answer immediately
3. Check SecondaryBrain for existing Q&A or related nodes
4. If not found → research codebase, build comprehensive answer
5. Store answer in MemoryVault/<slug>.md
6. Create/update Q&A node in SecondaryBrain
7. Output the answer
```

## Sub-Skills

| Skill | argument-hint | Purpose |
|---|---|---|
| `secondary-brain` | `[connect\|deep\|handoff\|status\|query\|update]` | Persistent project memory via Obsidian vault |
| `cicd` | `[pipeline\|setup\|push\|workflows]` | CI/CD pipeline with vault + skill install |
| `obsidian-markdown` | — | Obsidian Flavored Markdown syntax |
| `obsidian-bases` | — | Obsidian Bases (.base files) |
| `json-canvas` | — | JSON Canvas (.canvas files) |
| `obsidian-cli` | — | Obsidian CLI operations |
| `defuddle` | — | Web page to clean markdown |

## Usage

```
You: /BrainDead
Agent: Runs full pipeline — vault context + CI/CD checks + push offer

You: /BrainDead vault
Agent: Vault only — load context, document, update nodes

You: /BrainDead cdci
Agent: CI/CD pipeline — ensure vault + skills installed, run gates, offer push

You: /BrainDead update
Agent: Pulls latest BrainDead from GitHub, re-installs skills

You: /BrainDead how many tier rank in this project?
Agent: Checks MemoryVault/ → SecondaryBrain → researches → stores → answers
```

## Adding a New Skill

1. Create `skills/<name>/SKILL.md` with YAML frontmatter
2. Add any reference docs to `skills/<name>/reference/`
3. Update this master SKILL.md table and slash commands
4. Run the installer to propagate to your agents
