# BrainDead — AI Agent Skills

Multi-function skill repository for AI coding agents. Includes:

- **SecondaryBrain** — Persistent project memory via Obsidian vault (auto-detected, WSL-aware)
- **MemoryVault** — Per-project Q&A cache in `MemoryVault/` (auto-created on query)
- **Bug tracking** — Full bug lifecycle (unsolved → solving → solved) with vault nodes
- **Change classification** — Auto-detect bug/feature/major/minor changes
- **CI/CD pipeline** — Quality gates + branch enforcement + push flow
- **Agent auto-setup** — Automatically configures `AGENTS.md`/`CLAUDE.md`/`.cursor/rules/` with SecondaryBrain protocol

## Requirements

- **Obsidian vault** (optional — auto-detected or created at default location)
- **git** (for dependency updates)
- One of: Claude Code, opencode, Cursor, Codex, Copilot, Gemini Code Assist

## Quick Install

### Windows (PowerShell)

```powershell
.\install.ps1
```

### WSL / Linux

```bash
chmod +x install.sh
./install.sh
```

### What the installer does

1. Detects your Obsidian vault (reads Obsidian config, checks common paths)
2. Scaffolds `SecondaryBrain/` inside the vault with `GLOBAL-PROJECT-MEMORY.md`
3. Downloads dependency skills: `obsidian-skills` + `graphify`
4. Detects installed AI agents (Claude Code, opencode, Cursor, Codex, Copilot, Gemini)
5. Installs BrainDead skills to each detected agent
6. Writes `brain-config.json` with vault path and repo root

## Manual Install by Agent

If the auto-installer doesn't support your setup, install manually:

### Claude Code

```bash
mkdir -p ~/.claude/skills/secondary-brain
cp -r skills/secondary-brain/* ~/.claude/skills/secondary-brain/
```

Then add to `~/.claude/settings.json`:
```json
{
  "enabledPlugins": {
    "secondary-brain@local": true,
    "obsidian@obsidian-skills": true
  }
}
```

### opencode

```bash
mkdir -p ~/.config/opencode/skills/secondary-brain
cp -r skills/secondary-brain/* ~/.config/opencode/skills/secondary-brain/
```

OpenCode auto-discovers all `SKILL.md` files under `~/.config/opencode/skills/`. No config changes needed.

### Cursor

```bash
mkdir -p ~/.cursor/rules
cp skills/secondary-brain/SKILL.md ~/.cursor/rules/secondary-brain.mdc
```

Or create `~/.cursor/rules/secondary-brain.mdc` with frontmatter:
```yaml
---
description: "SecondaryBrain — persistent project memory via Obsidian vault"
globs: "**/*"
---
```
Then append the contents of `skills/secondary-brain/SKILL.md` below the frontmatter.

### Codex

```bash
mkdir -p ~/.codex/skills/secondary-brain
cp -r skills/secondary-brain/* ~/.codex/skills/secondary-brain/
```

### GitHub Copilot

Add this section to `.github/copilot-instructions.md` in your repository:

```markdown
## SecondaryBrain Protocol
Before starting any task, read `GLOBAL-PROJECT-MEMORY.md` and the relevant project cluster.
After changes, update the project nodes and GLOBAL-PROJECT-MEMORY.md.
Classify every change (bug/feature/major/minor) and track bugs in the vault.
```

### Gemini Code Assist

```bash
mkdir -p ~/.gemini/instruction
cp skills/secondary-brain/SKILL.md ~/.gemini/instruction/secondary-brain.md
```

## Slash Commands

Use these in any AI agent chat after installing:

| Command | What it does |
|---|---|
| `/BrainDead` | Full pipeline — vault context + CI/CD checks + push offer |
| `/BrainDead vault` | Vault only — load context, document, update nodes |
| `/BrainDead cdci` | CI/CD — ensure vault + skills installed, run gates, offer push |
| `/BrainDead update` | Pull latest BrainDead from GitHub, re-install skills |
| `/BrainDead <question>` | Query mode — check MemoryVault → SecondaryBrain → research → store → answer |

### Examples

```
/BrainDead                                    — full pipeline
/BrainDead vault                              — vault only
/BrainDead cdci                                — CI/CD
/BrainDead update                              — update skills
/BrainDead how many tier rank in this project? — query mode
```

## Skill Commands

Use `use <skill>:<command>` to invoke sub-skills directly:

### secondary-brain

