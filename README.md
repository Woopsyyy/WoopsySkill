# AI Agent Skills

Multi-function skill repository for AI coding agents. Includes:

- **secondary-brain** — Persistent project memory via Obsidian vault
- **obsidian** — Obsidian tooling (markdown, bases, canvas, CLI)
- **cicd** — CI/CD pipeline automation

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

The installer auto-detects your Obsidian vault and installed AI agents (Claude Code, opencode, Cursor, Codex, Gemini, Copilot, Antigravity).

## Usage

Once installed, invoke skills from your AI agent:

- `use secondary-brain:connect` — read vault before task, update after
- `use secondary-brain:deep` — full ceremony (scoring, pruning, prediction)
- `use secondary-brain:handoff` — generate project handoff for another agent
- `use secondary-brain:status` — check vault health
- `use cicd:push` — learn the npm run push flow

## npm Scripts

| Script | Description |
|---|---|
| `npm run push` | Interactive git push with CI quality gates |
| `npm run install` | Run the installer |

## Project Structure

```
├── SKILL.md                         # Master skill — describes all sub-skills
├── skills/
│   ├── secondary-brain/             # Core: Obsidian vault integration
│   │   ├── SKILL.md                 # Canonical skill definition
│   │   ├── brain-config.json        # Created by installer
│   │   ├── templates/               # Node templates for the vault
│   │   └── reference/               # Deep-mode docs, scoring, mermaid
│   ├── obsidian/                    # Bundled from kepano/obsidian-skills
│   └── cicd/                        # CI/CD pipeline instructions
├── scripts/
│   └── push.js                      # npm run push — git with quality gates
├── install.ps1                      # Windows auto-installer
├── install.sh                       # WSL/Linux installer
└── .github/workflows/               # CI/CD pipeline definitions
```
