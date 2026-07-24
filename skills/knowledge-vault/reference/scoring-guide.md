# Native Graph Scoring

- `importance_score`: normalized inbound links plus source-evidence breadth.
- `hub_score`: normalized outbound links plus cross-project connections.
- `dependency_weight`: normalized count of active nodes that depend on this node.

Recalculate only affected nodes after reconciliation. Scores guide prioritization; source evidence and valid references determine whether a generated node remains active.
