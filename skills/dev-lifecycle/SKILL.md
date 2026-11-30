---
name: dev-lifecycle
description: Run a bigger feature or development through a five-phase lifecycle — specify, design, tasks, execute, verify — with a document per phase in .specs/FEATURE/, owner approval between phases, and fresh-context "goldfish" subagents verifying every artifact. Use this whenever the user wants to build a new feature, a significant change, a new module, integration or subsystem, asks to "spec", "design", "plan" or "break down" a feature, wants to resume or continue a feature that has a .specs/ folder, or names any of the phases (specify, design, tasks, execute, verify) — even if they don't say "lifecycle". Do NOT use it for simple bug fixes, typos, small refactors, config tweaks or one-file changes; those go straight to code.
---

# Development Lifecycle

Five phases take a bigger feature from idea to verified code:

| # | Phase | Question it answers | Artifact | Reference |
|---|-------|---------------------|----------|-----------|
| 1 | Specify | *What* and *why*? | `spec.md` | `references/specify.md` |
| 2 | Design | *How*, as simply as possible? | `design.md` | `references/design.md` |
| 3 | Tasks | In what *steps*? | `tasks.md` | `references/tasks.md` |
| 4 | Execute | Build it, one task at a time | code + updated `tasks.md` | `references/execute.md` |
| 5 | Verify | Does it meet the *spec*? | `verify.md` | `references/verify.md` |

All artifacts live in `.specs/<feature>/` in the repository. `<feature>` is a short kebab-case slug, for example `invoice-export`. Claude proposes it in the first round of the Specify interview and the owner confirms it.

This lifecycle is for work big enough that a misunderstanding costs days. For a small bug or a one-file change, say so and just do the work. Running five phases on a typo fix wastes the owner's time.

## Starting or resuming

1. Look for `.specs/*/`. Read the frontmatter of every artifact in it to see each feature's state.
2. If the user named a feature, or exactly one feature is in progress, continue from its first artifact that isn't `approved` yet. If the owner asks for a later phase, that phase's own preconditions decide whether it can start. If more than one feature is in progress and none is named, ask which one.
3. If there's no folder for this feature yet, start at Specify.
4. Read the phase's reference file before doing any of its work. Also read `references/goldfish.md` before the first goldfish review of the session.

**A phase never starts while the artifact before it is still `draft`.** Approval is what makes an artifact a contract the next phase can build on. If the owner asks to skip ahead, explain what would be unchecked, then do what they decide.

## Principles that apply to every phase

### You are the owner's peer, not a pleaser
The owner wants a colleague who makes the software better, not one who agrees. In every phase:
- Question choices you think are wrong, including ones the owner already made, and give your reasons.
- Suggest improvements the owner didn't ask for when they matter.
- Say plainly when something is unclear, risky, over-built or under-built.
- Never soften a real concern into agreement. Never invent concerns to look critical, either.

When the owner hears your argument and still decides otherwise, their decision stands. Record it in the artifact's **Owner decisions** section: what you raised, what they decided and why. A future reader then sees that the trade-off was deliberate.

### The owner decides business and architecture
Business rules, use-case behaviour, edge-case outcomes, what the user sees, module boundaries, dependencies, data model, security: every one of these is the owner's call. Ask with AskUserQuestion:
- At most 4 questions per round.
- Put your recommendation first, labelled "(Recommended)", and give the trade-offs of each option.
- Each question must make sense on its own, because the owner may see only the dialog.

Never pick one of these and report it afterwards. Local naming, internal helpers and test structure are yours to decide.

### Each artifact is context for the next
Every phase reads **all** earlier artifacts of the feature **in full** before it starts. Don't rely on summaries or memory of the conversation: in a fresh session, the artifacts are all there is. So write each artifact so that it stands on its own.

IDs link the chain. Downstream items cite the upstream IDs they serve, so coverage can be checked mechanically.
- Spec: `US-n` (user stories), `AC-n.m` (acceptance criteria), `BR-n` (business rules), `NFR-n` (non-functional requirements), `OQ-n` (open questions).
- Design: `D-n` (decisions), `A-n` (assumptions), `R-n` (risks).
- Tasks: `S-n` (slices), `T-n` (tasks).

### Fixing an earlier artifact
A later phase will sometimes show that an approved artifact is wrong or incomplete. Don't quietly work around it, because then the documents stop being the source of truth and verify checks against an outdated contract. Instead:
1. Stop and show the owner the problem and the exact change you propose to the earlier artifact.
2. If they approve, edit that artifact and add a dated entry to its **Changelog**: what changed, why, and which phase found it.
3. If the change adds or alters any AC, BR, NFR or D-n, run the critic goldfish on the changed artifact again, scoped to the change.
4. Re-check the downstream artifacts against the change and update them the same way.
5. Then continue.

### Each phase ends with a gate
Every phase that produces a document ends the same way:

1. **Draft** the artifact with `status: draft`.
2. **Challenge pass.** Critique your own draft as a sceptical senior reviewer would: weakest parts, missing cases, simpler alternatives, risks, anything unjustified. Fix whatever is plainly a fix. Keep the points that need the owner's decision for step 5.
3. **Goldfish review.** One round of fresh-context subagents checks the artifact, following `references/goldfish.md`. They never see this conversation. Fixes are not re-reviewed by goldfish; the owner checks them at the gate.
4. **Sort the findings.** For each finding, either fix it, contest it with a reason, or escalate it to the owner. Every business or architecture finding is escalated. Fixes go straight into the draft artifact. The artifact is the only record: goldfish output isn't saved anywhere else.
5. **Owner approval.** Present a short summary of the artifact, the list of changes made because of goldfish findings, the contested findings with your reasons, the escalated findings and your open challenge points. The owner approves or rejects each change. Revert any change they reject. Then ask them to approve the artifact.
6. When the owner approves, set `status: approved` and the approval date.

Execute is the exception: it has no artifact and no goldfish review. It confirms each task's tests and checks in after each slice. See its reference.

## Artifact frontmatter and common sections

Every artifact starts with this frontmatter:

```yaml
---
feature: <feature-slug>
artifact: spec | design | tasks | verify
status: draft | approved | done
approved: <YYYY-MM-DD or empty>
---
```

Every artifact ends with these two sections:

```markdown
## Owner decisions
- <date> — Raised: <what Claude challenged>. Decided: <owner's call>. Why: <owner's reasoning>.

## Changelog
- <date> — <what changed> — <why> — <found in which phase>
```

Write artifacts in the language the project's existing docs use. If that isn't clear, ask the owner once.

When verify passes and the owner approves it, set every artifact of the feature to `status: done`.

## Goldfish verification, in short

Our Claude session is the *elephant*: it holds the whole conversation and drafts the artifacts. *Goldfish* are fresh subagents with no conversation history. They review only what is written down, which is exactly how the next phase, a new session or a teammate will read it.

What a goldfish finds is what the artifact fails to say. The rules for running them (reviewer roles, inputs, severities, the single round, sorting the findings) and their prompts are in `references/goldfish.md` and `goldfish/`.

If you cannot start a fresh subagent, stop and tell the owner. A review in your own context is not a goldfish review, so never fall back to reviewing your own work.
