#!/usr/bin/env bash
set -euo pipefail

# BrainDead — WSL/Linux Installer
# Detects vault + agents and installs skills.
# Falls back to install.ps1 via PowerShell if on Windows.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "============================================"
echo "   BrainDead — Installer"
echo "============================================"

# Detect environment
IS_WSL=false
if grep -qi microsoft /proc/version 2>/dev/null; then
  IS_WSL=true
  echo "  Environment: WSL"
else
  echo "  Environment: Linux"
fi

# On WSL, prefer the PowerShell installer if available
if $IS_WSL && command -v powershell.exe &>/dev/null; then
  echo ""
  echo "  WSL detected with PowerShell available."
  echo "  The Windows installer can detect Windows-side agents."

  WIN_SCRIPT=$(wslpath -m "$SCRIPT_DIR/install.ps1" 2>/dev/null || echo "$SCRIPT_DIR/install.ps1")
  exec powershell.exe -ExecutionPolicy Bypass -File "$WIN_SCRIPT" "$@"
fi

# --- Vault detection (Linux) ---
echo ""
echo "=== Phase 1: Vault Detection ==="

VAULT_PATH=""
for arg in "$@"; do
  case "$arg" in
    --vault-path=*) VAULT_PATH="${arg#*=}" ;;
    --vault-path*) VAULT_PATH="$2"; shift ;;
  esac
done

if [ -z "$VAULT_PATH" ]; then
  # Check common locations
  for dir in "$HOME/Documents/Obsidian Vault" "$HOME/Obsidian" "$HOME/Documents/Vault"; do
    if [ -f "$dir/Knowledge Vault/GLOBAL-PROJECT-MEMORY.md" ]; then
      VAULT_PATH="$dir"
      echo "  ✓ Knowledge Vault vault found at: $dir"
      break
    fi
  done
fi

if [ -z "$VAULT_PATH" ]; then
  echo "  ⚠️  No vault detected."
  read -rp "  Enter Obsidian vault path (or leave empty to skip): " input
  if [ -n "$input" ]; then
    VAULT_PATH="$input"
  else
    echo "  Skipping vault setup."
  fi
fi

# --- Agent detection (Linux) ---
echo ""
echo "=== Phase 2: Agent Detection ==="

detect_agent() {
  local name="$1"
  local path="$2"
  if [ -e "$path" ]; then
    echo "  ✓ $name detected"
    return 0
  fi
  return 1
}

AGENTS=""
detect_agent "Claude Code" "$HOME/.claude/settings.json" && AGENTS="$AGENTS claude"
detect_agent "opencode" "$HOME/.config/opencode/opencode.jsonc" && AGENTS="$AGENTS opencode"
detect_agent "Cursor" "$HOME/.cursor" && AGENTS="$AGENTS cursor"
detect_agent "Codex" "$HOME/.codex" && AGENTS="$AGENTS codex"

if [ -z "$AGENTS" ]; then
  echo "  ⚠️  No supported AI agents detected."
  echo "  Install manually — see reference/platform-adapters.md"
fi

# --- Download dependencies ---
echo ""
echo "=== Phase 3: Download Dependencies ==="

download_dep() {
  local name="$1"
  local repo="$2"
  local target="$3"
  if [ -f "$target/SKILL.md" ]; then
    echo "  ✓ $name already downloaded"
    return
  fi
  echo "  Downloading $name..."
  if git clone --depth 1 "$repo" "$target" 2>/dev/null; then
    echo "  ✓ $name downloaded"
  else
    echo "  ⚠️  Failed to download $name"
    echo "    Manually: git clone --depth 1 $repo $target"
  fi
}

download_dep "obsidian-skills" "https://github.com/kepano/obsidian-skills.git" "$SCRIPT_DIR/skills/obsidian"
download_dep "graphify" "https://github.com/Graphify-Labs/graphify.git" "$SCRIPT_DIR/skills/graphify"

