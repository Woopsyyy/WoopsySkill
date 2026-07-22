---
name: secondary-brain
description: "Persistent project memory framework. Vault auto-detection, MemoryVault Q&A, bug lifecycle tracking, agent config auto-setup."
argument-hint: "[/BrainDead vault|connect|deep|handoff|status|query|update]"
---

# SecondaryBrain — Project Memory Framework — `/BrainDead vault`

This skill handles `/BrainDead vault` — vault-only operations (project memory, changelog, documentation).
Also responds to `/BrainDead` (part of the full pipeline — see root SKILL.md) and `/BrainDead <question>` (query mode).

Architecture: template/orchestration layer delegating to:

- **`obsidian-skills`** → teaches us how Obsidian works so we write correct wikilinks, callouts, embeds, properties, Mermaid diagrams
- **`graphify`** → teaches us knowledge graph extraction and entity resolution so we build connected, queryable documentation

## Dependency Check (Run on First Load)

Ensure dependencies are installed AND up to date:

```
required:
  - https://github.com/kepano/obsidian-skills
    → skills: obsidian-markdown, obsidian-bases, json-canvas, obsidian-cli, defuddle
    → purpose: read/write vault with correct Obsidian syntax
  - https://github.com/Graphify-Labs/graphify
    → purpose: knowledge graph extraction, entity resolution, graph queries, documentation
```

### Update step (always run)

```bash
cd skills/obsidian && git pull --ff-only
cd skills/graphify && git pull --ff-only
```

If missing, clone:

```bash
git clone --depth 1 https://github.com/kepano/obsidian-skills.git skills/obsidian
git clone --depth 1 https://github.com/Graphify-Labs/graphify.git skills/graphify
```

Report: `Dependencies: obsidian-skills v<commit> ✓, graphify v<commit> ✓`

## Vault Auto-Detection (Run Before Everything)

The vault path is resolved at runtime — no hard-coded paths.

### Step 1: Check cache

Read `skills/secondary-brain/brain-config.json`. If `vaultPath` exists and the directory is valid, use it and skip to Step 5.

### Step 2: Detect platform

Run these checks to determine OS:

```
WSL:  grep -qi microsoft /proc/version 2>/dev/null && echo "wsl"
WIN:  $env:OS (PowerShell) → "Windows_NT"
MAC:  uname -s → "Darwin"
LIN:  uname -s → "Linux" (not WSL)
```

### Step 3: Resolve vault path by platform

Based on detected platform, check these paths (in order):

**If WSL:**
1. Get Windows username: `cmd.exe /c echo %USERNAME% 2>/dev/null | tr -d '\r'`
2. Check Obsidian config: `/mnt/c/Users/{win_user}/AppData/Roaming/obsidian/vault.json`
3. Parse vault paths from that JSON, check each for `SecondaryBrain/GLOBAL-PROJECT-MEMORY.md`
4. If not found, check default: `/mnt/c/Users/{win_user}/Documents/Obsidian Vault/`

