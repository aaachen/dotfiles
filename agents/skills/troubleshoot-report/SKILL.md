---
name: troubleshoot-report
description: Write an investigation/troubleshooting report as an Obsidian note in the user's vault. Trigger when the user asks to document, write up, or take notes on an incident, outage, debugging session, or investigation — e.g. "write a note about this incident", "document this in my vault", "add this to my runbook". The user reads these to learn how the investigation was reasoned, not just what was concluded.
---

# Troubleshoot / incident report

The reader is the user weeks later, cold. They want two things at once: a narrative they can follow top-to-bottom without re-deriving anything, and the underlying reasoning trace — commands run, evidence found, theories killed — because **they are using these reports to learn how to investigate**. Never sacrifice one for the other: narrative in the prose, evidence in collapsed callouts and a dedicated reasoning section.

## Where it goes

- Follow the vault's own conventions for folders, indexes and frontmatter if a rule or `AGENTS.md` describes them.
- Before writing, **read 1–2 sibling notes** in the target folder to match conventions (frontmatter, tags, filename). If the vault keeps an index of incidents, add the new note to it.
- Link liberally to existing notes (setup notes, prior incident notes). A related prior incident is load-bearing context — link it and say *what* it contributes in one clause.

## Structure

1. **Executive Summary** — lead with the outcome. First paragraph: what happened, blast radius, current status. Then short labeled paragraphs: **Ruled out** (with the evidence class for each ruling, one clause each), **Where the evidence points**, and if the incidents aren't uniform, an enumerated list distinguishing them. Bold the load-bearing phrases so the note skims well.
2. **Timeline** — a table with verified timestamps, one row per event, and an **Evidence column** citing what pins each row (which log, which line). Add a "reading note" paragraph for any systematic bias in the data (e.g. "hard cuts lose the journal's final unsynced entries, so last-logged-line understates time-of-death").
3. **Theory-testing log** — see below. This is the learning payload.
4. **Next steps — optional, and match the user's intent.** Default mode is *documentation*: the user wants to know what happened and what the likely cause is, nothing more. In that mode, include at most a few **high-level investigative angles** as plain bullets (or omit the section entirely if there's nothing worth recording) — and do **not** assume the user will remediate; they may have separate plans (migration, decommissioning) that make fix-tracking moot. Only when the user says they want to work the problem alongside AI and track progress does this become a `- [ ]` checkbox list with granular actions and "**Q for self:**" items; in that mode mark resolved items `- [x]` with the resolution inline rather than deleting them. When unsure which mode applies, ask — don't default to the task list.
5. **Related** — wiki-links with a clause on what each contributes.

## The theory-testing log

Chronological, one numbered entry per theory. Each entry carries four parts:

1. **The theory**, stated so it's falsifiable — including its *precondition* ("this model requires a VM stop to have occurred").
2. **The test** — the actual command run.
3. **The sign** — the specific output that decided it, quoted. Not "checked the logs, nothing there" but *what absence or presence discriminates*: "`amdgpu`'s hang-recovery path is chatty (`job timeout`, `GPU reset begin/succeeded`); zero such lines in the full guest journal for the fatal boot argues against it." Say what the output *would have looked like* in the world where the theory was true.
4. **The verdict**, with calibrated status: **confirmed** / **plausible but unsupported** / **rejected** — and rejected-why.

**Keep wrong turns in the record, labeled as such.** If a theory was adopted and later corrected ("initially reused the prior note's model verbatim — wrong, its precondition didn't hold here"), the correction *is* the lesson; don't sand it off into a clean story that pretends the right answer was obvious. Same for facts that changed under verification ("three freezes in a week" → "three freezes in 48 h, none before") — state the before, the after, and what check caught it.

## Evidence placement: callout vs. section

Two modes — choose per piece of evidence, by what serves the narrative:

- **Supporting evidence for a claim made inline** → collapsed callout immediately after the claim, so the prose flows for a skimming reader and the proof is one click away:

  ```markdown
  > [!gpt]- Investigation: no in-guest GPU reset fired
  > ```
  > ssh myhost "journalctl -b -1 --no-pager | grep -icE 'amdgpu.*(reset|timeout|hang)|GPU reset'"
  > 0
  > ```
  > amdgpu's hang-detection is chatty when it fires; a count of 0 across the
  > full journal (not just -k) is the sign this path never ran.
  ```

  `[!gpt]-` is the vault's convention for AI-authored analysis (the trailing `-` makes it collapsed); `[!NOTE]-` for neutral reference material. Use them, don't invent new callout types.

- **The reasoning journey itself** → the Theory-testing log section, in the open (not collapsed). When the story *is* "what I believed, how I tested it, how I was wrong," burying it in a callout defeats the note's purpose.

Rule of thumb: if deleting the block would leave the narrative intact → callout. If deleting it would leave conclusions unexplained → section.

## Verification before writing

- Cross-check timestamps from **independent sources** when available (host journal vs. guest journal, `last -x` vs. `journalctl --list-boots`) and reconcile disagreements in the note rather than picking one silently.
- Re-read the raw final log lines of every fatal window yourself — don't trust an earlier grep's summary. (A `qmshutdown` hiding in "routine noise" changed an entire investigation once.)
- Every "ruled out" needs its evidence named. Every "points to" needs its status calibrated. If in-band evidence is exhausted, say so explicitly and name the out-of-band next step (netconsole, serial console) instead of speculating further.

## Voice

Complete sentences, technical terms spelled out on first use, mechanisms explained from zero when they're load-bearing (the prior notes' "Background: what actually happens here" sections are the model). Confidence language must match the evidence: "provably", "consistent with", "the only account on the table" are three different claims — use the right one.
