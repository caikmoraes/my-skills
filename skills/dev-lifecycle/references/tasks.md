# Phase 3: Tasks

Turn the approved spec and design into an ordered list of small, test-first, traceable tasks that execute can carry out one at a time, possibly in a fresh session.

**Precondition:** `spec.md` and `design.md` are `approved`. Read both in full.

## Rules for breaking down the work

- **Checking assumptions comes first.** Every design assumption (`A-n`) gets a task near the top of the list that confirms or disproves it before anything depends on it. A disproved assumption sends the change back to design (see "Fixing an earlier artifact" in SKILL.md).
- **Slice vertically.** Group tasks into slices (`S-n`). Each slice delivers a working, testable end-to-end increment of one or more stories or ACs. Order the slices so the first one is the thinnest path that works end-to-end, and later slices add rules, edge cases and NFRs. A task that only touches one layer (a migration, a shared type) is fine when a slice truly needs it first, but "all the DB, then all the services, then all the UI" is not slicing.
- **Tests are written first, in the same task.** Each task lists the tests it adds, taken from the design's test strategy. Execute writes them, watches them fail, then writes the code. There are no separate "write tests" tasks.
- **One focused, reviewable commit per task.** If a task wouldn't fit in a commit someone can review in a few minutes, split it. If it's too vague for an implementer with no conversation context to start on, make it concrete.
- **Strictly sequential.** Tasks run one at a time in list order. `depends_on` documents why the order is what it is.
- **Full coverage.** Every AC, BR and NFR is covered by at least one task, every design component and decision is implemented by some task, and every task traces back to the spec or design. A task that traces to nothing is scope creep. A spec ID with no task will fail verify.

## Process

1. Build the coverage map first: spec IDs and design IDs, each mapped to the tasks that will cover it. Gaps in the map are the tasks you still need.
2. Draft the slices and tasks using the template below.
3. Run the challenge pass. Look for tasks that are too big, missing edge-case tasks, tasks in a bad order, vague done criteria, and tests that wouldn't really exercise their AC.
4. Run the rest of the gate (goldfish review, sorting of findings, owner approval). The critic uses the tasks lens in `goldfish/critic.md`, which includes the coverage check.

## tasks.md template

```markdown
---
feature: <slug>
artifact: tasks
status: draft
approved:
---

# <Feature name>: Tasks

Based on: spec.md (approved <date>), design.md (approved <date>)

## Coverage
| Spec / design ID | Tasks |
|------------------|-------|
| AC-1.1 | T-2, T-3 |
| BR-1   | T-4 |
| D-1    | T-2 |
| A-1    | T-1 |

## S-1: <slice title — the end-to-end increment it delivers>

### T-1: <imperative title>
- **Status:** todo   <!-- todo | in-progress | done | blocked -->
- **Commit:**        <!-- hash, filled after done -->
- **Implements:** A-1, D-2, AC-1.1, BR-3
- **Depends on:** —
- **Tests first:**
  - <test name / scenario> — asserts <…> (AC-1.1)
- **Done when:**
  - <checkable condition>
  - all tests above pass, existing suite still green

## S-2: …

## Owner decisions

## Changelog
```

Execute updates **Status** and **Commit** as it works. A fresh session can then read tasks.md and know exactly where to pick up. Verify adds fix tasks under a final `## Fixes from verify` slice.