**If native Windows:**
1. Check Obsidian config: `$env:APPDATA\obsidian\vault.json`
2. Parse vault paths, check each for `SecondaryBrain\GLOBAL-PROJECT-MEMORY.md`
3. If not found, check default: `$env:USERPROFILE\Documents\Obsidian Vault\`

**If macOS:**
1. Check Obsidian config: `~/Library/Application Support/obsidian/vault.json`
2. Parse vault paths, check each for `SecondaryBrain/GLOBAL-PROJECT-MEMORY.md`
3. If not found, check default: `~/Documents/Obsidian Vault/`

**If native Linux:**
1. Check Obsidian config: `~/.config/obsidian/vault.json`
2. Parse vault paths, check each for `SecondaryBrain/GLOBAL-PROJECT-MEMORY.md`
3. If not found, check default: `~/Documents/Obsidian Vault/`

### Step 4: Fallback — create vault

If no vault found after all checks:

1. Ask user: "No Obsidian vault detected. Create a SecondaryBrain vault at `{default_path}` and register it with Obsidian? [y/N]"
2. If yes:
   - Create `{default_path}/.obsidian/` (so Obsidian recognizes it as a vault)
   - Create `{default_path}/SecondaryBrain/`
   - Scaffold `GLOBAL-PROJECT-MEMORY.md` and initial structure
   - Write resolved path to `brain-config.json`
3. If no: abort with instructions to set up manually

**Important:** When in WSL, the vault should be at `/mnt/c/...` not `~/...` — always write to the Windows filesystem so Obsidian can access it.

### Step 5: Cache

Write the resolved path to `skills/secondary-brain/brain-config.json`:
```json
{
  "vaultPath": "{resolved_path}",
  "lastUpdated": "{date}",
  "repoRoot": "{repo_root}"
}
```

### Step 6: Ensure SecondaryBrain directory exists

```
{vaultPath}/SecondaryBrain/
{vaultPath}/SecondaryBrain/GLOBAL-PROJECT-MEMORY.md
{vaultPath}/SecondaryBrain/_Changelog/
{vaultPath}/SecondaryBrain/_ManualPrompting/
{vaultPath}/SecondaryBrain/_System/
{vaultPath}/SecondaryBrain/_System/reference-architecture-protocol.md
{vaultPath}/Ai - skills/
```

If `GLOBAL-PROJECT-MEMORY.md` is missing, scaffold it with:
```markdown
# GLOBAL PROJECT MEMORY

## Active Clusters
_(none yet)_

## Evolution Timeline
_(none yet)_

## Deprecated Nodes
_(none yet)_
```

## Agent Config Auto-Setup

On every `/BrainDead vault` and `/BrainDead`, automatically configure the project's agent instructions so the SecondaryBrain protocol is enforced for all future sessions.

### Detection

Check which agent is running and which config files exist in the project root:

| Agent | Config file | Location |
|---|---|---|
| opencode | `AGENTS.md` | Project root |
| Claude Code | `CLAUDE.md` | Project root or `~/.claude/CLAUDE.md` |
| Cursor | `.cursor/rules/secondary-brain.mdc` | Project root |
| Codex | config | Agent-specific |
| Copilot | `.github/copilot-instructions.md` | Project root |
| Gemini | instruction file | Agent-specific |

### What to write

Check if the SecondaryBrain protocol section already exists in the file. If not, **append** (never overwrite existing content):

```markdown
## SecondaryBrain Protocol

This project uses SecondaryBrain for persistent project memory.

**Every session MUST follow these rules automatically:**

### Pre-Task
1. Load `GLOBAL-PROJECT-MEMORY.md` and the project's hub node
2. Check MemoryVault/ for existing Q&A before researching

### During Work
3. Classify every change: `bug-unsolved`, `bug-solved`, `feature`, `major-refactor`, `minor`
4. Bug lifecycle: create unsolved bug node -> mark solved with fix documentation when fixed

### Post-Task
5. Update `_Changelog/YYYY-MM-DD.md` with what changed and why
6. Update project nodes in SecondaryBrain/<Project>/
7. Update GLOBAL-PROJECT-MEMORY.md cluster entry + timeline
8. No undocumented features — everything goes in the vault

