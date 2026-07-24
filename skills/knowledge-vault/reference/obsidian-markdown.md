# Native Obsidian Markdown Guide

BrainDead writes plain Markdown that Obsidian understands. Use this guide directly; no additional skill is required.

## Links and embeds

| Syntax | Use |
|---|---|
| `[[Note Name]]` | Link to a note |
| `[[Note Name|Display Text]]` | Link with custom text |
| `[[Note Name#Heading]]` | Link to a heading |
| `[[Note Name#^block-id]]` | Link to a block ID |
| `[[#Heading in same note]]` | Link to a heading in this note |
| `![[Note Name]]` | Embed another note |
| `![[image.png]]` | Embed an attachment |

Use the exact canonical note title in links. Add `^block-id` at the end of a paragraph only when a stable block-level relationship is useful.

## Properties, tags, and aliases

Put machine-readable graph metadata in YAML frontmatter:

```yaml
---
aliases: [Alternative Name]
tags: [architecture, component]
project: example-project
status: active
source_evidence: [Dockerfile, compose.yaml]
---
```

Use short, consistent tags. Keep `source_evidence` relative to the project root so notes remain portable.

## Callouts and Mermaid

```markdown
> [!warning] Evidence changed
> Reconcile linked component nodes before relying on this note.
```

```mermaid
graph TD
  Project[[Example Project]] --> Docker[[Component - Docker]]
  Project --> Api[API service]
```

Every Mermaid edge must have a corresponding wikilink in prose or metadata. Keep one diagram focused on one architecture question and no more than 15 visible nodes.
