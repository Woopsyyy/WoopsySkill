#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VAULT_PATH=""
SKIP_AGENT_DETECT=false

for arg in "$@"; do
  case "$arg" in
    --vault-path=*) VAULT_PATH="${arg#*=}" ;;
    --skip-agent-detect) SKIP_AGENT_DETECT=true ;;
  esac
done

is_wsl=false
grep -qi microsoft /proc/version 2>/dev/null && is_wsl=true

find_vault() {
  if [[ -n "$VAULT_PATH" ]]; then printf '%s\n' "$VAULT_PATH"; return; fi
  local candidate
  for candidate in "$HOME/Documents/Obsidian Vault" "$HOME/Obsidian" "$HOME/Documents/Obsidian" "$HOME/Documents/Vault"; do
    [[ -d "$candidate/Knowledge Vault" ]] && { printf '%s\n' "$candidate"; return; }
  done
  printf '%s\n' "$HOME/Documents/Obsidian Vault"
}

VAULT_PATH="$(find_vault)"
mkdir -p "$VAULT_PATH/.obsidian" "$VAULT_PATH/Knowledge Vault/SecondaryBrain/_Indexes" "$VAULT_PATH/Knowledge Vault/SecondaryBrain/_Archive"

GLOBAL="$VAULT_PATH/Knowledge Vault/SecondaryBrain/GLOBAL-PROJECT-MEMORY.md"
if [[ ! -f "$GLOBAL" ]]; then
  printf '# GLOBAL PROJECT MEMORY\n\n## Projects\n\n## Shared Components\n\n## Cross-Project Relationships\n\n## Graph Health\n' > "$GLOBAL"
fi

for index in global-index.md components-index.md projects-index.md; do
  index_path="$VAULT_PATH/Knowledge Vault/SecondaryBrain/_Indexes/$index"
  [[ -f "$index_path" ]] || printf '# %s\n' "${index%.md}" > "$index_path"
done

mkdir -p "$SCRIPT_DIR/skills/knowledge-vault"
cat > "$SCRIPT_DIR/skills/knowledge-vault/brain-config.json" <<EOF
{
  "vaultPath": "$VAULT_PATH",
  "repoRoot": "$SCRIPT_DIR",
  "environment": "$(uname -s)",
  "installedAt": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF

install_skill() {
  local target="$1"
  mkdir -p "$target/reference" "$target/templates"
  cp "$SCRIPT_DIR/skills/knowledge-vault/SKILL.md" "$target/SKILL.md"
  cp "$SCRIPT_DIR/skills/knowledge-vault/reference/"* "$target/reference/"
  cp "$SCRIPT_DIR/skills/knowledge-vault/templates/"* "$target/templates/"
}

if [[ "$SKIP_AGENT_DETECT" == false ]]; then
  [[ -d "$HOME/.claude" ]] && install_skill "$HOME/.claude/skills/knowledge-vault"
  [[ -d "$HOME/.codex" ]] && install_skill "$HOME/.codex/skills/knowledge-vault"
  [[ -d "$HOME/.config/opencode" ]] && install_skill "$HOME/.config/opencode/skills/knowledge-vault"
  if [[ -d "$HOME/.cursor" ]]; then
    mkdir -p "$HOME/.cursor/rules"
    {
      printf '%s\n' '---' 'description: "BrainDead portable knowledge vault"' 'globs: "**/*"' '---' ''
      cat "$SCRIPT_DIR/skills/knowledge-vault/SKILL.md"
    } > "$HOME/.cursor/rules/knowledge-vault.mdc"
  fi
fi

printf 'BrainDead installed. Vault: %s\n' "$VAULT_PATH"