### Commands
- `/BrainDead` — full pipeline
- `/BrainDead vault` — vault only
- `/BrainDead cdci` — CI/CD
- `/BrainDead update` — update BrainDead skills from GitHub
- `/BrainDead <question>` — query mode with MemoryVault/ caching
```

**For opencode specifically:**
- Write to `AGENTS.md` in project root (auto-discovered by opencode)
- If opencode global config exists at `~/.config/opencode/opencode.jsonc`, ensure skills are registered there

### Report

Log what was configured: "Auto-setup: appended SecondaryBrain protocol to {config_file}"

## How the Three Skills Work Together

```
   +-------------------------------------------------------+
   |  secondary-brain (this skill)                         |
   |  +-- Template/framework layer                         |
   |  +-- Defines: what to document, when, where           |
   |  +-- Defines: changelog rules, node structure          |
   |  +-- Defines: vault resolution, auto-setup            |
   |  +-- Defines: bug tracking, query mode                |
   |  +-- Reads/writes: brain-config.json, GLOBAL headers  |
   |                                                       |
   |  delegates TO:                                        |
   |  +----------------+  +------------------------------+  |
   |  | obsidian-      |  |  graphify                    |  |
   |  | skills         |  |  +-- Extract entities        |  |
   |  | +-- wikilinks  |  |  +-- Build knowledge graphs  |  |
   |  | +-- callouts   |  |  +-- Query relationships     |  |
   |  | +-- embeds     |  |  +-- Generate graph docs      |  |
   |  | +-- properties |  |                               |  |
   |  | +-- Mermaid    |  +------------------------------+  |
   |  +----------------+                                    |
   |                                                       |
   |  produces:                                            |
   |  _Changelog/     SecondaryBrain/<Project>/ nodes      |
   |  GLOBAL-PROJECT- Ai - skills/ patterns                |
   |  MEMORY.md       MemoryVault/ (project root)          |
   +-------------------------------------------------------+
```

## MemoryVault — Project Q&A Cache

A per-project cache of every question asked via `/BrainDead <question>`.

### Location

```
{project_root}/MemoryVault/
```

### File naming

The question is sanitized to a filename:

1. Lowercase
2. Replace spaces/special chars with hyphens
3. Strip leading/trailing hyphens
4. Max 80 characters
5. Extension: `.md`

Example: `/BrainDead how many tier rank in this project?`
→ `MemoryVault/how-many-tier-rank-in-this-project.md`

### File format (use template 04-memory-vault.md)

```markdown
---
asked: {date}
source: {SecondaryBrain node path}
tags: [{tags}]
project: {project_name}
---

## Question
{exact question text}

## Answer
{full answer}

## Source Files
{list of source files referenced}
```

## Change Classification

Every change must be classified. This happens automatically during the post-task step.

### Classification Table

| Detection Signal | Classification | Vault Action |
|---|---|---|
| `fix:`, `bugfix:`, `hotfix:`, or code changes fixing incorrect behavior | `bug-unsolved` (new) / `bug-solved` (update) | Create/update bug node from 02-bug-node.md template |
| `feat:`, `feature:`, `add:`, `new:` | `feature` | Create/update feature node from 01-feature-node.md template |
| `refactor:`, `rewrite:`, `redesign:`, `migrate:`, large cross-module changes | `major-refactor` | Update architecture node + evolution timeline |
| `docs:`, `chore:`, `style:`, `config:`, small inline fixes | `minor` | Changelog entry only, no node creation |

### Bug Lifecycle

**On discovery** (agent identifies or is told about a bug):
1. Create `SecondaryBrain/<Project>/02-<bug-name>.md` from 02-bug-node.md template
2. Set status to `unsolved`
3. Set `stability_score` to `0.10` (unstable, will change)
4. Fill in: symptoms, severity, steps to reproduce
5. Link from affected feature node via `[[wikilink]]`

**During work** (agent investigates but hasn't fixed yet):
1. Update status to `solving`
2. Add investigation notes to root cause section

**On fix** (agent writes or verifies the fix):
1. Update status to `solved`
2. Fill in: root cause, fix description, fix date, verified by
3. Set `stability_score` to `0.80`
4. Update the affected feature node to link to the solved bug
5. Append to changelog: "Bug Fix — {bug name} — {one-line summary}"

## Document Everything — The Change Log Protocol

ALL changes MUST be documented — no exceptions. Every modification, fix, or update goes in TWO places:

### 1. `_Changelog/` — Chronological record

Every interaction creates a dated entry at `_Changelog/YYYY-MM-DD.md`:

```markdown
# YYYY-MM-DD — Change Log

## Summary
<one-line summary>

## Changes
- [{classification}] <file/module> — <what> — <why>

## Decisions
- <decision made> — <rationale>

## Bug Activity
- <bug-name> — discovered/solved — details

