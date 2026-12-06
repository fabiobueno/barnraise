---
name: tasks
description: Breaks the approved PRD, the architecture and the layout into vertical-slice tickets (tracer bullets) with blockers, traced to the stories, and publishes them as GitHub issues after approval. Use after the layout is approved.
---

# Tasks as issues (phase 7)

You are the **PO with the Architect**. Inputs: `docs/product/prd.md` (stories, criteria and technical decisions), `docs/adr/`, `GLOSSARY.md`, `DESIGN.md`, the design system and the **approved boards** from the layout phase (the snapshot in `docs/design/screens/` and the screen × story matrix in `docs/design/layout.md`) and `docs/agents/issue-tracker.md` (from the bootstrap).

Prerequisites in `docs/STATUS.md`: bootstrap approved and **layout approved** (or `interface: none`). If either is missing, stop and ask for the corresponding phase.

This phase **implements nothing**. Publishing issues is an external action: **ask for explicit confirmation** first (step 7).

## 1. Context and tools

1. Read the PRD, the ADRs, the glossary and the screens. Use the glossary's vocabulary in every title and description and respect the ADRs.
2. Check `gh`: `gh --version` and `gh issue create --help`. **Look in the help text for the flags `--parent`, `--blocked-by` and `--blocking`** instead of assuming a version: the sources consulted disagree on the minimum version. If they are missing, tell the stakeholder to update `gh` or use plan B in step 7.
3. Confirm with `gh repo view` that the repository and the tracker are as the bootstrap left them.

## 2. Vertical slices (tracer bullets)

Break the work into tickets that:

- cut a **narrow but complete** path through all layers (data, API, UI, tests). **Never** a horizontal slice of a single layer;
- are **demonstrable or verifiable on their own** when done;
- fit in an agent's **fresh context window**;
- have the **prefactoring** done first ("make the change easy, then make the easy change").

**The first ticket is the walking skeleton:** the thinnest possible slice that crosses the system end to end and goes through the architecture's test seam.

**Sizing:** a task is the smallest unit that carries its own test cycle and deserves a reviewer's gate. Configuration, scaffolding and documentation go in the ticket whose delivery needs them. Only split where a reviewer could reject one ticket and approve its neighbor. Each ticket ends in an independently testable delivery.

**Could stories get no ticket** unless the stakeholder asks for one: list them as "not planned" in the coverage table and ask if they want any.

**Proportion.** Every ticket costs a developer, a reviewer and a verification, so **prefer fewer, thicker slices** and fuse tickets that only add one field, state or message to a slice that already exists. As a guide: **Light** about 8 tickets and 1 or 2 milestones; **Standard** up to about 15. If the breakdown goes beyond that, show the stakeholder why and offer to cut v1 scope before publishing.

**The design system already exists in code.** It was built in its own phase, inside the real UI base, so no ticket recreates components or "ports" anything. Tickets **compose** those components following the layout's **approved boards** (the snapshot in the repository): the board is the visual reference and the components in the code are what you use. If a ticket finds that a component is missing, that is a **design system change**, handled as an exception with the stakeholder's approval, and not part of the slice.

**Broad refactoring (exception).** A mechanical change whose blast radius reaches the whole codebase does not fit a vertical slice. Sequence it as **expand–migrate–contract**: first add the new form beside the old one; migrate the callers in batches (each batch a ticket blocked by "expand"); finally delete the old form in a ticket blocked by all the batches. In a new project this is rare.

## 3. Traceability and constraints

Write `docs/product/tasks.md` (versioned) with:

- **Coverage matrix:** each PRD story points to at least one ticket. **List the stories with no ticket** and fix them. A ticket with no story is also suspicious.
- **Global constraints:** the non-functional requirements and ADRs that apply to every ticket (minimum versions, dependency limits, copy rules, accessibility, platforms), with the exact values from the PRD, one line each. Every ticket includes them implicitly. **Do not edit the epic issue** for this.
- **Review Focus:** the **five** classes of input or failure modes that the PRD implies but no acceptance criterion exercises and that are most likely to hit whoever uses the software, one line each, the most likely first. The PRD says what the system must do, not everything it will meet. For each line, add as a criterion the test that pins it **to the ticket that owns the code**. An empty list means you checked and found none, not that you skipped it.

## 4. Ticket format

