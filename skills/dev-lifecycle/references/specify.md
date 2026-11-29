# Phase 1: Specify

Pin down **what** we're building and **why**, in business language, so precisely that design, tasks and verify can rely on it without the conversation that produced it.

## No technical content

The spec says nothing about technologies, modules, data models, APIs or code structure. That belongs to design. Keeping it out stops the first plausible solution from becoming a requirement before alternatives were ever weighed.

If the owner mentions a solution ("let's add a Kafka topic"), dig out the need behind it ("other systems must learn about new invoices within a minute") and write down that need. Note the solution idea for the design phase.

## Process

### 1. Understand the context first
Before asking anything, skim the parts of the codebase and docs that the feature touches: existing entities, flows, terminology and constraints. The point is to ask informed questions ("there's already an `Invoice` with statuses draft/issued/paid; should export include drafts?") instead of generic ones.

What you learn here shapes your questions. It doesn't go into the spec as technical content.

### 2. Interview in rounds
Use AskUserQuestion in rounds of at most 4 questions, recommendation first. After each round, update the draft `spec.md`. Show the owner what changed, so they can see the spec take shape.

- **Round 1** settles the problem and the slug: who has the problem, what hurts today, what success looks like, and the `<feature>` name.
- **Next rounds** move outward: user stories, then acceptance criteria, then business rules and edge cases, then the non-functional categories.
- **Edge cases** are where specs fail. For every rule, ask about the boundaries: empty, zero, maximum, duplicate, concurrent, unauthorised, partially failed, undone, time zones, rounding. Ask only the ones that matter for this feature.

Be the peer. If a requested behaviour seems wrong for users, inconsistent with another rule or needlessly complex, say so and propose something better.

### 3. Go through the non-functional categories
Non-functional requirements are optional, but deciding to have none must be explicit. Walk through these categories with the owner: performance and volume, security and permissions, privacy and data retention, availability, and observability (what must be logged or measured).

- For each one that matters, write a **measurable** NFR, for example "export of 50k invoices completes in under 30 s". Without a number, verify can't check it.
- If none matter, write `Non-functional requirements: none — confirmed by owner on <date>.` That way an empty section shows a decision, not something forgotten.

### 4. Check whether it's too big
Push back when a feature should be split. Signs:
- independent goals that could ship separately
- stories serving different users with no shared rules
- a story list too long for one coherent design

Propose separate `.specs/<feature>/` folders with an order between them. The owner decides.

### 5. Close the open questions
Every unresolved point goes in **Open questions** as `OQ-n`. **The spec can't be approved while any OQ is open.** Each one is answered, turned into a rule, or explicitly moved out of scope by the owner.

### 6. Run the gate
Run the challenge pass, the goldfish review, the sorting of findings and owner approval, as described in SKILL.md.
- The critic uses the spec lens in `goldfish/critic.md`.
- A comprehension goldfish that can't paraphrase a story is a strong sign the story is ambiguous. Fix the story; don't argue with the reviewer.

## spec.md template

```markdown
---
feature: <slug>
artifact: spec
status: draft
approved:
---

# <Feature name>: Specification

## Problem
Who has the problem, what happens today, and why it matters. 2–6 sentences.

## Goals
- G-1: <outcome, observable from outside>

## Non-goals
- <explicitly out of scope, and why if not obvious>

## User stories

### US-1: <short title>
As a <user>, I want <capability> so that <benefit>.

**Acceptance criteria**
- **AC-1.1** — Given <state>, When <action>, Then <observable outcome>.
- **AC-1.2** — Given …, When …, Then …

## Business rules
- **BR-1** — <rule, stated precisely, with numbers and boundaries>.
  - Edge: <boundary case> → <what happens / what the user sees>.

## Non-functional requirements
- **NFR-1** — <measurable target, e.g. "p95 response under 2 s for 10k rows">.
<!-- or: "None — confirmed by owner on <date>." -->

## Open questions
- **OQ-1** — <question> — status: open | resolved (→ BR-3) | out of scope (owner, <date>)

## Owner decisions

## Changelog
```

## How to write good acceptance criteria and rules

- **Observable:** the "Then" describes what a user or an external system can see, not internal state.
- **One behaviour per criterion.** If a sentence needs "and also", split it.
- **Concrete values:** "Then the file has one row per issued invoice in the selected month", not "Then the export is correct".
- **Failure paths are criteria too.** What the user sees when it goes wrong is part of the behaviour.
- **Rules carry their numbers:** limits, rounding, ordering, time zones, permissions. "Large exports are paginated" is not a rule. "Exports over 10,000 rows are split into files of at most 10,000 rows, named `<month>-<n>.csv`" is.