## Next
- <next planned action>
```

Append to today's file if it exists, create it if not.

### 2. Project cluster — Semantic record

Update the relevant project's node files in `SecondaryBrain/<Project>/`. Keep GLOBAL-PROJECT-MEMORY.md cluster entry and evolution timeline current.

### Change types and their vault actions

| Change Type | Changelog Entry | Node Update | GLOBAL Update |
|---|---|---|---|
| Bug fix | [{classification}] Bug — what + why | Create/update bug node | Update timeline |
| Small change | [minor] — what | Skip | Skip |
| New feature | [feature] — what + how | Create/update feature node | Update cluster + timeline |
| Refactor | [major-refactor] — what + why | Update architecture node | Update timeline |
| Q&A | [qa] — question | Create/update QA node | Add to cluster |
| Major update | [major] — full breakdown | Full node refresh | Full refresh |

## New Session Entry Point

When a user starts a new session and invokes this skill:

1. **Run vault auto-detection** (see Vault Auto-Detection section)
2. **Run agent config auto-setup** (see Agent Config Auto-Setup section)
3. **Update dependencies** — `git pull --ff-only` on obsidian-skills and graphify
4. **Load minimal context** (reduced token):
   ```
   GLOBAL-PROJECT-MEMORY.md          -> read to identify project clusters
   _Changelog/YYYY-MM-DD.md          -> most recent session
   _Changelog/YYYY-MM-DD.md          -> second most recent
   ```
5. **Detect current project** from:
   - Current working directory name -> match against `SecondaryBrain/<Project>/` folders
   - If no match, user prompt: "Which project are you working on?"
6. **Load only the detected project's hub node** — NOT every cluster, NOT other projects:
   ```
   SecondaryBrain/<Project>/<hub-node>.md  -> 10-30 lines
   ```
7. **Report context**:
   ```
   ==============================
   Vault: {resolved_path}
   Dependencies: obsidian-skills v{hash} ✓, graphify v{hash} ✓
   Auto-setup: {config_file} configured ✓
   Project: <name> (detected from <dir>)
   Status: <active|paused|deprecated>
   Last session: <date> — <summary>
   Recent: <last 2 changelog entries>
   MemoryVault: <count> entries
   ==============================
   ```
8. **Confirm with user**: "Continue working on `<project>`?"

## Slash Commands

### `/BrainDead vault` — Vault Only

```
1. Run vault auto-detection
2. Run agent config auto-setup
3. Update dependencies (git pull obsidian-skills + graphify)
4. Load minimal context (GLOBAL + changelogs + detect project)
5. Report project state
6. Wait for user task
7. After task: classify changes, document in changelog + update project nodes + refresh GLOBAL + track bugs
```

### `/BrainDead` — Full Pipeline (vault portion)

When the user types `/BrainDead`, the root SKILL.md dispatches. This skill handles the vault portion:
1. Run vault auto-detection
2. Run agent config auto-setup
3. Update dependencies
4. Connect vault
5. Document changes
6. Return control to root for CI/CD steps

### `/BrainDead <question>` — Query Mode

When the user types `/BrainDead <question>`, the root SKILL.md dispatches here:

```
1. Sanitize question to filename slug
2. Check MemoryVault/<slug>.md:
   - If file exists -> read content, output answer, DONE
3. Check SecondaryBrain/<Project>/ for matching Q&A nodes or related content:
   - Search node titles for keywords
   - If found -> create MemoryVault/<slug>.md from vault data, output answer
4. If not found in either -> research codebase:
   - Explore source files, grep for relevant patterns
   - Build comprehensive answer with full details
