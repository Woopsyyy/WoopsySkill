---
name: BrainDead
description: "Multi-function skill repository. Slash commands: /BrainDead (full pipeline), /BrainDead backup (GitHub backup), /BrainDead update (update skills), /BrainDead <question> (query mode)."
argument-hint: "[/BrainDead|/BrainDead backup|/BrainDead update|/BrainDead <question>]"
---

# BrainDead — Master Controller

This skill dispatches to sub-skills based on the slash command used.

## Slash Commands

### `/BrainDead` — Full Pipeline

Triggers EVERYTHING in sequence:

```
1. Auto-detect vault path (Obsidian or create Knowledge Vault/)
2. Connect vault (load context, detect project, report state)
3. Run graphify on project (analyze codebase, understand structure)
4. Document findings as markdown nodes inside Knowledge Vault/
5. Create MemoryVault/ in project root for Q&A cache
6. Offer to update project nodes based on current instruction
```

### `/BrainDead backup` — Backup to GitHub

Fully automated backup to a private GitHub repo:

```
1. Detect current GitHub username (gh api user --jq .login)
2. Ensure {user}/KnowledgeGraph repo exists (create if missing)
3. Copy Knowledge Vault/ + MemoryVault/ to temp dir
4. Generate README.md with title/description/updated table
5. git push to private repo
6. Clean up temp dir
```

No user interaction required.

### `/BrainDead update` — Update Skills

Pulls the latest BrainDead skills from GitHub and re-installs:

```
1. Read repoRoot from brain-config.json
2. git pull --ff-only from https://github.com/Woopsyyy/BrainDead/
3. Report what changed (git log --oneline)
4. Re-install skills to current agent
5. Update brain-config.json
```

### `/BrainDead <question>` — Query Mode

Ask any question about the current project. The agent will:

```
1. Sanitize question → filename (slug)
2. Check MemoryVault/<slug>.md → if cached, answer immediately
3. Check Knowledge Vault for existing Q&A or related nodes
4. If not found → research codebase, build comprehensive answer
5. Store answer in MemoryVault/<slug>.md
6. Create/update Q&A node in Knowledge Vault
7. Output the answer
```

## Sub-Skills

| Skill | Purpose |
|---|---|
| `knowledge-vault` | Persistent project memory via Obsidian vault |
| `obsidian-markdown` | Obsidian Flavored Markdown syntax |
| `obsidian-bases` | Obsidian Bases (.base files) |
| `json-canvas` | JSON Canvas (.canvas files) |
| `obsidian-cli` | Obsidian CLI operations |
| `defuddle` | Web page to clean markdown |

## Usage

```
You: /BrainDead
Agent: Runs full pipeline — vault context + knowledge graph + document findings

You: /BrainDead backup
Agent: Auto backup to {user}/KnowledgeGraph private repo

You: /BrainDead update
Agent: Pulls latest BrainDead from GitHub, re-installs skills

You: /BrainDead how many tier rank in this project?
Agent: Checks MemoryVault/ → Knowledge Vault → researches → stores → answers
```

## Adding a New Skill

1. Create `skills/<name>/SKILL.md` with YAML frontmatter
2. Add any reference docs to `skills/<name>/reference/`
3. Update this master SKILL.md table and slash commands
4. Run the installer to propagate to your agents
