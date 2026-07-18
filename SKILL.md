---
name: ai-agent-skills
description: "Multi-function skill repository. Slash commands: /woopsy (full), /woopsy vault (vault only), /woopsy cdci (CI/CD pipeline + vault install + skill install)."
argument-hint: "[/woopsy|/woopsy vault|/woopsy cdci]"
---

# WoopsySkill — Master Controller

This skill dispatches to sub-skills based on the slash command used.

## Slash Commands

### `/woopsy` — Full Pipeline

Triggers EVERYTHING in sequence:

```
1. Update dependencies (obsidian-skills + graphify → git pull)
2. Connect vault (load context, detect project, report state)
3. Run CI/CD checks (branch check, remote check)
4. Offer push flow if changes exist
5. Document everything in changelog
```

Alias: `use ai-agent-skills:full`

### `/woopsy vault` — Vault Only

Triggers ONLY the vault feature:

```
1. Update dependencies (obsidian-skills + graphify → git pull)
2. Connect vault (load context, detect project, report state)
3. Document changes in changelog
4. Update project nodes
```

No CI/CD, no push flow. Pure project memory management.

Alias: `use secondary-brain:connect`

### `/woopsy cdci` — CI/CD Pipeline

Triggers CI/CD pipeline including vault + skill installation:

```
1. Update dependencies (obsidian-skills + graphify → git pull)
2. Ensure vault is connected (install if missing)
3. Install all skills to current agent
4. Run CI checks (lint → typecheck → test)
5. Offer push flow with changelog gate
6. Block prod pushes
```

Alias: `use cicd:pipeline`

## Sub-Skills

| Skill | argument-hint | Purpose |
|---|---|---|
| `secondary-brain` | `[connect\|deep\|handoff\|status]` | Persistent project memory via Obsidian vault |
| `cicd` | `[pipeline\|setup\|push\|workflows]` | CI/CD pipeline with vault + skill install |
| `obsidian-markdown` | — | Obsidian Flavored Markdown syntax |
| `obsidian-bases` | — | Obsidian Bases (.base files) |
| `json-canvas` | — | JSON Canvas (.canvas files) |
| `obsidian-cli` | — | Obsidian CLI operations |
| `defuddle` | — | Web page to clean markdown |

## Usage

```
You: /woopsy
Agent: Runs full pipeline — vault context + CI/CD checks + push offer

You: /woopsy vault
Agent: Vault only — load context, document, update nodes

You: /woopsy cdci
Agent: CI/CD pipeline — ensure vault + skills installed, run gates, offer push
```

## Adding a New Skill

1. Create `skills/<name>/SKILL.md` with YAML frontmatter
2. Add any reference docs to `skills/<name>/reference/`
3. Update this master SKILL.md table and slash commands
4. Run the installer to propagate to your agents
