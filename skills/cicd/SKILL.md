---
name: cicd
description: "CI/CD pipeline: ensures vault + skills installed, runs quality gates, enforces branch rules, offers push flow with changelog gate."
argument-hint: "[pipeline|setup|push|workflows]"
---

# CI/CD Pipeline — `/BrainDead cdci`

Full automation pipeline. Ensures infrastructure is in place before any code goes out.

## `pipeline` — Full Pipeline (default for /BrainDead cdci)

Execute in order:

### Step 1: Update Dependencies

```bash
cd skills/obsidian && git pull --ff-only 2>/dev/null
cd skills/graphify && git pull --ff-only 2>/dev/null
```

If either is missing, clone:
```bash
git clone --depth 1 https://github.com/kepano/obsidian-skills.git skills/obsidian
git clone --depth 1 https://github.com/Graphify-Labs/graphify.git skills/graphify
```

### Step 2: Ensure Vault Connected

Run vault auto-detection (see secondary-brain SKILL.md — Vault Auto-Detection section).

Check `brain-config.json` exists at `skills/secondary-brain/brain-config.json`. If missing or invalid, run the detection flow.

Report vault status.

### Step 3: Install Skills to Current Agent

Ensure the following are registered with the current agent:
- `secondary-brain` (this skill set)
- `obsidian-skills` (obsidian-markdown, obsidian-bases, json-canvas, obsidian-cli, defuddle)
- `graphify` (knowledge graph)

For each missing skill, copy the SKILL.md directory into the agent's skill directory and register it.

### Step 4: Branch Check

```
git branch -a | grep dev
  -> if missing: "Create dev branch first: git checkout -b dev" -> abort

git rev-parse --abbrev-ref HEAD
  -> if "prod"/"main": BLOCK -> "Switch to dev? [Y/n]"
  -> if "dev": continue
  -> if other: warn -> "Continue on current branch? [Y/n]"
```

### Step 5: Remote Check

```
git remote get-url origin
  -> if missing: "No remote configured. Set one up." -> abort
  -> show target URL
```

### Step 6: Quality Gates

```
npm run lint          (skip if not configured)
npm run typecheck     (skip if not configured)
npm test              (skip if not configured)
  -> any failure: block -> "Fix errors before pushing"
```

### Step 7: Changelog Gate

```
Ask: "Did you update _Changelog/YYYY-MM-DD.md?"
  -> No: "Update it first. Document what changed and why." -> abort
  -> Yes: continue
```

### Step 8: Push Flow

```
Check git status --porcelain
  -> clean: "Force empty commit? [y/N]"
  -> dirty: show changed file count

Prompt: "Commit message: "
  -> empty: abort
  -> filled: git add -A && git commit -m "<msg>" && git push origin <branch>

On success: "✓ Pushed to <branch> -> <remote-url>"
On fail: show error with troubleshooting steps
```

## `setup` — Configure CI/CD

To enable the full pipeline:

1. Set up GitHub repository with `dev` as default branch
2. Add repository secrets in GitHub
3. Push the `.github/workflows/` files
4. Create branch protection rules on `prod`

## `push` — Manual Push

Same as steps 4-8 of the pipeline above. Skips dependency check, vault check, and skill install. Use when you already know everything is set up.

## `workflows` — GitHub Actions Anatomy

**dev.yml** (runs on push to `dev`):
- Lint
- Type check
- Test

**prod.yml** (runs on push/PR to `prod`/`main`):
- All dev checks
- Build
- Release

## Branch Strategy

```
dev  <- active development (push here)
  |
prod <- production releases (merge from dev only)
```

- NEVER push directly to `prod` or `main`
- The pipeline blocks this and offers to switch to `dev`
- Merges to `prod` happen through PRs
