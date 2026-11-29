# Goldfish verification

Adapted from Google's Elephant-Goldfish Model ("design with an elephant, review with a goldfish").

The **elephant** is this session. It holds the whole conversation, so it can't see what the artifact fails to say: it fills the gaps from memory without noticing. A **goldfish** is a fresh subagent that has never seen the conversation. It reads only what is written, the way the next phase, a new session or a teammate will read it.

What a goldfish stumbles on is a real gap, and arguing with it from conversation context misses the point. If the goldfish misread something, the artifact let it.

## Hard rules
- **Use fresh contexts only.** Start every goldfish as a new `general-purpose` subagent. **Never use `fork`**, because forks inherit this conversation. If no fresh subagent can be started, stop the review and tell the owner. Never review in your own context and call it a goldfish review.
- **Never pass on the conversation.** Give a goldfish its prompt file and the file paths it needs, nothing more. Don't summarise, don't explain what you meant, and don't say which findings you expect. Everything it needs must already be in the artifacts. If something isn't, that's the finding.
- **Goldfish are read-only.** Reviewers report findings and never edit files.
- **Every round gets new reviewers.** Never reuse a goldfish across rounds. Once it has seen the previous version, it's no longer a goldfish.

## Reviewers

| Reviewer | Prompt | Receives | Used for |
|----------|--------|----------|----------|
| Comprehension | `goldfish/comprehension.md` | **only** the artifact under review | spec, design, tasks |
| Critic | `goldfish/critic.md` + the lens for this phase | the artifact, all earlier approved artifacts, read access to the repo | spec, design, tasks |
| Code review | `goldfish/code-review.md` | the task's diff, tasks.md, spec, design, the repo | each task in execute |
| Spec verifier | `goldfish/verifier.md` | spec, design, tasks, full branch diff, checks output | verify |
| Holistic | `goldfish/holistic.md` | full branch diff, spec, design, the repo | verify |

For a document review, start Comprehension and Critic **in parallel**, in the same turn. Prompt for each, filled in:

```
Read <skill-dir>/goldfish/<reviewer>.md and follow it exactly.
Phase lens: <spec | design | tasks>          # critic only
Artifact under review: <abs path>
Earlier artifacts: <abs paths, or "none">    # critic only
Repository: <abs path>                       # critic only
Round: <k>
```

## Severity
- **🔴 Blocker:** the next phase would build the wrong thing, or couldn't proceed. Examples: an ambiguous or contradictory requirement, an AC that can't be tested, a broken ID chain, a false claim about the code, a section the comprehension goldfish can't paraphrase.
- **🟡 Major:** a real gap or risk that would probably cause rework. Examples: a missing edge case, unjustified complexity, a weak test.
- **🟢 Nit:** wording, structure, consistency. It never blocks.

Each finding gets an ID of the form `<reviewer>-r<round>-<n>`, for example `critic-r1-3`.

## Sorting the findings (the elephant's job)
For every finding, decide one of three things:
- **Fix:** edit the artifact, or send the code back to the implementer.
- **Contest:** the finding is wrong. Write down why in one or two sentences grounded in the artifact, not in the conversation. If your reason only exists in the conversation, the artifact needs fixing instead.
- **Escalate:** the finding touches business or architecture, or you're unsure. It goes to the owner at the gate, or immediately during execute. **Business and architecture findings are always escalated.**

A finding that has been fixed, contested or decided by the owner is **settled**. A later round raising it again doesn't reopen it, unless the new round brings new evidence.

## Rounds and stopping
1. Run round 1 and sort its findings.
2. If any Blocker or Major was fixed, run a new round with **new** goldfish on the updated artifact or code.
3. **Stop when a round is clean:** no unsettled Blocker or Major. Nits never block.
4. **Cap: 3 rounds.** If round 3 still isn't clean, stop and ask the owner whether to accept and proceed, run more rounds, or rework the artifact.
5. A reviewer that fails (crashes, returns nothing usable) is retried once. If it fails again, record it as "not run". A round with a reviewer not run is **not** clean. Never count a failed reviewer as "no findings".

## No separate review files
Goldfish output is working material. Don't save it to files. The phase artifact is the record: fixes become edits to it, the owner approves them at the gate, and owner decisions go into its **Owner decisions** section. During execute, fixes go into the code, and the slice check-in tells the owner what the code reviews changed.
