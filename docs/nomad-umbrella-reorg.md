# Nomad Umbrella Reorg — Plan & Audit Trail

**Owner:** Dustin Krejci (johnny5x5)
**Date started:** 2026-06-11
**Status:** Planned — not yet executed

This file is the durable record of a GitLab namespace reorganization, written
down on purpose so the plan survives even if a chat session is lost.

---

## Goal

Put all the Nomad pillars under a single top-level **`nomad-umbrella`** group,
while keeping the **government** and the **operating system** as separate,
side-by-side pillars (not one inside the other).

## Decisions made

1. **Government and OS stay separate.** `Nomad-republic` (the government) and
   `NomadOS2` (the operating system) are two different concerns. Neither lives
   inside the other — they sit side by side.
2. **The umbrella is shallow and meaningful.** One top-level group holds the
   pillars directly. **No empty placeholder folders.** Depth gets added later
   only when a level has a real meaning.
3. **Scope = the five Nomad pillars only.** Personal account and any unrelated
   corp/group are intentionally left where they are.

## Why no "six empty levels"

Empty nesting folders don't do anything except add clicks to reach the real
content. GitLab lets you add a level instantly, any time, so there's no reason
to pre-build empty depth. Each folder should earn its place by holding something.

---

## Target structure

```
nomad-umbrella
├── Nomad-republic     (government)
├── NomadOS2           (operating system)
├── nomad-software
├── nomad-hardware
└── nomad-holding
```

## In scope (move under nomad-umbrella)

- [ ] Nomad-republic
- [ ] NomadOS2
- [ ] nomad-software
- [ ] nomad-hardware
- [ ] nomad-holding

## Out of scope (do NOT touch)

- Personal account (johnny5x51 / johnny5x5)
- jungle-root-umbrella-corp
- Anything not in the list above

---

## Execution steps

### Step 0 — Create the umbrella
- [ ] In GitLab: **➕ → New group** → name it `nomad-umbrella` (top-level).

### Step 1 — Transfer each pillar under it
For each pillar: open the group → **Settings → General → Advanced →
Transfer group** → choose `nomad-umbrella` as the new parent.

- [ ] Nomad-republic → nomad-umbrella
- [ ] NomadOS2 → nomad-umbrella
- [ ] nomad-software → nomad-umbrella
- [ ] nomad-hardware → nomad-umbrella
- [ ] nomad-holding → nomad-umbrella

### Step 2 — Verify
- [ ] All five groups now appear under `nomad-umbrella`.
- [ ] Government (`Nomad-republic`) and OS (`NomadOS2`) are siblings, not nested.

---

## Important side effect ⚠️

Transferring a group changes its web address — each pillar now lives *under*
`nomad-umbrella/...`. **GitLab automatically forwards the old links**, so
existing links and git remotes keep working via redirect. Still good practice
to update any saved git remotes when convenient.

## Requirements / gotchas

- You must be **Owner** of each group being transferred.
- The target (`nomad-umbrella`) must not already contain a subgroup with the
  same path as an incoming group.
- Transfers can be reversed: transfer the group back out to top-level the same
  way (Settings → Advanced → Transfer group).

---

## Rollback

To undo, transfer each pillar from `nomad-umbrella` back to top-level (or to a
different parent) via the same Transfer group screen. GitLab keeps redirects.

## Automation

A scripted version of Steps 0–1 lives at
[`scripts/nomad_umbrella_reorg.sh`](../scripts/nomad_umbrella_reorg.sh).
It runs in dry-run mode by default and only needs a GitLab token with `api`
scope to execute.
