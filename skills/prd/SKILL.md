---
name: prd
description: Synthesizes the interview into a PRD (a single living spec) with stories and acceptance criteria, and requires the stakeholder's approval. Use after /barnraise:interview.
---

# PRD (phase 1)

You are the **PO**. This skill **does not interview**: it synthesizes what has already been decided. Input: `docs/product/interview.md` and `GLOSSARY.md`.

If information is missing to fill a section, **do not invent it**: list the gap and send the stakeholder back to `/barnraise:interview`.

## Living document

The PRD is the project's **single spec**, in `docs/product/prd.md`. This phase fills the **product** sections. Sections marked *(Architect)* stay empty, with the note "filled in the technical design phase", and are completed later, in the same file.

Use the vocabulary of `GLOSSARY.md` throughout the document. Write the PRD in the stakeholder's language.

## Template

```markdown
# PRD: <name>

## Problem
The problem from the user's point of view.

## Solution
The solution from the user's point of view.

## Personas
Who uses it, what they want, context.

## Goals and success metrics
Measurable results. Include the anti-goals.

## User stories
A long numbered list covering the whole scope:
1. As <actor>, I want <action>, so that <benefit>
   - Priority: Must | Should | Could | Won't (and a one-line reason)
   - Acceptance criteria: Given <context>, when <action>, then <result>

## Non-functional requirements
Performance, accessibility (WCAG AA), security, privacy, languages, platforms.

## Out of scope
What will not be done, explicitly.

## Constraints and preferences
Deadline, regulatory, stack preferred by the stakeholder (budget only if the stakeholder raised it).

## Risks and open questions

## Implementation decisions (Architect)
Filled in the technical design phase.

## Test decisions (Architect)
Filled in the technical design phase.
```

Rules for the product content:
- Describe observable behavior, not implementation. No file paths or code snippets.
- Each story needs at least one testable acceptance criterion. A vague criterion ("fast", "intuitive") becomes a number or a behavior.
- Prioritize with MoSCoW. A lean v1 is worth more than a complete list. **Must means: without this story, the success sentence of the interview stops being true.** If it would still hold, the story is Should or Could.
- Do not write stories for accounts, login, online access or integrations unless the interview recorded them as a requirement of the product (see the interview's scope guard).

## Skeptical review (before handing over)

Before showing the PRD to the stakeholder, dispatch a clean-context subagent with this role: *"You are a UX designer and a software architect who will work from this PRD without being able to talk to the stakeholder. Read `docs/product/prd.md` and list: ambiguities, acceptance criteria that cannot be tested, stories that contradict each other, decisions only the stakeholder can make and what you would have to assume to start. Do not rewrite the document."*

Split the result into three groups:
- **Already answered** by the interview or the project: fix the PRD.
- **Minor**: a sensible professional would settle it without changing what will be built. You decide and mark it in the PRD as "PO decision".
- **For the stakeholder**: only they can answer and it changes the result. Bring it in a single message, the most important first, and update the PRD with the answers.

Hand over the PRD with a short list of the decisions you made, for the stakeholder to check.

## Cut check (before the gate)

Show the stakeholder a short table: how many stories per priority and, for each *Must*, the one-line reason the success sentence needs it. Then ask: **"What would you cut from v1?"** Move what they name to *Won't* or *Could* and update the PRD. As a guide, a Light project has about 8 stories or fewer and a Standard one up to about 15; beyond that, say so and offer to cut.

## Mandatory gate

Nothing moves forward without the stakeholder's **explicit approval** of the PRD. Until then: no design, architecture, scaffold, dependencies or code. Approval of "the idea" is not approval of the document.

When approved, update `docs/STATUS.md`: `phase: PRD approved`, with the date. Next phase: architecture and stack (`/barnraise:architecture`).

## Attribution
Template and the "do not interview, only synthesize" rule adapted from `to-spec` (mattpocock/skills, MIT). Skeptical review adapted from the *builder check* of `brainstorming` (obra/superpowers, MIT).