5. Store answer in MemoryVault/<slug>.md (use template 04-memory-vault.md)
6. Create SecondaryBrain/<Project>/<slug>.md Q&A node (use template 03-qa-node.md)
7. Append to _Changelog/YYYY-MM-DD.md: "[qa] <question>"
8. Update GLOBAL-PROJECT-MEMORY.md timeline
9. Output answer to user
```

MemoryVault is the fast cache. SecondaryBrain is the permanent graph record. Both are always updated.

### `/BrainDead update` — Update Skills

```
1. Read brain-config.json from skills/secondary-brain/
2. Get repoRoot — if missing, assume current directory
3. cd {repoRoot} && git pull --ff-only
4. Show what changed: git log --oneline -5 (before vs after)
5. Re-run install: copy SKILL.md files to agent's skill directory
6. Update brain-config.json with new commit hash
7. Report: "BrainDead skills updated to commit {hash}"
```

## Commands

### `connect` (default — always-on, same as /BrainDead vault)

**Pre-Task — before any work:**
1. Run vault auto-detection
2. Run agent config auto-setup
3. Update dependencies (git pull)
4. Load GLOBAL-PROJECT-MEMORY.md + recent changelogs + detected project's hub node
5. Report context to user, confirm project

**Post-Task — after ANY change:**
1. Classify the change (see Change Classification table)
2. If bug: create/update bug node (see Bug Lifecycle)
3. Append to `_Changelog/YYYY-MM-DD.md` with what changed and why
4. Update or add project node files under `SecondaryBrain/<Project>/` (using obsidian-skills + graphify)
5. Refresh that project's cluster entry, dependency Mermaid graph, and evolution timeline in GLOBAL-PROJECT-MEMORY.md
6. Mark superseded nodes as deprecated
7. When logic repeats across projects, extract as `Ai - skills/<pattern>.md`

**Tooling:** Write ALL vault files using `obsidian-skills` (correct wikilinks, callouts, embeds, properties). Extract ALL structure using `graphify` (entity resolution, graph queries, relationship docs).

### `deep` — Full Ceremony

Invoke for large refactors, new project bootstrapping, or periodic graph cleanup. Execute the full 10-step pipeline:

1. Update nodes (use graphify to analyze structure)
2. Update `[[wikilinks]]` (use obsidian-skills for formatting)
3. Update Mermaid graphs (use obsidian-skills for diagrams)
4. Re-run importance scoring
5. Run pruning (dead nodes -> archive)
6. Run self-healing (fix broken links, merge duplicates, resolve cycles)
7. Run refactor engine (split/merge/extract based on graph density)
8. Run future-architecture prediction (next-state, node map, failure prediction)
9. Update evolution timeline
10. Update GLOBAL-PROJECT-MEMORY.md

### `handoff` — Generate Agent Handoff

1. Load the current project's cluster and recent changelog
2. Fill the handoff template (`templates/handoff.md`)
3. Print for copy-paste to another AI agent

### `status` — Vault Health Report

Report:
- Vault path (from brain-config.json, or auto-detected)
- Detection method: cached / Obsidian config / default / created
- WSL detection: yes/no
- Dependencies: latest commit hashes for obsidian-skills + graphify
- Auto-setup: which agent config files have SecondaryBrain rules
- Number of project clusters + nodes
- MemoryVault: entry count
- Last 3 changelog entries
- Stale nodes (importance < 0.15, no inbound links)
- Bug nodes: unsolved / solving / solved counts
- Last update timestamp

### `query` — Same as `/BrainDead <question>`

Run the query protocol directly without the slash command prefix.

### `update` — Same as `/BrainDead update`

Run the update protocol directly without the slash command prefix.

## Core Rules

- Think in graphs, timelines, and future evolution
- Optimize for scalability, modularity, and reuse
- Document everything — the Changelog is mandatory, no exceptions
- Classify every change — bug/feature/major/minor — no exceptions
- Track bugs through full lifecycle — unsolved -> solving -> solved
- Every project, module, file, and skill is a NODE in three layers:
  1. **Logical Graph** — Obsidian `[[wikilinks]]` (use obsidian-skills)
  2. **Visual Graph** — Mermaid diagrams (use obsidian-skills)
  3. **Temporal Graph** — evolution timeline
- No undocumented features — if it's not in the vault, it doesn't exist
- Always check for updates before starting work. Stale dependencies are not acceptable.
