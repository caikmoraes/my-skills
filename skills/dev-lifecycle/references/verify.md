# Phase 5: Verify

Check that the finished feature meets the **spec**. "All tasks done" doesn't prove that, and no goldfish has seen the code yet. Here, every AC, BR and NFR gets ruled on with evidence, and the whole branch is reviewed as one piece of code.

**Precondition:** every task in `tasks.md` is `done`. Read spec, design and tasks in full.

## The judge is not the builder
The main session built this feature, so it's the worst choice to judge it. It runs the mechanical checks and collects the results. The verdicts come from fresh goldfish.

## Process

### 1. Run the mechanical checks
Find the project's commands in its docs, its CLAUDE.md, or its build files (`package.json`, `Makefile`, `Cargo.toml`, `pyproject.toml` and so on). Run the full test suite, lint, type-check and build. Start a draft `verify.md` from the template below and fill in its **Mechanical checks** section: each command, its result, and the relevant output, such as failing tests and error messages.

### 2. Check user-facing ACs in the real app
For every AC about what a user sees or does, launch the app (with the `run` skill if available, otherwise the project's documented way) and act out the scenario. Record what you did and what happened under **Real-app checks** in the draft verify.md. Tests can pass while the real app is still broken. If the app can't be run here, say so and record it as a gap. Don't pretend it was checked.

### 3. Get the goldfish verdicts
Start these two in parallel, each in a fresh `general-purpose` subagent (never `fork`):
- **Spec verifier** (`goldfish/verifier.md`): spec, design, tasks, the full branch diff (`git diff <base>...HEAD`) and the draft verify.md with the check results. It rules pass, fail or gap on every AC, BR and NFR, citing evidence.
- **Holistic reviewer** (`goldfish/holistic.md`): the full branch diff plus spec, design and tasks. It is the only code review the feature gets: bugs, scope creep, security, duplication, inconsistent patterns, dead code and over-engineering.

**What counts as evidence:** an AC or BR is met only by a named, **passing automated test** that really exercises it. For an NFR, a measurement or a test. Something checked only by hand is a **gap**, and the owner decides whether to accept it.

### 4. Complete verify.md
Fill in the remaining sections from the goldfish verdicts. Sort the holistic findings the same way as in any other goldfish review (fix, contest, escalate).

### 5. Handle failures
Every failure, every gap the owner doesn't accept, and every holistic finding marked "fix" becomes a fix task in tasks.md, under a final `## Fixes from verify` slice, with traceability and test-first like any other task.
1. Show the owner the fix plan and get approval.
2. Run the tasks through Execute.
3. Run the mechanical checks (step 1) and the affected real-app checks (step 2) again, and update the verdicts in verify.md for the requirements the fix tasks address, citing the new test evidence. Don't start new goldfish: verify gets one goldfish round, like every artifact. At the approval step, tell the owner which verdicts changed after the goldfish round, so they know those weren't checked by a goldfish.
4. If a failure shows the spec or design itself was wrong, follow "Fixing an earlier artifact" in SKILL.md instead.

### 6. Get the owner's approval and finish
When everything passes, or the owner has explicitly accepted the remaining gaps:
1. Ask the owner to approve verify.md.
2. Set every artifact of the feature (spec, design, tasks, verify) to `status: done`.
3. Make a final commit: the last task hash in tasks.md, plus verify.md.
4. Offer to push the branch and open a PR. Do it only if the owner says yes. The PR description links `.specs/<slug>/spec.md` and summarises verify.md. Follow the owner's PR rules, including no "generated with" footer.
5. Remind the owner of any lasting design decisions that haven't been proposed for the project's decision log yet.

## verify.md template

```markdown
---
feature: <slug>
artifact: verify
status: draft
approved:
---

# <Feature name>: Verification

Based on: spec.md, design.md, tasks.md (approved <dates>); branch <name> @ <hash>

## Verdict
PASS | FAIL | PASS WITH ACCEPTED GAPS — <one sentence>

## Mechanical checks
| Check | Command | Result |
|-------|---------|--------|
| Tests | `<cmd>` | ✅ 214 passed |
| Lint  | `<cmd>` | ✅ |

## Requirements
| ID | Requirement (short) | Evidence | Result |
|----|---------------------|----------|--------|
| AC-1.1 | <…> | `tests/export_test.rs::exports_issued_only` | ✅ pass |
| BR-2   | <…> | — | ⚠️ gap: manual only |
| NFR-1  | <…> | bench: 12 s for 50k rows (target < 30 s) | ✅ pass |

## Real-app checks
- AC-2.1 — <what was done> → <what happened>

## Holistic review
- <finding> — severity — fix | contested: <why> | escalated → owner: <decision>

## Gaps accepted by owner
- <ID> — <why accepted>, <date>

## Fix tasks created
- T-<n> …

## Owner decisions

## Changelog
```
