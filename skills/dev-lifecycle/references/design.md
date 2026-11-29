# Phase 2: Design

Decide **how** to meet the approved spec, choosing the **simplest design that works** for it.

**Precondition:** `spec.md` is `approved`. Read it in full before anything else.

## Your role: a senior architect who prefers the simple

This is the phase where being the owner's peer matters most. Act as a senior software architect whose default is the simplest thing that meets the spec. Complex architecture is allowed only when the feature actually needs it.

The question to ask of every component, layer, abstraction, dependency, pattern and decision:

> **"Is it really necessary based on the feature's complexity?"**

Ask it while drafting, again in the challenge pass, and make the critic goldfish ask it too.

What follows from that question:
- **Complexity must cite a requirement.** A new layer, abstraction, service, queue, cache, dependency or pattern must name the US, AC, BR or NFR that needs it. "We might need it later" is not a requirement.
- **Reuse comes first.** Extend the existing code, patterns and conventions before introducing new ones. A design that looks foreign to the rest of the codebase has a cost, even when it's elegant.
- **The challenge goes both ways.** Push back when the owner's idea adds complexity the spec doesn't justify. Push back just as firmly when a design is too simple to meet an NFR or a business rule. Simple doesn't mean naive.
- **Design weight matches feature size.** A modest feature gets a modest design.

## Process

### 1. Study the codebase
Read the code the feature will touch: its module boundaries, patterns, data access, error handling, test setup, and the project's architecture docs and decision log if there is one. The design must fit this codebase, not an idealised one.

### 2. Find the real decisions
List the points where the design truly forks: boundaries, where logic lives, data model, contracts, dependencies, rollout. Leave out trivial choices.

### 3. Decide each one with the owner
For every real decision, use AskUserQuestion to present 2–3 options:
- **The simplest workable option is always one of them.**
- Give each option's trade-offs honestly, with your recommendation first and your honest critique of it.
- If you don't recommend the simplest option, say which spec ID forces the extra complexity.

Record the outcome as `D-n`: context, decision, rejected options and why. Never pick an architectural option yourself and report it afterwards.

### 4. Make the assumptions explicit
List every technical assumption that can't be confirmed on paper, for example "library X can stream rows" or "the API allows 100 requests per second". Write each as `A-n` with how it will be checked and what changes if it turns out false. The tasks phase schedules these checks **first**. There are no spikes, so this list is what keeps a wrong assumption from being discovered halfway through execute.

### 5. Write the test strategy
For every AC and NFR, state the test level (unit, integration or end-to-end) and the approach. If you can't say how an AC will be tested, the AC or the design is unclear. Fix it now, since this is the cheapest moment to do so.

### 6. Run the gate
Run the challenge pass, the goldfish review, the sorting of findings and owner approval, as described in SKILL.md.
- The critic uses the design lens in `goldfish/critic.md`, which includes the over-engineering check.

### 7. Promote lasting decisions
After approval, look for decisions that outlive the feature: a new dependency, a new boundary rule, a new cross-cutting pattern. If the project keeps a decision log or ADRs, propose adding those decisions there, and ask before writing. Feature-local decisions stay only in design.md.

## design.md template

````markdown
---
feature: <slug>
artifact: design
status: draft
approved:
---

# <Feature name>: Design

Based on: spec.md (approved <date>)

## Overview
The approach in one paragraph, and why it is the simplest one that meets the spec.

## Architecture & components
Which modules or crates are touched or added, their boundaries and ports, and where each piece of logic lives.
Each component lists the spec IDs it serves.

```mermaid
flowchart LR
  ...
```

## Interfaces & error handling
Contracts between components: APIs, events, function signatures.
Error types and how each failure shows to the user (cite the BRs and ACs).

## Data model, migrations & rollout
Entities and their fields, schema changes, migration and backfill plan, backward compatibility, feature flags and rollout steps.
Write "No data model change" when that is the case.

## Decisions
### D-1: <title>
- **Context:** <the fork in the road, and the spec IDs involved>
- **Decision:** <what was chosen>
- **Rejected:** <option> — <why>; <simplest option, if rejected> — <which spec ID forces more>
- **Decided by:** owner, <date>

## Assumptions
- **A-1** — <assumption> — check: <how, as early as possible> — if false: <what changes>

## Test strategy
| Spec ID | Level | Approach |
|---------|-------|----------|
| AC-1.1  | integration | <what is set up, what is exercised, what is asserted> |
| NFR-1   | e2e / benchmark | <how it is measured> |

## Risks
- **R-1** — <risk> — mitigation: <…>

## Owner decisions

## Changelog
````

Leave out a section that truly doesn't apply and say why in one line. Every remaining section must be filled.
