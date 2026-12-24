---
name: obsidian-notes
description: Style rules for writing/editing the user's Obsidian vault notes (~/Documents/forest/). Trigger whenever adding or revising content in any vault note — planning docs, decision logs, migration checklists — not just full incident writeups.
---

# Obsidian note style

Skimmable because rationale is folded away, not because it's absent.

- State facts/decisions as bare plain text. No bold-as-header, no new `### Section` for one point.
- Anything that's *why* rather than *what to do* — reasoning, exploration, background — goes in a collapsed callout right under the plain-text line: `> [!NOTE]- <optional title>`.
- Mark AI-authored prose with `> [!gpt]-` instead of `[!NOTE]-`, so the user can spot your writing vs. theirs at a glance and fold it without reading.
- Checklists keep *short* operational detail inline (a single command, a one-line specific) — that's payload, not slop.
- A task section is a board view, not a detail page: it should show sequence, phase, and status at a glance. When a task's detail is substantial (multiple commands, a config block, a paragraph of explanation), it does NOT belong inline in the checklist — write it in its own `### heading` (so it's independently foldable in Obsidian's outline) and link the checklist line to it with `[[#Section Name]]`. Group related tasks under a shared bold/`***`-style divider; use indentation for sub-tasks.
- Checkbox states: `[ ]` todo, `[x]` done, `[/]` in progress / partially done / blocked-but-started, `[-]` cancelled. Use `[/]` for "waiting on something" or "half done" — not `[-]`, which means the item was scrapped, not that it's pending.
- Never mark an open action item `[x]` (done) or cross it out as "not needed" based on your own inference about what's optimal — only the user decides an item is unnecessary or resolved differently. If a planned step turns out blocked or its plan changes, reflect that as `[/]` with the real status, and ask rather than assume.
- Don't invent new callout types beyond `[!NOTE]` / `[!gpt]` — match whatever the note already uses.
- When in doubt: flat structure + a folded callout (small aside) or a linked heading (substantial detail) beats inlining it.