# --- Install ---
if [ -n "$VAULT_PATH" ] || [ -n "$AGENTS" ]; then
  echo ""
  echo "=== Phase 4: Install ==="

  SKILL_SRC="$SCRIPT_DIR/skills/knowledge-vault"

  install_dep_skills() {
    local agent_type="$1"
    local target_base="$2"
    for dep_dir in "$SCRIPT_DIR/skills/obsidian" "$SCRIPT_DIR/skills/graphify"; do
      if [ -d "$dep_dir" ]; then
        cp -r "$dep_dir"/* "$target_base/" 2>/dev/null || true
      fi
    done
  }

  for agent in $AGENTS; do
    case "$agent" in
      claude)
        TARGET="$HOME/.claude/skills/knowledge-vault"
        mkdir -p "$TARGET/reference" "$TARGET/templates"
        cp "$SKILL_SRC/SKILL.md" "$TARGET/SKILL.md"
        cp "$SKILL_SRC/reference/"* "$TARGET/reference/" 2>/dev/null || true
        cp "$SKILL_SRC/templates/"* "$TARGET/templates/" 2>/dev/null || true
        echo "  ✓ Installed knowledge-vault to Claude Code"

        install_dep_skills "claude" "$HOME/.claude/skills"

        # Symlink for skills-manager
        mkdir -p "$HOME/.skills-manager/skills/knowledge-vault"
        ln -sf "$TARGET/SKILL.md" "$HOME/.skills-manager/skills/knowledge-vault/SKILL.md" 2>/dev/null || true
        install_dep_skills "claude" "$HOME/.skills-manager/skills"
        ;;
      opencode)
        TARGET="$HOME/.config/opencode/skills/knowledge-vault"
        mkdir -p "$TARGET/reference" "$TARGET/templates"
        cp "$SKILL_SRC/SKILL.md" "$TARGET/SKILL.md"
        cp "$SKILL_SRC/reference/"* "$TARGET/reference/" 2>/dev/null || true
        cp "$SKILL_SRC/templates/"* "$TARGET/templates/" 2>/dev/null || true
        echo "  ✓ Installed knowledge-vault to opencode"
        install_dep_skills "opencode" "$HOME/.config/opencode/skills"
        ;;
      cursor)
        TARGET="$HOME/.cursor/rules"
        mkdir -p "$TARGET"
        CONTENT=$(cat "$SKILL_SRC/SKILL.md")
        cat > "$TARGET/knowledge-vault.mdc" << EOF
---
description: "Knowledge Vault — persistent project memory via Obsidian vault"
globs: "**/*"
---

$CONTENT
EOF
        echo "  ✓ Installed knowledge-vault to Cursor"
        for dep_dir in "$SCRIPT_DIR/skills/obsidian" "$SCRIPT_DIR/skills/graphify"; do
          if [ -d "$dep_dir" ]; then
            for skill_subdir in "$dep_dir"/skills/*/; do
              sname=$(basename "$skill_subdir")
              if [ -f "$skill_subdir/SKILL.md" ]; then
                cat > "$TARGET/${sname}.mdc" << EOF
---
description: "Skill: $sname"
globs: "**/*"
---

$(cat "$skill_subdir/SKILL.md")
EOF
              fi
            done
          fi
        done
        ;;
      codex)
        TARGET="$HOME/.codex/skills/knowledge-vault"
        mkdir -p "$TARGET/reference" "$TARGET/templates"
        cp "$SKILL_SRC/SKILL.md" "$TARGET/SKILL.md"
        cp "$SKILL_SRC/reference/"* "$TARGET/reference/" 2>/dev/null || true
        cp "$SKILL_SRC/templates/"* "$TARGET/templates/" 2>/dev/null || true
        echo "  ✓ Installed knowledge-vault to Codex"
        install_dep_skills "codex" "$HOME/.codex/skills"
        ;;
    esac
  done
fi

# --- Save config ---
if [ -n "$VAULT_PATH" ]; then
  cat > "$SKILL_SRC/brain-config.json" << EOF
{
  "vaultPath": "$VAULT_PATH",
  "repoRoot": "$SCRIPT_DIR",
  "installedAgents": "$AGENTS",
  "environment": "$(uname -s)",
  "installedAt": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF
  echo ""
  echo "  ✓ Config saved"
fi

echo ""
echo "============================================"
echo "   INSTALL COMPLETE"
echo "============================================"
echo ""
echo "Next steps:"
echo "  1. Restart your AI agents"
echo "  2. Try: knowledge-vault:status"
echo "  3. Try: knowledge-vault:handoff"
