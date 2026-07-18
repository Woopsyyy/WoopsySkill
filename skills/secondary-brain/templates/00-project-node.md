# {{PROJECT_NAME}} — {{NODE_TYPE}}

Hub node for the {{PROJECT_NAME}} system.

## GRAPH METADATA
- cluster: {{CLUSTER_ID}}
- node_type: {{NODE_TYPE}}
- importance_level: {{LEVEL}}
- hub_node: {{IS_HUB}}
- tags: [{{TAGS}}]

- importance_score: {{SCORE}}
- hub_score: {{SCORE}}
- reuse_score: {{SCORE}}
- stability_score: {{SCORE}}
- dependency_weight: {{WEIGHT}}

## Architecture

```mermaid
graph TD
  A[{{PROJECT_NAME}}] --> B[Dependency 1]
  A --> C[Dependency 2]
  B --> D[Sub-module]
  class A internal-link;
```

{{DESCRIPTION}}

## Sub-nodes

- [[node-1]] — description
- [[node-2]] — description

## Build / Deploy

{{BUILD_NOTES}}

## Docs

{{DOCS_NOTES}}