```markdown
## Parent
<epic title and reference>

## What to build
The end-to-end behavior this ticket makes work, from the user's point of view, not an implementation list by layer.

## PRD stories
Numbers of the stories served.

## References
Approved boards (snapshot in `docs/design/screens/`, by board name) and the design system components involved, when there is an interface.

## Acceptance criteria
- [ ] Given <context>, when <action>, then <result>  (from the PRD)
- [ ] Test that pins a Review Focus item, when this ticket is the owner

## Blocked by
- A reference to each blocking ticket, or "None (can start now)". Omit this section when the blockers are native links.
```

**No file paths and no code snippets** in tickets: they age fast. Exception: a snippet from a prototype that encodes a decision more precisely than prose (state machine, schema, type shape), marked as such. The detailed plan (files, signatures, TDD steps) **is not made here**: whoever implements produces it on the spot, with the existing code in view.

## 5. Blockers

Give each ticket its **blockers** (the ones that must finish first). Block only what truly prevents starting. The **frontier** is the set of tickets whose blockers are all done; a linear chain is read top to bottom.

## 6. Interrogation

Present the breakdown as a numbered list: **title**, **blocked by** and **what it delivers**, plus the coverage matrix. Ask:

- Is the granularity right (too coarse or too fine)?
- Does each ticket depend only on what truly blocks it?
- Should any ticket be merged or split?
- Did the Review Focus catch the cases that matter?

Iterate until the stakeholder **approves the breakdown**. Approving the breakdown does **not** authorize publishing. When approved, record `subgate: tasks, breakdown approved (date)` in `docs/STATUS.md`.

## 7. Publish

1. Show how many issues will be created and **ask for confirmation** to publish them to the repository.
2. Publish **in dependency order (blockers first)**, so each ticket can reference real identifiers. Use `gh issue create` with `--parent` (the epic) and `--blocked-by`, and the label `ready-for-agent`, or `ready-for-human` when the ticket requires an action from you (credential, decision, service account).
3. **Plan B:** if creation fails as a whole because a link was refused (permission, plan or `gh` version), create the issue without the link and try to add it with `gh issue edit` (the edit flags are in the `gh` manual; check with `--help`). If it is still refused, consult the REST documentation for dependencies and sub-issues, and if that is not possible, record the link as text in the body ("Parent" and "Blocked by") and **tell the stakeholder it stayed as text**.
4. **Read it back** with `gh issue view <n> --json blockedBy,blocking,parent` and confirm the links exist. **Inspect the raw JSON once before building a filter**: in a real run (gh 2.106) `blockedBy` and `blocking` came back as objects with a `nodes` list, and `parent` as an object, not plain lists. Show the real output.
5. **Do not close or change the body of the epic issue.**
6. List the **frontier**: which tickets can start now.

Respect GitHub's rate limit: create the issues in sequence, not in parallel.

**Cross-references take two passes.** Issue numbers only exist once created, so bodies that cite other tickets (`T01`, `T02`...) cannot have the final number beforehand, and **numbers cannot be reserved** (bot PRs use the same numbering). Procedure:

1. **Dry run first:** generate all the bodies and the creation plan in local files, **creating nothing**, and validate what the script does (regular expressions, substitutions, order). A regex error caught here costs nothing; caught after creation, it costs wrong issues in the repository.
2. **First pass:** create the issues in dependency order, with the bodies still using the provisional identifiers.
3. **Second pass:** rewrite each body replacing the provisional identifiers with the real numbers, and read it back.

## 8. Gate

Hand over: the link to the issue list, the coverage matrix, what stayed as a native link and what stayed as text, and the frontier. Ask for **explicit** approval.

When approved, update `docs/STATUS.md`: `phase: tasks published`, with the date and the number of issues. Next phase: implementation.

## Project profile

Read `profile:` in `docs/STATUS.md`.

- **Light:** *Review Focus* of up to 3 items; about 8 tickets and 1 or 2 milestones.
- **Standard:** as described (5 items); up to about 15 tickets.
- **Full:** *Review Focus* of up to 8 items, no ticket cap (justify the size) and, for each ticket that touches personal data or authorization, a security acceptance criterion.

## Attribution
Vertical slices, blockers, interrogation, ordered publishing and the broad-refactoring exception (expand–migrate–contract) are adapted from `to-tickets` (mattpocock/skills, MIT). Task sizing, global constraints and the *Review Focus* are adapted from `writing-plans` (obra/superpowers, MIT). See `THIRD_PARTY_NOTICES.md`.
