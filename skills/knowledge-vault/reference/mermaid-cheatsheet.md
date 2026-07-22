# Mermaid Diagram Cheatsheet for Graph Nodes

Standard patterns used across Knowledge Vault nodes.

## Basic Node Graph

```mermaid
graph TD
  A[Node Name] --> B[Dependency]
  A --> C[Module]
  B --> D[Skill]
  C --> E[(Database)]
```

## Subgraphs (Clusters)

```mermaid
graph TD
  subgraph Discord
    Bot[[Himawari-Bot]]
  end
  subgraph Minecraft
    Mod[[Himawari-SMP]]
  end
  Bot <-->|"@supabase/sdk"| DB[(Shared DB)]
  Mod <-->|"REST + WS"| DB
```

## Styling

```mermaid
graph TD
  A[Important] --> B[Regular]
  A --> C[External]
  style A fill:#e1f5fe,stroke:#01579b
  style C fill:#fce4ec,stroke:#c62828
  classDef hub fill:#e8f5e9,stroke:#2e7d32
  class A hub
```

## Link to Obsidian Notes

```mermaid
graph TD
  A[This Node] --> B[Node Name]
  class B internal-link;
```

The `internal-link` class makes Mermaid nodes clickable in Obsidian — they link to `Node Name.md`.

## Edge Styles

| Syntax | Meaning |
|---|---|
| `A --> B` | Directed edge |
| `A --- B` | Undirected edge |
| `A -.-> B` | Dotted edge (weak/async relationship) |
| `A ==> B` | Thick edge (strong dependency) |
| `A <--> B` | Bidirectional |
| `A -->\|"label"\| B` | Labeled edge |
| `A --x B` | X head (blocked by) |
| `A --o B` | Circle head (optional dependency) |

## Node Shapes

| Syntax | Shape |
|---|---|
| `A[Text]` | Rectangle |
| `A(Text)` | Rounded rectangle |
| `A((Text))` | Circle |
| `A{Text}` | Diamond (decision) |
| `A>Text]` | Asymmetric (flag) |
| `A[(Text)]` | Cylinder (database) |
| `A[[Text]]` | Obsidian internal link |

## Best Practices

- Keep graphs focused — max 10-15 nodes per diagram. Split large systems into sub-diagrams.
- Use subgraphs for bounded contexts or deployment boundaries.
- Use `internal-link` class for nodes that correspond to actual Obsidian note files.
- Add a title comment above each graph explaining what it shows.
