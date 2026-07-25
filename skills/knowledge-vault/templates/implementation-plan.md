---
node_type: plan
project: {{PROJECT_NAME}}
status: ongoing # proposed | ongoing | completed
fact_basis: [{{FACT_IDS}}]
created: {{DATE}}
archived_at: null
expiration_date: null
handoff_state:
  current_phase: 1
  current_task_id: "{{CURRENT_TASK_ID}}"
  current_step: "{{CURRENT_STEP}}"
  active_files: [{{ACTIVE_FILES}}]
  last_verified_command: "{{LAST_VERIFIED_COMMAND}}"
---


# {{PROJECT_NAME}} — Implementation Plan

> [!important] Plans track active execution. State indicators: `- [x] finish`, `- [/] ongoing`, `- [ ] pending`.

## Report & Inquiry Basis

{{REPORT_SUMMARY}}

## Global Constraints & Interfaces

- **Architecture**: {{ARCHITECTURE_SUMMARY}}
- **Tech Stack**: {{TECH_STACK}}
- **Global Constraints**: {{GLOBAL_CONSTRAINTS}}

---

## Phase 1 — {{PHASE_1_TITLE}}

### Tasks & Steps
- [x] finish: {{TASK_1_TITLE}}
  - Files: `{{TASK_1_FILES}}`
  - Interfaces: Consumes `{{TASK_1_CONSUMES}}`, Produces `{{TASK_1_PRODUCES}}`
  - Steps: Write test -> Verify fail -> Implement -> Verify pass -> Commit
- [/] ongoing: {{TASK_2_TITLE}}
  - Files: `{{TASK_2_FILES}}`
  - Interfaces: Consumes `{{TASK_2_CONSUMES}}`, Produces `{{TASK_2_PRODUCES}}`
- [ ] pending: {{TASK_3_TITLE}}

### Phase 1 Report
- Status: {{PHASE_1_STATUS}}
- Bugs Fixed: {{PHASE_1_BUGS_FIXED}}
- Duplication Resolved: {{PHASE_1_DUPLICATION_RESOLVED}}

---

## Phase 2 — {{PHASE_2_TITLE}}

### Tasks & Steps
- [ ] pending: {{PHASE_2_TASKS}}

### Phase 2 Report
- Status: pending

---

## Validation & Verification

{{VALIDATION}}

## Implementation Record

- Status: `ongoing`
- Verified fact IDs created after implementation: {{VERIFIED_FACT_IDS}}

