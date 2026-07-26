---
name: brain-dead
description: "Portable permanent project brain. Use for /BrainDead scans and BrainDead question mode."
---

# BrainDead — Portable Permanent Brain

BrainDead maintains a local, indexed Knowledge + Retrieval + Validation memory that any supported AI can load. It uses the native rules in `skills/knowledge-vault/`, including hash-based incremental reconciliation, evidence-backed facts, and a machine-readable dependency graph.

Graphify is BrainDead's built-in secondary mapping engine. Its Python scripts live at `Knowledge Vault/Graphify/` (bundled in the vault — no global pip install). Graphify runs automatically at the start of every `/BrainDead` scan: it builds a structural + semantic knowledge graph of the project, then migrates its output into the vault. The result is a dual-layer memory: BrainDead's evidence-backed fact/component graph enriched by Graphify's cross-file relationship graph.

## Commands

### `/BrainDead`

#### Step 0 — Graphify Bootstrap & Pre-Scan (automatic, runs before all other steps)

0. **Graphify Engine Setup**:
   - Check for `Knowledge Vault/Graphify/` directory. If it is absent or any core script is missing (`detect.py`, `extract.py`, `analyze.py`, `build.py`, `cache.py`, `cluster.py`, `report.py`, `ingest.py`, `validate.py`, `__init__.py`), download only the `graphify/` Python package folder from `https://github.com/Graphify-Labs/graphify` into `Knowledge Vault/Graphify/`. This is a one-time bootstrap; subsequent runs skip the download.
   - Never create a `graphify-out/` folder in the project root. Never install graphify globally via pip. All Graphify scripts are called by injecting `Knowledge Vault/Graphify/` into `sys.path` at runtime.
   - Set `GRAPHIFY_ROOT = <vault>/Graphify` and `GRAPHIFY_TMP = <vault>/.graphify-tmp/<project>/`. Create `.graphify-tmp/<project>/cache/` if absent.

