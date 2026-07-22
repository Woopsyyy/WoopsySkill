# {{FEATURE_NAME}}

{{ONE_LINE_DESCRIPTION}}

## GRAPH METADATA
- cluster: {{CLUSTER_ID}}
- node_type: feature
- importance_level: {{LEVEL}}
- hub_node: false
- tags: [{{TAGS}}]

- importance_score: {{SCORE}}
- hub_score: {{SCORE}}
- reuse_score: {{SCORE}}
- stability_score: {{SCORE}}
- dependency_weight: {{WEIGHT}}

```mermaid
graph TD
  A[{{FEATURE_NAME}}] --> B[Dependency]
  A --> C[Service]
  class A internal-link;
```

## Behavior

{{BEHAVIOR}}

## Commands / API

{{COMMANDS}}

## Database

{{DB_NOTES}}

## Edge Cases

{{EDGE_CASES}}
