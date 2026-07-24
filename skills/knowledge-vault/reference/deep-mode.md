# Native Graph Maintenance

Run a reconciliation when `/BrainDead` starts and after substantial project changes.

1. Inspect current project evidence.
2. Compare it to `Index.md` and stored `source_evidence` fields.
3. Update active component nodes, wikilinks, Mermaid views, and indexes.
4. Repair dangling links and stale index records.
5. Delete only generated nodes that have neither current evidence nor valid active references; append a deletion record to `_Archive/deletions.md`.
6. Recalculate graph counts/scores for affected notes.
7. Update the project overview, timeline, and global indexes.

For cross-project similarity, use evidence-backed shared component nodes. A shared `Component - Docker` node exists only while at least two active projects have Docker evidence.
