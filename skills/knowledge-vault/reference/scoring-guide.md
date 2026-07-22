# Node Importance Scoring Guide

Each node in the Knowledge Vault carries five scores that determine its role in the graph. Scores are 0.0–1.0 (float).

## Score Definitions

### importance_score (0.0–1.0)
How critical this node is to the project. Analogous to PageRank.

| Range | Meaning |
|---|---|
| 0.00–0.14 | Low value — candidate for pruning |
| 0.15–0.39 | Supporting node — referenced occasionally |
| 0.40–0.69 | Important node — core to a subsystem |
| 0.70–0.89 | Hub node — central to the project |
| 0.90–1.00 | Critical node — project-defining |

**Formula:** `inbound_links_weight + recency_weight + content_size_weight`

### hub_score (0.0–1.0)
How many other nodes connect through this one. High hub_score = many outbound edges.

### reuse_score (0.0–1.0)
How often this node's patterns are referenced across projects. High = extracted to `Ai - skills/` or frequently linked.

### stability_score (0.0–1.0)
How stable the node's content is. High = rarely changed, well-established. Low = in active development, likely to change.

### dependency_weight (0.0–1.0)
How many things break if this node changes. High = many downstream dependents.

## When to Recalculate

- After any deep-mode change (run step 4 of the pipeline)
- After adding a new node
- After pruning/archiving a node
- When `GLOBAL-PROJECT-MEMORY.md` is updated

## Pruning Threshold

A node is **dead** when ALL three conditions are met:
1. `importance_score < 0.15`
2. No inbound `[[links]]` from other nodes
3. Not modified or referenced in the last 30 days

Action: mark deprecated → archive in GLOBAL-PROJECT-MEMORY.md Deprecated Nodes section → remove from active graph.

## Example

```yaml
## GRAPH METADATA
- cluster: himawari
- node_type: system-hub
- importance_level: critical
- hub_node: true
- tags: [minecraft, discord, supabase]

- importance_score: 0.92
- hub_score: 0.85
- reuse_score: 0.30
- stability_score: 0.75
- dependency_weight: 0.90
```
