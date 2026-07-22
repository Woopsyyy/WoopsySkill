# Platform Adapters — Manual Installation

If the auto-installer does not support your agent platform, use these manual instructions.

## Prerequisites

- An Obsidian vault with `SecondaryBrain/` and `GLOBAL-PROJECT-MEMORY.md`
- The `skills/secondary-brain/` directory from this repository

## Claude Code

```bash
# Copy the skill to Claude Code's skill directory
mkdir -p ~/.claude/skills/secondary-brain
cp -r skills/secondary-brain/* ~/.claude/skills/secondary-brain/

# Or use skills-manager if available
mkdir -p ~/.skills-manager/skills/secondary-brain
cp -r skills/secondary-brain/* ~/.skills-manager/skills/secondary-brain/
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

## opencode

```bash
mkdir -p ~/.config/opencode/skills/secondary-brain
cp -r skills/secondary-brain/* ~/.config/opencode/skills/secondary-brain/
```

OpenCode auto-discovers all `SKILL.md` files under `~/.config/opencode/skills/`. No config changes needed.

## Cursor

Create `~/.cursor/rules/secondary-brain.mdc`:

```yaml
---
description: SecondaryBrain — persistent project memory via Obsidian vault
globs: "**/*"
---
```

Then append the contents of `skills/secondary-brain/SKILL.md` below the frontmatter.

## Codex

```bash
mkdir -p ~/.codex/skills/secondary-brain
cp -r skills/secondary-brain/* ~/.codex/skills/secondary-brain/
```

## GitHub Copilot

Add this section to `.github/copilot-instructions.md` in your repository:

> ## SecondaryBrain Protocol
> Before starting any task, read `SecondaryBrain/GLOBAL-PROJECT-MEMORY.md` and the relevant project cluster. After changes, update the project nodes and GLOBAL-PROJECT-MEMORY.md.

## Gemini Code Assist

Create `~/.gemini/instruction/secondary-brain.md` with the contents of `skills/secondary-brain/SKILL.md`.

## Any Other Agent

Use the handoff template (`templates/handoff.md`) to transfer context between agents. Copy the filled template and paste it as context before starting work.
