# Phase 4: Execute

Build the feature **one task at a time**, test-first. Each task goes to a fresh implementer subagent and gets a goldfish review of its code before it's committed.

**Precondition:** `spec.md`, `design.md` and `tasks.md` are `approved`. Read all three in full.

## Why a fresh subagent for each task
On a big feature, a single session's context fills up and the early decisions get squeezed out. A fresh implementer for each task stays focused, and it also tests whether the artifacts really hold enough to build from. If an implementer can't do a task from the artifacts alone, the artifacts have a gap. Fix the artifact; don't work around it by passing on the conversation.

The main session is the coordinator. It picks the next task, starts the implementer, runs the review, commits, updates tasks.md and talks to the owner.

## Before the first task
1. Check that the working tree is clean. If it isn't, ask the owner how to proceed.
2. Create a feature branch. Use the project's branch naming convention if it has one, otherwise `feature/<slug>`.
3. Commit the approved artifacts: `docs(<slug>): spec, design and tasks`.

Starting execute counts as the owner's permission to commit on this branch. It is not permission to push or to open a PR.

## Loop for each task
Take the first task in tasks.md whose status is `todo`. The order is sequential and there is never any parallel execution.

1. **Mark the task in progress.** Set its status to `in-progress` in tasks.md.
2. **Run the implementer.** Start a fresh `general-purpose` subagent. Never use `fork`, because a fork inherits this conversation. Use this prompt, filled in:
   ```
   Read <skill-dir>/goldfish/implementer.md and follow it exactly.
   Feature folder: <repo>/.specs/<slug>/
   Task: T-<n>
   Repository: <repo path>
   ```
   Pass nothing else: no summaries, no opinions, no conversation excerpts.
3. **Handle what the implementer reports.** If it reports a business or architecture question, an assumption that turned out false, or a gap in an artifact, stop. Bring it to the owner, and follow "Fixing an earlier artifact" in SKILL.md when an artifact must change. Then resume.
4. **Run the code review.** Start a fresh code-review goldfish with `goldfish/code-review.md`. Give it the task ID, the feature folder and how to get the diff (for example `git diff HEAD` plus a list of new untracked files). The review loop follows `references/goldfish.md`: fixable findings go back to the same implementer through SendMessage, and each new round uses a new reviewer.
5. **Confirm the checks yourself.** Run the task's tests and the project's relevant test suite. Never take "tests pass" on the implementer's word.
6. **Commit.**
   - Set the task's status to `done` in tasks.md.
   - Fill in the hash of the *previous* task's commit, if it's still empty.
   - Commit code and tasks.md together. The message is `<type>(<slug>): <task title> [T-<n>]`, following the project's commit conventions if it has any.
   - A commit can't contain its own hash, so each task's hash is written into tasks.md in the next commit. The last one goes into verify's final commit.
7. **Check in with the owner after each slice.** When the last task of a slice is done, give a short report: what now works end-to-end, which tests were added, and anything that surprised you. Then continue with the next slice unless the owner says otherwise.

## Stop right away and ask the owner when
- a business or architecture decision comes up that the artifacts don't answer
- an assumption (`A-n`) turns out to be false
- an earlier artifact is wrong (follow the upstream-fix flow)
- a task can't be finished: set its status to `blocked` with the reason, and report
- the code-review loop hits its cap (see `references/goldfish.md`)

## Moving to verify
When every task is `done`, tell the owner and start Verify. Execute has no artifact of its own, so there is no separate gate here.