0. **Graphify Knowledge Graph Construction**:
   - Run `detect`: `python3 -c "import sys; sys.path.insert(0, GRAPHIFY_ROOT); from graphify.detect import detect; ..."` on the project root.
   - Print a clean corpus summary (file counts by type: code, docs, papers, images). Do not print raw JSON.
   - Run the full extraction pipeline (AST structural + parallel semantic subagents). Pass `--no-viz` to skip HTML output (visualization is handled by Obsidian's graph view).
   - Cache dir: `GRAPHIFY_TMP/cache/` — persists across runs so only changed files are re-extracted.
   - **If Graphify fails at any point**: print `⚠ Graphify pre-scan failed: <reason>. Continuing with native BrainDead scan.` and proceed to step 1. Graphify is a pre-step, not a hard dependency.

0. **Migrate Graphify Output into Vault** (via `skills/knowledge-vault/scripts/merge_graphify.py`):
   - `graph.json` nodes/edges → merged into `Projects/<project>/Validation/dependency-graph.json` with `"graphify_source": true` tagged on all Graphify-sourced edges. BrainDead-native nodes always win on deduplication conflicts.
   - `GRAPH_REPORT.md` → copied to `Projects/<project>/Graph/GRAPH_REPORT.md`.
   - `obsidian/` notes → merged into `Projects/<project>/Components/` (skip if a Component with the same name already exists).
   - Clean `GRAPHIFY_TMP/` after migration (preserve `cache/` subdirectory for incremental re-runs).
   - Print: `✓ Graphify: +N nodes, +M edges merged into vault (K skipped as duplicates)`.

#### Steps 1–15 — Native BrainDead Scan (unchanged, runs after Graphify)

1. Ask the user for the directory path where they want to save or load their vault. Validate that the directory exists on the host filesystem (supporting Linux, Windows, and WSL path formats). Scan that directory to check if a `Knowledge Vault/` directory already exists; if found, load it and run self-healing before doing anything else (see Vault Self-Healing & Migration in `skills/knowledge-vault/SKILL.md`); if not, create a new one in that directory.
2. Ensure `Knowledge Vault/` contains `_Indexes/`, `_Archive/`, `_Changelog/`, `GLOBAL-PROJECT-MEMORY.md`, and a `Projects/` folder at its root level.
3. Identify the project from the current repository directory name and ensure `Projects/<project>/` exists.
4. Read the global index, project index, project hub, and only nodes connected to the current task.
5. Scan every eligible file in the current project: source, tests, manifests, lockfiles, infrastructure, configuration, CI, scripts, and documentation. Separately list binary/generated/vendor files that cannot be fully analyzed.
6. Review source quality, operational readiness, dependency/configuration hygiene, security signals, and test coverage; inspect `.gitignore` and `.dockerignore` for unsafe or incomplete exclusions.
7. Identify generated/trash-file cleanup candidates (for example stray `*.js.map`, local logs, temporary scripts, and obsolete build output) but ask before deleting or changing any of them.
8. Ask for explicit permission before reading any `.env` file. If permitted, inspect only for hardcoded sensitive values and return a redacted, chat-only report; never print or write secret findings/values to notes, changelogs, documentation, or indexes. Documentation may state only the generic architecture rule that configuration uses environment variables.
9. Reconcile architecture and documentation with source evidence, repair links/indexes, delete dead generated nodes, and update cross-project component relationships. **Cross-reference Graphify-sourced edges in `dependency-graph.json`** — revalidate them against current source hashes the same way native BrainDead nodes are revalidated.
10. Return the **Full Unified Report** covering:
    - Graphify graph summary (god nodes, surprising cross-file connections, community clusters from `GRAPH_REPORT.md`)
    - Changed architecture and documentation corrections
    - Likely bugs, duplicate/unused features
    - Security/DevOps/quality findings and cleanup candidates
    - Prioritized recommendations with file references for every finding
11. **Interactive Planning Mode**: If an implementation plan is to be generated:
    - Ask multiple detailed questions and suggestions regarding implementation best practices, component replacements, file placements, and duplicate function removals.
    - Draft a phase-by-phase, task-by-task implementation plan.
    - Prompt the user with options: `[1] Yes - implement it` and `[2] Add custom opinion/feedback`.
    - If the user provides feedback/opinions, investigate the referenced code/features to check if already done or requiring updates, modify the plan draft, and repeat the approval prompt until the user selects `Yes - implement it`.
12. **Persistent Task Execution, Immediate Tracking & Handoff State**:
    - Once approved, write the plan to `Knowledge Vault/Projects/<project>/Plans/plan-<timestamp>.md`.
    - Include top-level `handoff_state` frontmatter metadata for instant, token-efficient agent jumps:
      ```yaml
      handoff_state:
        current_phase: 1
        current_task_id: "Task 1"
        current_step: "Step 1: Write failing test"
        active_files: ["src/services/inventory.ts:45-70"]
        last_verified_command: "pytest tests/test_inventory.py::test_stock -v"
      ```
    - Format every task with explicit status indicators: `- [x] finish: Task description`, `- [/] ongoing: Task description`, `- [ ] pending: Task description`.
    - **Immediate Per-Task Persistence**: As each task is started, set its status to `- [/] ongoing` and update `handoff_state`. Immediately upon completing each task step, edit the plan `.md` file to update its state to `- [x] finish`.
13. **Targeted Line-Range Viewing & 3-Bullet Execution Output**:
    - **Token Optimization**: When inspecting code during execution, inspect ONLY explicit line ranges (e.g. `path/to/file.ts:25-50`) using targeted view tools rather than reading full files into context.
    - **3-Bullet Execution Output**: Keep task progress updates strictly concise to avoid conversational token bloat:
      - `- **Status**: [x] finish Task N | [/] ongoing Task N+1`
      - `- **Plan Edit**: Updated plan markdown`
      - `- **Action**: Current step execution command / status`
14. **Phase Completion Reporting**:
    - After completing a phase, present a detailed Phase Completion Report listing finished tasks, fixed bugs, and resolved duplication.
    - Ask user confirmation before advancing to the next phase.
15. **Archive & 7-Day Auto-Cleanup**:
    - Upon total completion of all phases, output the final report and transfer the plan `.md` file to `Knowledge Vault/_Archive/`.
    - Attach frontmatter metadata: `archived_at: <ISO-timestamp>` and `expiration_date: <ISO-timestamp + 7 days>`.
    - During vault self-healing scans, automatically purge any archived plan `.md` file whose expiration date has passed (older than 7 days).

### `/BrainDead continue [--fast] [plan-path]`

#### Step 0 — Plan Status Scan (always runs first, before resuming anything)

1. **Scan all plan files** in `Knowledge Vault/Projects/<project>/Plans/`. For every `.md` file found, read its frontmatter and task checkboxes to determine its state:
   - **`finished`** — all tasks are `- [x] finish` and `handoff_state.current_phase` is the last phase.
   - **`ongoing`** — one or more tasks are `- [/] ongoing` or `- [ ] pending`.
   - **`not started`** — plan file exists but no tasks have been touched yet.

2. **Print a Plan Status Dashboard** before doing anything else:

   ```
   ╔══════════════════════════════════════════════════════╗
   ║        BrainDead — Plan Status Dashboard             ║
   ╠══════════════════════════════════════════════════════╣
   ║  Project: <project>                                  ║
   ╠════════════════════════════╦════════════╦════════════╣
   ║  Plan                      ║  Status    ║  Progress  ║
   ╠════════════════════════════╬════════════╬════════════╣
   ║  plan-2026-07-25T10:00.md  ║  ✅ Done   ║  6/6 tasks ║
   ║  plan-2026-07-26T08:30.md  ║  🔄 Ongoing║  3/8 tasks ║
   ║  plan-2026-07-26T14:00.md  ║  ⏳ Waiting║  0/5 tasks ║
   ╚════════════════════════════╩════════════╩════════════╝
   ```

   - `✅ Done` — plan is fully complete (archived or eligible to archive).
   - `🔄 Ongoing` — has tasks in `ongoing` or `pending` state; show `done/total` task count.
   - `⏳ Waiting` — plan exists but no tasks started.
   - If no plans exist at all: print `No plans found for <project>. Run /BrainDead to generate one.` and stop.

3. **Ask the user to choose**:

   ```
   Which plan do you want to continue?
   [1] plan-2026-07-26T08:30.md  (🔄 Ongoing — 3/8 tasks done)
   [2] plan-2026-07-26T14:00.md  (⏳ Waiting — not started)
   [3] Cancel — do nothing
   ```

   - If only one `ongoing` plan exists, pre-select it and ask: `Continue plan-2026-07-26T08:30.md (3/8 tasks done)? [Y/n]`
   - If the user selects a `finished` plan, respond: `That plan is already complete. Nothing to resume.`
   - If the user selects `Cancel` or says no, stop — do not touch any code or plan file.
   - Only proceed to the steps below after the user explicitly confirms.

---

#### Step 1 — Load & Resume Selected Plan

4. Load the chosen plan. If a specific `plan-path` was provided on the command line, skip the dashboard and load that file directly (but still print its current status summary).
5. **Fast Handoff Resume (`--fast` / default)**:
   - Read ONLY the 6-line `handoff_state` frontmatter block from the active plan file for near-zero token consumption on agent switches.
   - Execute `git diff --stat` (1 lightweight command) to confirm working tree state.
6. **Cross-Agent Halfway Task Inspection & Repair**:
   - Inspect the task specified in `current_task_id` and any task marked `- [/] ongoing` or left halfway due to token exhaustion or mid-task agent switches.
   - Re-check codebase evidence (source files, targeted line ranges, tests) to verify partial implementation.
   - If a task was left halfway implemented or broken, complete the implementation, run verification tests, and update its status to `- [x] finish`.
7. Resume sequential task execution, updating `handoff_state` and task checkboxes (`finish`, `ongoing`, `pending`) in the plan `.md` file immediately as each task completes, ensuring the implementation plan reaches 100% completion.

---

#### Step 2 — Completion Report & Full Cleanup (runs automatically when all tasks are `[x] finish`)

8. **Detect completion**: After each task update, check whether every task in the plan file is marked `- [x] finish`. When true, trigger this step immediately — do not wait for a manual command.

9. **Output the Full Completion Report** to chat:

   ```
   ╔══════════════════════════════════════════════════════════╗
   ║         BrainDead — Plan Complete ✅                     ║
   ╠══════════════════════════════════════════════════════════╣
   ║  Plan: plan-2026-07-26T08:30.md                         ║
   ║  Project: <project>                                      ║
   ║  Completed: <ISO timestamp>                              ║
   ╠══════════════════════════════════════════════════════════╣
   ║  Tasks completed:  8/8                                   ║
   ║  Phases completed: 3/3                                   ║
   ╚══════════════════════════════════════════════════════════╝
   ```

   The report body must include:
   - **All phases** and their completed tasks, listed with evidence paths
   - **Bugs fixed** — each finding with the file path and line range where it was resolved
   - **Duplication removed** — what was merged/deleted and why
   - **Files created / modified / deleted** — full path list
   - **Verification results** — test command run + outcome (pass/fail counts)
   - **Open items** — anything that could not be completed; reasons and recommended next steps

10. **Two-location cleanup** — immediately after the report is printed, apply different rules depending on where the plan file lives:

    **A — Project root `.superpowers/ssd/` (permanent delete)**
    - Permanently delete the plan `.md` file and any associated task files from `.superpowers/ssd/` in the project root.
    - This folder is working scratch space — once a plan is done, the files serve no further purpose and are removed outright.
    - Print: `🗑 Deleted from project root: .superpowers/ssd/<plan-file>.md — working copy removed.`

    **B — Memory Vault `Knowledge Vault/Projects/<project>/Plans/` (archive for manual review)**
    - Move the vault copy of the plan `.md` to `Knowledge Vault/_Archive/` — **do not delete it automatically**.
    - Add frontmatter to the archived file: `archived_at: <ISO timestamp>` and `status: completed`.
    - The user can review and manually delete it at their convenience; vault self-healing will purge it after 7 days if left untouched.
    - Remove the plan's entry from `Projects/<project>/Index.md` (Plans section) and from `_Indexes/global-index.md`.
    - Log in `_Changelog/`: plan filename, completion timestamp, total tasks completed, reason: `Plan fully executed — moved to _Archive/ for manual review`.
    - Print: `📦 Archived in vault: _Archive/<plan-file>.md — awaiting manual deletion (auto-purge in 7 days).`

11. **No orphan task files**: If any per-task scratch files or intermediate notes were written to `Evidence/` or `Questions/` solely to support this plan (tagged `plan_ref: <plan-filename>` in frontmatter), delete them as well. Never delete user-authored notes, Fact nodes, Component nodes, or any vault content that has active references beyond this plan.



### `/BrainDead <question>`

1. **Dual-Layer Retrieval**:
   - **Layer 1 — BrainDead vault cache**: Check `MemoryVault/` for a cached answer. Validate the cache hit against current source hashes in `invalidation-index.json`. If the cache is valid and all linked facts are `verified` or `inferred` (not `needs_revalidation`), use it as the base answer.
   - **Layer 2 — Graphify graph traversal**: Load `dependency-graph.json` (which contains Graphify-sourced edges). Execute a graph traversal (BFS for broad context, DFS to trace a specific path) starting from nodes most semantically related to the question. Pull in any Graphify-sourced nodes and edges relevant to the query. Cross-reference with `GRAPH_REPORT.md` to surface any surprising connections relevant to the question.
2. On a full cache hit (both layers confirm): return the stored answer enriched with any new Graphify connections found.
3. On a cache miss or invalidation: inspect only the changed source files and the dependency/fact closure needed to answer accurately. Use Graphify-sourced edges to discover related components that native BrainDead traversal alone might miss.
4. **Full Evidence-Backed Answer Report** — always return:
   - The direct answer with confidence level (`verified` / `inferred` / `assumed`)
   - Supporting fact IDs (`FACT-XXX`) with source file paths and line ranges
   - A list of all files that evidence the answer (formatted as `path/to/file.ts:L45-L70`)
   - A focused Mermaid diagram showing the `Project → Component → Fact` path relevant to the answer
   - Any Graphify-discovered cross-file connections that strengthen or qualify the answer
   - Clearly marked portions that are inferred or assumed rather than verified
5. Save answer to `MemoryVault/<safe-question>.md` and `Projects/<project>/Questions/<safe-question>.md` with: exact question, full answer, fact IDs, source files + hashes, related nodes, Graphify edges used, and validation state.
6. Refresh `_Indexes/global-index.md`, `_Indexes/projects-index.md`, and any directly affected dependency graph relationships.

## Required Behavior

- Use native Obsidian-flavored Markdown rules from `reference/obsidian-markdown.md`.
- Treat source files, configuration, infrastructure, tests, and documentation as architecture evidence.
- Every active relationship has a `[[wikilink]]`, index record, and focused Mermaid edge.
- Nest all project directories under `Projects/<project>/` at the root of `Knowledge Vault/`. Move `_Indexes/`, `_Archive/`, `_Changelog/`, and `GLOBAL-PROJECT-MEMORY.md` directly under the `Knowledge Vault/` root (no `SecondaryBrain/` folder). Ensure implementation plans reside in `Projects/<project>/Plans/`.
- Connect Fact nodes to their owning Component node, and connect the Component node to the Project node (establishing `Project -> Component -> Fact` hierarchy). Do not connect Facts directly to the Project node.
- For multiple projects, establish a central vault node (e.g. `Knowledge Vault`) connected to each project node. Connect project nodes to each other when they share integrations/dependencies, and link Fact nodes between different projects to support each other (e.g., Project A's Fact 1 linked to Project B's Fact 2).
- Reconciliation is evidence-based: create/update nodes for present components; remove relationships and delete generated nodes that no longer have source evidence or valid active references.
- Vault self-healing automatically purges files in `_Archive/` older than 7 days (based on `expiration_date` or file modification time).
- Keep the global vault compact through indexes and selective traversal; do not load every note merely because the vault is large.
- **Graphify co-existence rules**:
  - Graphify scripts live exclusively at `Knowledge Vault/Graphify/` — never installed globally, never written to the project working tree.
  - `Knowledge Vault/.graphify-tmp/` is the only temp/cache directory; it is excluded from vault indexing, Obsidian sync, and self-healing cleanup.
  - `graphify-out/` must never appear in the project root. If it exists, it was created by error — flag it for deletion.
  - Graphify-sourced nodes and edges carry `"graphify_source": true` in `dependency-graph.json` and are subject to the same hash-based revalidation as native BrainDead facts.
  - `Knowledge Vault/Graphify/` Python scripts are tooling — never index them as vault nodes, Components, or Facts.

