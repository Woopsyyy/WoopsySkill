# Retrieval and Validation Model

## File inventory

Run `scripts/reconcile_inventory.py` before a scan or a source-backed answer. The inventory is a JSON record of eligible files and SHA-256 fingerprints. It preserves a file's linked fact/component IDs across runs.

Treat a file as unchanged only when its stored and current SHA-256 values match. Inspect all new and changed files; process removals as invalidations. Never hash or read `.env`, credentials, private keys, dependency/vendor directories, generated outputs, or binary files by default.

## Dependency graph

Store `Validation/dependency-graph.json` in this shape:

```json
{
  "schema_version": 1,
  "updated_at": "2026-07-25T00:00:00Z",
  "nodes": {
    "component:InventoryService": {
      "type": "component",
      "status": "verified",
      "source_files": ["src/services/inventory.ts"]
    }
  },
  "dependencies": {
    "component:ShopService": [
      {
        "target": "component:InventoryService",
        "relation": "depends-on",
        "status": "verified",
        "source_files": ["src/services/shop.ts"]
      }
    ]
  }
}
```

Use stable IDs: `component:`, `fact:FACT-`, `question:`, and `cache:`. Add an edge only with listed source evidence. Traverse outgoing dependencies to discover required context and reverse dependencies to identify what a changed component can invalidate.

## Invalidation index

Store `Validation/invalidation-index.json` as a source path to dependent records map:

```json
{
  "schema_version": 1,
  "src/services/inventory.ts": {
    "facts": ["FACT-0142"],
    "components": ["component:InventoryService"],
    "questions": ["question:inventory-ownership"],
    "caches": ["cache:how-inventory-works"]
  }
}
```

On a changed or removed path, mark every linked fact and answer `needs_revalidation: true`, then recursively revalidate reverse graph dependents. Clear that flag only after checking current evidence and hashes.

## Facts and plans

Facts describe the present or recorded history. Plans describe intended future work. Never place speculative design in a fact and never let a plan update a fact. Use `verified`, `inferred`, `assumed`, or `deprecated` status and state uncertainty in the fact body.