| Command | What it does |
|---|---|
| `use secondary-brain:connect` | Read vault context, detect project, update nodes (same as `/BrainDead vault`) |
| `use secondary-brain:deep` | Full ceremony — scoring, pruning, prediction, refactor |
| `use secondary-brain:handoff` | Generate project handoff for another AI agent |
| `use secondary-brain:status` | Check vault health — path, nodes, bugs, MemoryVault |
| `use secondary-brain:query` | Same as `/BrainDead <question>` |
| `use secondary-brain:update` | Same as `/BrainDead update` |

### cicd

| Command | What it does |
|---|---|
| `use cicd:pipeline` | Full CI/CD pipeline (same as `/BrainDead cdci`) |
| `use cicd:setup` | Configure CI/CD with GitHub |
| `use cicd:push` | Manual push with quality gates |
| `use cicd:workflows` | View GitHub Actions anatomy |

## npm Scripts

| Script | Description |
|---|---|
| `npm run push` | Interactive git push with CI quality gates |
| `npm run setup` | Run the installer |

## Features

### Vault Auto-Detection

On every session, BrainDead automatically:
1. Checks `brain-config.json` for cached vault path
2. Detects platform: WSL, native Windows, macOS, or Linux
3. Reads Obsidian's own config (`vault.json`) to find registered vaults
4. Falls back to default location (`Documents/Obsidian Vault`)
5. If no vault exists, asks permission to create one
6. Writes resolved path to `brain-config.json`

**WSL support:** When running in WSL, vault paths use `/mnt/c/...` so both Windows Obsidian and WSL agents share the same vault.

### Agent Config Auto-Setup

Every `/BrainDead vault` session automatically:
- Detects which agent is running (opencode, Claude Code, Cursor, etc.)
- Finds the agent's config file (`AGENTS.md`, `CLAUDE.md`, `.cursor/rules/`, etc.)
- Appends SecondaryBrain protocol rules (never overwrites existing content)
- Subsequent sessions skip re-write (already configured)

### Change Classification & Bug Tracking

All changes are automatically classified and tracked:

| Signal | Type | Vault action |
|---|---|---|
| `fix:`, `bugfix:`, `hotfix:` | `bug-unsolved` / `bug-solved` | Create/update bug node |
| `feat:`, `feature:`, `add:` | `feature` | Create/update feature node |
| `refactor:`, `rewrite:` | `major-refactor` | Update architecture node |
| `docs:`, `chore:`, `style:` | `minor` | Changelog entry only |

Bugs follow a lifecycle: **unsolved** → **solving** → **solved**, with full root cause and fix documentation.

### MemoryVault — Project Q&A Cache

Every `/BrainDead <question>` creates:
- `MemoryVault/<slug>.md` in the project root (fast cache)
- A Q&A node in `SecondaryBrain/<Project>/` (permanent graph record)

Questions are cached by filename. Re-asking the same question returns the cached answer instantly.

## Project Structure

```
├── SKILL.md                              # Master skill — dispatches /BrainDead commands
├── skills/
│   ├── secondary-brain/                  # Core: Obsidian vault integration
│   │   ├── SKILL.md                      # Full protocol definition
│   │   ├── brain-config.json             # Created by installer (vault path, repo root)
│   │   ├── templates/
│   │   │   ├── 00-project-node.md        # Project hub node
│   │   │   ├── 01-feature-node.md        # Feature node
│   │   │   ├── 02-bug-node.md            # Bug tracking node
│   │   │   ├── 03-qa-node.md             # Q&A node
│   │   │   └── 04-memory-vault.md        # MemoryVault file template
│   │   └── reference/
│   │       ├── deep-mode.md              # Full ceremony pipeline
│   │       ├── scoring-guide.md          # Node importance scoring
│   │       ├── platform-adapters.md      # Manual install per agent
│   │       └── mermaid-cheatsheet.md     # Mermaid diagram reference
│   ├── obsidian/                         # Bundled from kepano/obsidian-skills
│   └── cicd/                             # CI/CD pipeline instructions
├── scripts/
│   └── push.js                           # npm run push — git with quality gates
├── install.ps1                           # Windows auto-installer
├── install.sh                            # WSL/Linux installer
├── .claude-plugin/
│   └── plugin.json                       # Plugin registry
└── .github/workflows/                    # CI/CD pipeline definitions
```

## Updating

```bash
/BrainDead update
```

Or manually:

```bash
cd path/to/BrainDead
git pull --ff-only
.\install.ps1        # Windows
./install.sh         # Linux/WSL
```
