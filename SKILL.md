---
name: brain-dead
description: "Portable permanent project brain. Use for /BrainDead scans and BrainDead question mode."
---

# BrainDead — Portable Permanent Brain

BrainDead maintains a local, indexed Knowledge + Retrieval + Validation memory that any supported AI can load. It uses the native rules in `skills/knowledge-vault/`, including hash-based incremental reconciliation, evidence-backed facts, and a machine-readable dependency graph; it must never install, clone, pull, or request a third-party skill or graph engine.

## Commands

### `/BrainDead`

1. Ask the user for the directory path where they want to save or load their vault. Validate that the directory exists on the host filesystem (supporting Linux, Windows, and WSL path formats). Scan that directory to check if a `Knowledge Vault/` directory already exists; if found, load it and run self-healing before doing anything else (see Vault Self-Healing & Migration in `skills/knowledge-vault/SKILL.md`); if not, create a new one in that directory.
2. Ensure `Knowledge Vault/` contains `_Indexes/`, `_Archive/`, `_Changelog/`, `GLOBAL-PROJECT-MEMORY.md`, and a `Projects/` folder at its root level.
3. Identify the project from the current repository directory name and ensure `Projects/<project>/` exists.
4. Read the global index, project index, project hub, and only nodes connected to the current task.
5. Scan every eligible file in the current project: source, tests, manifests, lockfiles, infrastructure, configuration, CI, scripts, and documentation. Separately list binary/generated/vendor files that cannot be fully analyzed.
6. Review source quality, operational readiness, dependency/configuration hygiene, security signals, and test coverage; inspect `.gitignore` and `.dockerignore` for unsafe or incomplete exclusions.
7. Identify generated/trash-file cleanup candidates (for example stray `*.js.map`, local logs, temporary scripts, and obsolete build output) but ask before deleting or changing any of them.
8. Ask for explicit permission before reading any `.env` file. If permitted, inspect only for hardcoded sensitive values and return a redacted, chat-only report; never print or write secret findings/values to notes, changelogs, documentation, or indexes. Documentation may state only the generic architecture rule that configuration uses environment variables.
9. Reconcile architecture and documentation with source evidence, repair links/indexes, delete dead generated nodes, and update cross-project component relationships.
10. Return the report covering changed architecture, documentation corrections, likely bugs, duplicate/unused features, security/DevOps/quality findings, cleanup candidates, and prioritized recommendations.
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

1. Scan `Knowledge Vault/Projects/<project>/Plans/` for active/unfinished implementation plans (`status: ongoing`). If a specific `plan-path` is provided, load that plan file.
2. **Fast Handoff Resume (`--fast` / default)**:
   - Read ONLY the 6-line `handoff_state` frontmatter block from the active plan file for near-zero token consumption on agent switches.
   - Execute `git diff --stat` (1 lightweight command) to confirm working tree state.
3. **Cross-Agent Halfway Task Inspection & Repair**:
   - Inspect the task specified in `current_task_id` and any task marked `- [/] ongoing` or left halfway due to token exhaustion or mid-task agent switches.
   - Re-check codebase evidence (source files, targeted line ranges, tests) to verify partial implementation.
   - If a task was left halfway implemented or broken, complete the implementation, run verification tests, and update its status to `- [x] finish`.
4. Resume sequential task execution, updating `handoff_state` and task checkboxes (`finish`, `ongoing`, `pending`) in the plan `.md` file immediately as each task completes, ensuring the implementation plan reaches 100% completion.



### `/BrainDead <question>`

1. Look for a matching answer in `<project-root>/MemoryVault/`.
2. On a hit, return the stored detailed answer, sources, and related nodes.
3. On a miss, search the project and global indexes, inspect only the relevant code and notes, then answer.
4. Save a readable, filesystem-safe question-named Markdown cache entry and a linked permanent Q&A node; refresh affected indexes and relationships.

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

