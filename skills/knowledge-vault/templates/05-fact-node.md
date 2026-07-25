---
id: FACT-{{FACT_NUMBER}}
type: {{FACT_TYPE}}
project: {{PROJECT_NAME}}
component: {{COMPONENT_NAME}}
status: {{STATUS}}
confidence: {{CONFIDENCE}}
last_verified: {{DATE}}
source_files: [{{SOURCE_FILES}}]
source_hashes:
  {{SOURCE_PATH}}: {{SHA256}}
depends_on: [{{DEPENDENT_FACT_IDS}}]
cross_project_links: [{{CROSS_PROJECT_FACT_IDS}}]
invalidated_by: [{{INVALIDATING_FILES}}]
needs_revalidation: false
---

# {{FACT_TITLE}}

> Belongs to: [[{{COMPONENT_NAME}}]] → [[{{PROJECT_NAME}}]]

{{FACT_STATEMENT}}

## Evidence

- `{{SOURCE_PATH}}` — {{EVIDENCE_SUMMARY}}

## Uncertainty

{{UNCERTAINTY_OR_NONE}}

## Related Facts

{{RELATED_FACTS}}

## Cross-Project Support

{{CROSS_PROJECT_FACTS_OR_NONE}}
