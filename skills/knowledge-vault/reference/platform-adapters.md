# Platform Adapters — Manual Installation

If the auto-installer does not support your agent platform, use these manual instructions.

## Prerequisites

- An Obsidian vault with `Knowledge Vault/` and `GLOBAL-PROJECT-MEMORY.md`
- The `skills/knowledge-vault/` directory from this repository

## Claude Code

```bash
# Copy the skill to Claude Code's skill directory
mkdir -p ~/.claude/skills/knowledge-vault
cp -r skills/knowledge-vault/* ~/.claude/skills/knowledge-vault/

# Or use skills-manager if available
mkdir -p ~/.skills-manager/skills/knowledge-vault
cp -r skills/knowledge-vault/* ~/.skills-manager/skills/knowledge-vault/
```

Then add to `~/.claude/settings.json`:
```json
{
  "enabledPlugins": {
    "knowledge-vault@local": true,
    "obsidian@obsidian-skills": true
  }
}
```

## opencode

```bash
mkdir -p ~/.config/opencode/skills/knowledge-vault
cp -r skills/knowledge-vault/* ~/.config/opencode/skills/knowledge-vault/
```

OpenCode auto-discovers all `SKILL.md` files under `~/.config/opencode/skills/`. No config changes needed.

## Cursor

Create `~/.cursor/rules/knowledge-vault.mdc`:

```yaml
---
description: Knowledge Vault — persistent project memory via Obsidian vault
globs: "**/*"
---
```

Then append the contents of `skills/knowledge-vault/SKILL.md` below the frontmatter.

## Codex

```bash
mkdir -p ~/.codex/skills/knowledge-vault
cp -r skills/knowledge-vault/* ~/.codex/skills/knowledge-vault/
```

## GitHub Copilot

Add this section to `.github/copilot-instructions.md` in your repository:

> ## Knowledge Vault Protocol
> Before starting any task, read `Knowledge Vault/GLOBAL-PROJECT-MEMORY.md` and the relevant project cluster. After changes, update the project nodes and GLOBAL-PROJECT-MEMORY.md.

## Gemini Code Assist

Create `~/.gemini/instruction/knowledge-vault.md` with the contents of `skills/knowledge-vault/SKILL.md`.

## Any Other Agent

Use the handoff template (`templates/handoff.md`) to transfer context between agents. Copy the filled template and paste it as context before starting work.
